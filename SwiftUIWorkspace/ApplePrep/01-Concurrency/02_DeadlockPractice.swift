//
//  02_DeadlockPractice.swift
//  ApplePrep / 01-Concurrency
//
//  WHY THIS DRILL
//  Same Wallet-team report: the other half of the technical rounds were
//  deadlocks. The classic iOS deadlock is not exotic: it is `queue.sync`
//  called from work already running on that serial queue.
//
//  PROMPT
//  `readValue` is safe from any thread except the one it is named after.
//  Reproduce the hang, explain why `DispatchQueue.getSpecific` can see it,
//  and make the call reentrant without switching to a concurrent queue.
//
//  NOTE
//  Running this practice file's preview inside `queue.sync` will hang the
//  app. That is the point. The solution file shows the guard.
//

import Foundation

enum AP02DeadlockPractice {
    /// A read that forwards to a serial queue.
    /// Call it from inside that same queue and the process stops here.
    static func readValue(
        on queue: DispatchQueue,
        key: DispatchSpecificKey<Int>,
        value: Int
    ) -> Int {
        var result = 0
        queue.sync {
            result = value
        }
        return result
    }
}
