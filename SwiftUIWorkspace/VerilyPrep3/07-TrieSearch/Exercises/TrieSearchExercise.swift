//
//  TrieSearchExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  Implement a trie that supports insert and search, then extend it to group
//  anagrams and to search with a single-character wildcard.
//
//  TARGET
//  insert/contains O(length of word). Prefix search returns every stored word.
//  `.` matches exactly one character. Anagram grouping in O(n · k log k).
//
//  Reference: ../TrieSearchPractice.swift
//

import Foundation

// MARK: - Node

final class VP3TrieNodeExercise {
    var children: [Character: VP3TrieNodeExercise] = [:]
    var isWord = false
    /// The stored word, so callers do not rebuild it while walking.
    var word: String?
}

// MARK: - Trie

struct VP3TrieExercise {
    private let root = VP3TrieNodeExercise()

    func insert(_ word: String) {
        // TODO: walk/create nodes, mark the terminal.
        fatalError("Implement, then compare with ../TrieSearchPractice.swift")
    }

    func contains(_ word: String) -> Bool {
        fatalError("Not implemented")
    }

    func hasPrefix(_ prefix: String) -> Bool {
        fatalError("Not implemented")
    }

    func words(withPrefix prefix: String) -> [String] {
        fatalError("Not implemented")
    }

    /// `.` matches exactly one character.
    func matches(pattern: String) -> [String] {
        fatalError("Not implemented")
    }

    /// Follow-up: remove and prune empty branches.
    @discardableResult
    func remove(_ word: String) -> Bool {
        fatalError("Not implemented")
    }
}

// MARK: - Anagrams

enum VP3AnagramsExercise {
    /// Sorted-letters key. O(n · k log k) where k is the longest word.
    static func groups(_ words: [String]) -> [[String]] {
        fatalError("Not implemented")
    }
}
