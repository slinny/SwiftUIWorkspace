//
//  21_FixTheBugSolution.swift
//  ApplePrep / 08-PracticalRounds / Solutions
//
//  Two bugs, and interviewers like this one because the second is easy to miss:
//  1. `hasPrefix` only matches the start of the string.
//  2. It is case-sensitive, so "ap" misses "Apple" in practice for real users
//     who type lowercase.
//
//  Fix both with `localizedCaseInsensitiveContains`. It is locale-aware, which
//  matters for a company that ships in every language.
//
//  Before changing the code you would check: is this the same function the
//  list uses? Are there tests? Does the query get trimmed? Is diacritic
//  folding expected ("cafe" finding "café")?
//

import Foundation

enum AP21SearchSolution {
    static func filter(_ names: [String], query: String) -> [String] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return names }
        return names.filter { $0.localizedCaseInsensitiveContains(trimmed) }
    }
}
