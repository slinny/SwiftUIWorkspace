//
//  01_DispatchQueueDrills.swift
//  VerilyPrep3
//
//  WHY THIS FOLDER EXISTS
//  The one confirmed iOS-specific Verily screen (2018, senior iOS) was
//  "primarily unit testing and GCD." The mobile guide also lists "explain GCD
//  and avoid deadlocks" as a core question. Every drill below is something an
//  interviewer can ask you to reason about out loud in five minutes.
//
//  DRILLS
//  1. Serial vs concurrent: prove the ordering difference.
//  2. DispatchGroup fan-out / fan-in: parallel sum with a bounded chunk size.
//  3. Barrier writes: a read-write cache with no torn reads.
//  4. Deadlocks: three reproductions you must be able to *describe* without
//     running them. Running them hangs the process — that is the lesson.
//  5. QoS: which queue for what, and why `.userInteractive` is not a default.
//  6. `sync` reentrancy: why `queue.sync` inside `queue.async` deadlocks.
//

import Foundation

/// A mutex-protected box. Used by the drills so the sample code is race-free
/// under strict concurrency checking, which is what you want to model in an
/// interview even when the compiler is lenient.
final class VP3LockedBox<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: Value

    init(_ value: Value) {
        storage = value
    }

    func withValue<T>(_ body: (inout Value) -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body(&storage)
    }
}

enum VP3DispatchDrills {

    // MARK: - 1. Serial vs concurrent

    /// A serial queue runs blocks one at a time, in submission order.
    /// A concurrent queue starts them in order but they finish out of order.
    static func serialOrdering(count: Int = 6) -> [Int] {
        let queue = DispatchQueue(label: "com.vp3.serial")
        let box = VP3LockedBox<[Int]>([])

        for value in 0..<count {
            queue.async {
                box.withValue { $0.append(value) }
            }
        }

        // `sync` on the same serial queue is a barrier: everything enqueued
        // before it has finished by the time it returns.
        queue.sync {}
        return box.withValue { $0 }
    }

    /// Concurrent queue: submission order is preserved, completion order is
    /// not. Never assert on the output order of this function.
    static func concurrentCompletionOrder(count: Int = 6) -> [Int] {
        let queue = DispatchQueue(label: "com.vp3.concurrent", attributes: .concurrent)
        let group = DispatchGroup()
        let box = VP3LockedBox<[Int]>([])

        for value in 0..<count {
            group.enter()
            queue.async {
                // Stagger so completion order is visibly not submission order.
                Thread.sleep(forTimeInterval: Double(count - value) * 0.002)
                box.withValue { $0.append(value) }
                group.leave()
            }
        }

        group.wait()
        return box.withValue { $0 }
    }

    // MARK: - 2. DispatchGroup fan-out / fan-in

    /// Splits the work across a concurrent queue and blocks until every chunk
    /// reports. `chunkSize` is the memory / parallelism trade-off to discuss.
    static func parallelSum(_ values: [Int], chunkSize: Int = 256) -> Int {
        guard !values.isEmpty, chunkSize > 0 else { return 0 }

        let queue = DispatchQueue(label: "com.vp3.sum", attributes: .concurrent)
        let group = DispatchGroup()
        let total = VP3LockedBox(0)

        var start = 0
        while start < values.count {
            let end = min(start + chunkSize, values.count)
            let chunk = Array(values[start..<end])

            group.enter()
            queue.async {
                let partial = chunk.reduce(0, +)
                total.withValue { $0 += partial }
                group.leave()
            }

            start = end
        }

        group.wait()
        return total.withValue { $0 }
    }

    /// The same fan-out without blocking: useful when the caller is already on
    /// a background queue or the UI must stay responsive.
    static func parallelSumAsync(
        _ values: [Int],
        chunkSize: Int = 256,
        completion: @escaping @Sendable (Int) -> Void
    ) {
        guard !values.isEmpty, chunkSize > 0 else {
            completion(0)
            return
        }

        let queue = DispatchQueue(label: "com.vp3.sum.async", attributes: .concurrent)
        let group = DispatchGroup()
        let total = VP3LockedBox(0)

        var start = 0
        while start < values.count {
            let end = min(start + chunkSize, values.count)
            let chunk = Array(values[start..<end])

            group.enter()
            queue.async {
                let partial = chunk.reduce(0, +)
                total.withValue { $0 += partial }
                group.leave()
            }

            start = end
        }

        group.notify(queue: .main) {
            completion(total.withValue { $0 })
        }
    }

    // MARK: - 3. Deadlocks (describe, do not run)

    /// The three deadlocks an iOS interviewer expects you to name.
    enum Deadlock: String, CaseIterable, Identifiable {
        case syncOnCurrentQueue
        case syncFromMainThread
        case nestedSyncOnSerialQueue

        var id: String { rawValue }

        var title: String {
            switch self {
            case .syncOnCurrentQueue:
                "queue.sync from inside the same serial queue"
            case .syncFromMainThread:
                "DispatchQueue.main.sync from the main thread"
            case .nestedSyncOnSerialQueue:
                "Two serial queues that sync into each other"
            }
        }

        var explanation: String {
            switch self {
            case .syncOnCurrentQueue:
                """
                The block is already running on the serial queue. `sync` waits for \
                the queue to become free, but the queue cannot become free until \
                the current block returns. Classic self-deadlock.
                """
            case .syncFromMainThread:
                """
                `main.sync` enqueues work on the main queue and blocks the main \
                thread waiting for it. The main thread is the thing that would run \
                it. Instant hang, and the watchdog kills the app.
                """
            case .nestedSyncOnSerialQueue:
                """
                Queue A holds its block and syncs onto B; B holds its block and \
                syncs onto A. Neither can progress. Fix: never `sync` across two \
                queues in both directions, or use a single serial queue.
                """
            }
        }

        var fix: String {
            switch self {
            case .syncOnCurrentQueue:
                "Use `async`, or read the value directly if you are already on the queue."
            case .syncFromMainThread:
                "Use `DispatchQueue.main.async`; `sync` to main is almost always a design smell."
            case .nestedSyncOnSerialQueue:
                "Collapse to one serial queue, or use a lock / actor for shared state."
            }
        }
    }

    // MARK: - 4. QoS

    static func qosExplanation(_ qos: DispatchQoS.QoSClass) -> String {
        switch qos {
        case .userInteractive:
            "Main thread work that must finish this frame: animation, drawing, input."
        case .userInitiated:
            "User is waiting: opening a document, tapping a button that loads data."
        case .utility:
            "Visible progress but not blocking: downloads, imports, indexing."
        case .background:
            "Invisible maintenance: cleanup, prefetch, log upload."
        case .default:
            "Unspecified. Inherits from the submitting context. Avoid relying on it."
        case .unspecified:
            "No QoS. The system infers it. Only used for queue attributes, not tasks."
        @unknown default:
            "Unknown QoS class."
        }
    }

    /// Demonstrates priority inversion in one line: a high-QoS task that waits on
    /// a low-QoS lock can be starved. The fix is to not share a lock across QoS
    /// classes, or to use `os_unfair_lock` / an actor and keep critical sections
    /// tiny.
    static func priorityInversionNote() -> String {
        """
        High-QoS work blocks on a lock held by low-QoS work. The scheduler may \
        keep running low-QoS work slowly, so the high-QoS task waits far longer \
        than expected. GCD mitigates this with priority boosting, but the real fix \
        is to shorten the critical section and avoid cross-QoS shared locks.
        """
    }
}
