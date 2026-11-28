//
//  02_BarrierAndLocks.swift
//  VerilyPrep3
//
//  The follow-up to every GCD question: "how would you protect shared state?"
//  There are four answers, and you should be able to compare them:
//
//    serial queue        simplest, but serialises reads too
//    concurrent + barrier  parallel reads, exclusive writes
//    NSLock / os_unfair_lock  fine-grained, easy to get wrong
//    actor               compiler-checked, async-only
//
//  This file implements the same counter four ways so the trade-offs are
//  concrete. All four are exercised by `VP3ConcurrencyDemoView`.
//

import Foundation

// MARK: - Concurrent queue with barrier writes

/// Reader-writer cache. Reads run in parallel; writes take a barrier, which
/// waits for all in-flight reads and blocks new ones until the write finishes.
final class VP3ReadWriteCache<Key: Hashable, Value>: @unchecked Sendable {
    private let queue = DispatchQueue(
        label: "com.vp3.readwrite",
        attributes: .concurrent
    )
    private var storage: [Key: Value] = [:]

    func value(for key: Key) -> Value? {
        queue.sync { storage[key] }
    }

    func set(_ value: Value, for key: Key) {
        queue.async(flags: .barrier) {
            self.storage[key] = value
        }
    }

    /// One barrier for a batch of writes. Cheaper than N barriers.
    func setMany(_ values: [Key: Value]) {
        queue.async(flags: .barrier) {
            self.storage.merge(values) { _, new in new }
        }
    }

    func snapshot() -> [Key: Value] {
        queue.sync { storage }
    }

    func removeAll() {
        queue.async(flags: .barrier) {
            self.storage.removeAll()
        }
    }

    /// Synchronous barrier, used when the caller must observe the write before
    /// returning (for example, before handing the object to another thread).
    func setSynchronously(_ value: Value, for key: Key) {
        queue.sync(flags: .barrier) {
            self.storage[key] = value
        }
    }
}

// MARK: - NSLock

final class VP3LockedCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0

    func increment() {
        lock.lock()
        count += 1
        lock.unlock()
    }

    /// `defer` is not optional here: an early return inside the critical section
    /// without unlocking is the most common lock bug in review.
    func incrementSafely() {
        lock.lock()
        defer { lock.unlock() }
        count += 1
    }

    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return count
    }
}

// MARK: - Actor

/// The modern answer. The compiler enforces the isolation, but every call is a
/// potential suspension point, so you cannot hold the value across an `await`.
actor VP3ActorCounter {
    private(set) var value = 0

    func increment() {
        value += 1
    }

    func add(_ amount: Int) {
        value += amount
    }
}

// MARK: - Serial queue

final class VP3SerialQueueCounter: @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.vp3.serial.counter")
    private var count = 0

    func increment() {
        queue.async {
            self.count += 1
        }
    }

    /// Blocks until all previously enqueued increments have run.
    func value() -> Int {
        queue.sync { count }
    }
}

// MARK: - The comparison the interviewer wants

enum VP3ConcurrencyChoice {
    static let guidance: [(title: String, detail: String)] = [
        (
            "Serial queue",
            "Best default for small mutable state. Reads serialise with writes, which is usually fine and much harder to get wrong."
        ),
        (
            "Concurrent + barrier",
            "Use when reads vastly outnumber writes and reads are expensive. The barrier is exclusive, so a slow write stalls every reader."
        ),
        (
            "NSLock",
            "Lowest overhead for a tiny critical section. You own the pairing; a missing unlock is a hang, not a compile error."
        ),
        (
            "Actor",
            "Preferred in new Swift code. Isolation is checked, but `await` at every access makes it a poor fit for synchronous hot paths."
        )
    ]

    static func recommendation(for scenario: String) -> String {
        switch scenario {
        case "image cache":
            "Concurrent queue + barrier, or `NSCache` which is already thread-safe."
        case "analytics counters":
            "Actor or `NSLock`; the critical section is a single increment."
        case "database writes":
            "One serial queue per database. Do not parallelise writes to the same file."
        case "UI state":
            "Main actor. No lock needed; keep the state off background threads entirely."
        default:
            "Start with a serial queue or an actor. Optimise only after Instruments shows contention."
        }
    }
}
