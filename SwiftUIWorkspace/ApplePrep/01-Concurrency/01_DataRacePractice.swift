//
//  01_DataRacePractice.swift
//  ApplePrep / 01-Concurrency
//
//  WHY THIS DRILL
//  "Find and fix the data race" is the single most-reported Apple iOS
//  technical round (Blind, fall 2023, Wallet/NYC senior loop; repeated by a
//  2025 recruiter account). This is the smallest version of that round.
//
//  PROMPT
//  `run()` is called from eight threads. The answer should always be
//  threads * iterations. It is not. Explain why, then fix it three ways:
//  a lock, a serial queue, and an actor. Say which one you would ship and why.
//
//  GRADED
//  Do you name the conflicting accesses, or just wrap things until it stops?
//  A fix that accidentally serialises everything is a pass, but a slow one.
//

import SwiftUI

enum AP01DataRacePractice {
    /* starter code with error

    final class Box {
        var total = 0
    }

    static func run(threads: Int = 8, iterations: Int = 1_000) -> Int {
        let box = Box()
        DispatchQueue.concurrentPerform(iterations: threads) { _ in
            for _ in 0..<iterations {
                box.total += 1
            }
        }
        return box.total
    }

    */

    static func run(threads: Int = 8, iterations: Int = 1_000) -> Int {
        // TODO: replace the starter code with a correct implementation.
        0
    }
}

#Preview("01 Data race — practice") {
    // Stub returns 0 until you implement `run()`.
    Text("total: \(AP01DataRacePractice.run())")
        .monospaced()
        .padding()
}
