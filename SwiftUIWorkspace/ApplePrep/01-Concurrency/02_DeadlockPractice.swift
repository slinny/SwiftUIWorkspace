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
//  The starter code below hangs the process when called from its own queue.
//  It is kept as a comment so the project builds and previews stay alive.
//

import Foundation

enum AP02DeadlockPractice {
    /* starter code with error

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

    */

    static func readValue(
        on queue: DispatchQueue,
        key: DispatchSpecificKey<Int>,
        value: Int
    ) -> Int {
        // TODO: detect that you are already on `queue` and avoid `sync`.
        if DispatchQueue.getSpecific(key: key) != nil {
            return value
        }
        
        return queue.sync {
            value
        }
    }
}
