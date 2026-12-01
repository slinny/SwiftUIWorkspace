//
//  18_FlakyTestPractice.swift
//  ApplePrep / 06-Testing
//
//  WHY THIS DRILL
//  A test that depends on global mutable state passes alone and fails in a
//  suite. Interviewers ask "what makes a test flaky?" and then listen for
//  whether you mention ordering and shared state, not just "timing".
//
//  PROMPT
//  Two independent tests each create a counter and expect the first increment
//  to be 1. One of them fails depending on order. Fix the design, not the
//  assertion.
//

import Foundation

enum AP18SharedCounterPractice {
    /* starter code with error

    private(set) static var count = 0

    static func increment() -> Int {
        count += 1
        return count
    }

    static func reset() {
        count = 0
    }

    */

    static func increment() -> Int {
        // TODO: give each caller its own state instead of a static counter.
        0
    }
}
