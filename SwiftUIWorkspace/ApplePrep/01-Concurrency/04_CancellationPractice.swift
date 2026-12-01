//
//  04_CancellationPractice.swift
//  ApplePrep / 01-Concurrency
//
//  WHY THIS DRILL
//  Swift cancellation is cooperative: cancelling a task sets a flag, and
//  nothing stops unless your code checks it. Candidates lose points by
//  cancelling a download and then reporting success because the loop finished.
//
//  PROMPT
//  `process` walks a thousand items. Cancel the enclosing task and it keeps
//  going. Make cancellation take effect promptly, return the partial count,
//  and explain what changed at the call site.
//

import Foundation

enum AP04CancellationPractice {
    /* starter code with error

    static func process(count: Int = 1_000) async -> Int {
        var done = 0
        for _ in 0..<count {
            await Task.yield()
            done += 1
        }
        return done
    }

    */

    static func process(count: Int = 1_000) async -> Int {
        // TODO: stop early when the enclosing task is cancelled.
        0
    }
}
