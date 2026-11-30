//
//  01_DataRaceSolution.swift
//  ApplePrep / 01-Concurrency / Solutions
//
//  Reference fix. Three levels, cheapest first.
//
//  1. NSLock around the mutation. Correct, and what you write in an interview
//     because it is three lines and obviously right.
//  2. A serial queue. Same effect, more allocation, better for batching.
//  3. An actor. The modern answer; note that `await` at the call site means
//     the loop can interleave, which is fine here because each add is atomic.
//
//  What an interviewer listens for: you keep the critical section small, and
//  you can say why you did not put the whole loop behind a lock.
//

import Foundation

enum AP01DataRaceSolution {
    final class LockedBox: @unchecked Sendable {
        private let lock = NSLock()
        private var total = 0

        func increment() {
            lock.lock()
            total += 1
            lock.unlock()
        }

        var value: Int {
            lock.lock()
            defer { lock.unlock() }
            return total
        }
    }

    static func run(threads: Int = 8, iterations: Int = 1_000) -> Int {
        let box = LockedBox()
        DispatchQueue.concurrentPerform(iterations: threads) { _ in
            for _ in 0..<iterations {
                box.increment()
            }
        }
        return box.value
    }

    /// The actor version, for when you want to show the modern answer.
    actor Box {
        private(set) var total = 0

        func increment() {
            total += 1
        }
    }

    static func runWithActor(threads: Int = 8, iterations: Int = 1_000) async -> Int {
        let box = Box()
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<threads {
                group.addTask {
                    for _ in 0..<iterations {
                        await box.increment()
                    }
                }
            }
        }
        return await box.total
    }
}
