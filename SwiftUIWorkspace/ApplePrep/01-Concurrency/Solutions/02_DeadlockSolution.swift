//
//  02_DeadlockSolution.swift
//  ApplePrep / 01-Concurrency / Solutions
//
//  The fix interviewers want to hear: detect that you are already on the
//  queue, and run the work inline instead of dispatching.
//
//  `DispatchQueue.getSpecific(key:)` returns the value set with
//  `setSpecific(key:value:)` only when the caller is executing on that queue.
//  That gives you an "am I already here?" check with no locking.
//
//  Two things to say out loud:
//  • `queue.sync` from the same serial queue is a guaranteed deadlock.
//  • A concurrent queue would not deadlock here, but it would also stop
//    ordering the writes, which is usually why the queue was serial.
//

import Foundation

enum AP02DeadlockSolution {
    static func readValue(
        on queue: DispatchQueue,
        key: DispatchSpecificKey<Int>,
        value: Int
    ) -> Int {
        if DispatchQueue.getSpecific(key: key) != nil {
            // Already executing on `queue`; a sync would deadlock.
            return value
        }

        var result = 0
        queue.sync {
            result = value
        }
        return result
    }
}
