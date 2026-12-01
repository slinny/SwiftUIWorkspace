//
//  17_AsyncTestPractice.swift
//  ApplePrep / 06-Testing
//
//  WHY THIS DRILL
//  The most common async-test bug is asserting before the work finishes. It
//  passes on a fast machine and fails in CI. The drill is to see the race in
//  code that looks reasonable.
//
//  PROMPT
//  `observedValue()` starts work and returns immediately. Write the version a
//  correct test can assert on, then write the test. No sleeps.
//

import Foundation

enum AP17AsyncTestPractice {
    /* starter code with error

    static func observedValue() async -> Int {
        var value = 0

        Task {
            // Stands in for a network or disk read.
            value = 1
        }

        return value      // almost always 0
    }

    */

    static func observedValue() async -> Int {
        // TODO: await the work before returning.
        0
    }
}
