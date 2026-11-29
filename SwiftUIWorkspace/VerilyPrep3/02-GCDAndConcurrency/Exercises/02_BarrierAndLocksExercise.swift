//
//  02_BarrierAndLocksExercise.swift
//  VerilyPrep3
//
//  DRILLS
//  Implement the same counter four ways, then explain the trade-off:
//
//  1. Concurrent queue with barrier writes (reader-writer cache).
//  2. NSLock.
//  3. Actor.
//  4. Serial queue.
//
//  TARGET
//  No torn reads. Writes are exclusive. Every lock is released on every path.
//
//  Reference: ../02_BarrierAndLocks.swift
//

import Foundation

// MARK: - 1. Concurrent queue + barrier

final class VP3ReadWriteCacheExercise<Key: Hashable, Value> {
    init() {}

    func value(for key: Key) -> Value? {
        // TODO: parallel read.
        fatalError("Implement, then compare with ../02_BarrierAndLocks.swift")
    }

    func set(_ value: Value, for key: Key) {
        // TODO: async barrier write.
        fatalError("Not implemented")
    }

    func setMany(_ values: [Key: Value]) {
        // TODO: one barrier for the whole batch.
        fatalError("Not implemented")
    }

    func snapshot() -> [Key: Value] {
        fatalError("Not implemented")
    }

    func removeAll() {
        fatalError("Not implemented")
    }

    /// Synchronous barrier: the caller must observe the write before returning.
    func setSynchronously(_ value: Value, for key: Key) {
        fatalError("Not implemented")
    }
}

// MARK: - 2. NSLock

final class VP3LockedCounterExercise {
    func increment() {
        // TODO: lock, mutate, unlock.
        fatalError("Implement, then compare with ../02_BarrierAndLocks.swift")
    }

    func incrementSafely() {
        // TODO: same, but with `defer`.
        fatalError("Not implemented")
    }

    var value: Int {
        fatalError("Not implemented")
    }
}

// MARK: - 3. Actor

actor VP3ActorCounterExercise {
    private(set) var value = 0

    func increment() {
        fatalError("Implement, then compare with ../02_BarrierAndLocks.swift")
    }

    func add(_ amount: Int) {
        fatalError("Not implemented")
    }
}

// MARK: - 4. Serial queue

final class VP3SerialQueueCounterExercise {
    func increment() {
        fatalError("Implement, then compare with ../02_BarrierAndLocks.swift")
    }

    /// Blocks until every previously enqueued increment has run.
    func value() -> Int {
        fatalError("Not implemented")
    }
}
