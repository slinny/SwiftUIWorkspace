//
//  21_FixTheBugPractice.swift
//  ApplePrep / 08-PracticalRounds
//
//  WHY THIS DRILL
//  The other reported practical format: a small, plausible bug in an app you
//  did not write. The bug is never a crash — it is a wrong result users can
//  live with for a while, which is why it shipped.
//
//  PROMPT
//  Users report that search misses results they can see in the list. Find the
//  bug, fix it, and add the test that would have caught it. Say what else you
//  would check before changing the code.
//

import Foundation

enum AP21SearchPractice {
    /* starter code with error

    static func filter(_ names: [String], query: String) -> [String] {
        guard !query.isEmpty else { return names }
        return names.filter { $0.hasPrefix(query) }
    }

    */

    static func filter(_ names: [String], query: String) -> [String] {
        // TODO: match anywhere in the string, case-insensitively.
        []
    }
}
