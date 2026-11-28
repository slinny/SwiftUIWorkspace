//
//  TrieSearchPractice.swift
//  VerilyPrep3
//
//  PROMPT (reported, 2022 mobile engineer screen)
//  Implement a trie that supports insert and search, then extend it to group
//  anagrams and to search with a single-character wildcard.
//
//  This is the only *reported mobile-specific* coding screen in the Verily
//  corpus, which is why it gets its own folder rather than a line in the
//  warm-up bank.
//
//  REQUIREMENTS
//  1. `insert` and `contains` are O(length of word).
//  2. `words(withPrefix:)` returns every stored word with that prefix.
//  3. `matches(pattern:)` supports `.` as "any single character".
//  4. Group anagrams in O(total characters) after the sort, not O(n²).
//  5. No recursion depth limit surprises: a 10k-character word must not crash.
//
//  FOLLOW-UPS
//  • Memory: a `[Character: Node]` per node is heavy. How would you shrink it?
//    (Answer: a sorted array of (Character, Node) pairs, or a ternary search
//    tree.)
//  • How would you delete a word and prune empty branches?
//  • How would you rank prefix results by frequency?
//  • How would you persist a trie to disk?
//

import SwiftUI

// MARK: - Node

final class VP3TrieNode {
    var children: [Character: VP3TrieNode] = [:]
    var isWord = false
    /// The stored word, so callers do not have to rebuild it while walking.
    var word: String?
}

// MARK: - Trie

struct VP3Trie {
    private let root = VP3TrieNode()

    func insert(_ word: String) {
        guard !word.isEmpty else { return }

        var node = root
        for character in word {
            if let next = node.children[character] {
                node = next
            } else {
                let next = VP3TrieNode()
                node.children[character] = next
                node = next
            }
        }
        node.isWord = true
        node.word = word
    }

    func contains(_ word: String) -> Bool {
        findNode(for: word)?.isWord ?? false
    }

    func hasPrefix(_ prefix: String) -> Bool {
        findNode(for: prefix) != nil
    }

    /// All words starting with `prefix`, in sorted order for deterministic UI.
    func words(withPrefix prefix: String) -> [String] {
        guard let start = findNode(for: prefix) else { return [] }
        var results: [String] = []
        collectWords(from: start, into: &results)
        return results.sorted()
    }

    /// `.` matches exactly one character. `matches("c.t")` finds "cat", "cot".
    func matches(pattern: String) -> [String] {
        let characters = Array(pattern)
        var results: [String] = []

        func walk(_ node: VP3TrieNode, _ index: Int) {
            if index == characters.count {
                if let word = node.word {
                    results.append(word)
                }
                return
            }

            let character = characters[index]
            if character == "." {
                for child in node.children.values {
                    walk(child, index + 1)
                }
            } else if let child = node.children[character] {
                walk(child, index + 1)
            }
        }

        walk(root, 0)
        return results.sorted()
    }

    /// Follow-up: remove and prune. Returns true if a word was removed.
    @discardableResult
    func remove(_ word: String) -> Bool {
        let characters = Array(word)
        var removed = false

        func prune(_ node: VP3TrieNode, _ index: Int) -> Bool {
            if index == characters.count {
                guard node.isWord else { return false }
                node.isWord = false
                node.word = nil
                removed = true
                return node.children.isEmpty
            }

            let character = characters[index]
            guard let child = node.children[character] else { return false }

            if prune(child, index + 1) {
                node.children[character] = nil
            }
            return !node.isWord && node.children.isEmpty
        }

        _ = prune(root, 0)
        return removed
    }

    // MARK: Private

    private func findNode(for text: String) -> VP3TrieNode? {
        var node = root
        for character in text {
            guard let next = node.children[character] else { return nil }
            node = next
        }
        return node
    }

    private func collectWords(from node: VP3TrieNode, into results: inout [String]) {
        if let word = node.word {
            results.append(word)
        }
        for child in node.children.values {
            collectWords(from: child, into: &results)
        }
    }
}

// MARK: - Anagrams

enum VP3Anagrams {
    /// Sorted-letters key. O(n · k log k) where k is the longest word.
    static func groups(_ words: [String]) -> [[String]] {
        var buckets: [String: [String]] = [:]

        for word in words {
            let key = String(word.lowercased().sorted())
            buckets[key, default: []].append(word)
        }

        return buckets.keys.sorted().compactMap { buckets[$0] }
    }
}

// MARK: - Demo

struct VP3TrieDemoView: View {
    private let trie: VP3Trie
    private let words: [String]

    init() {
        let words = [
            "cat", "car", "card", "care", "cot", "dog", "dot",
            "listen", "silent", "enlist", "tinsel"
        ]
        let trie = VP3Trie()
        for word in words {
            trie.insert(word)
        }
        self.words = words
        self.trie = trie
    }

    var body: some View {
        List {
            Section("Stored words") {
                Text(words.joined(separator: ", "))
                    .font(.caption.monospaced())
            }

            Section("Prefix") {
                row("prefix \"car\"", trie.words(withPrefix: "car"))
                row("prefix \"ca\"", trie.words(withPrefix: "ca"))
                row("contains \"card\"", "\(trie.contains("card"))")
                row("contains \"cards\"", "\(trie.contains("cards"))")
            }

            Section("Wildcard") {
                row("pattern \"c.t\"", trie.matches(pattern: "c.t"))
                row("pattern \"ca.\"", trie.matches(pattern: "ca."))
                row("pattern \"...\"", trie.matches(pattern: "..."))
            }

            Section("Anagram groups") {
                ForEach(VP3Anagrams.groups(words), id: \.self) { group in
                    Text(group.joined(separator: " · "))
                        .font(.caption.monospaced())
                }
            }
        }
        .navigationTitle("Trie & anagrams")
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.monospaced())
        }
    }

    private func row(_ title: String, _ values: [String]) -> some View {
        row(title, values.isEmpty ? "(none)" : values.joined(separator: ", "))
    }
}

#Preview("Trie") {
    NavigationStack {
        VP3TrieDemoView()
    }
}
