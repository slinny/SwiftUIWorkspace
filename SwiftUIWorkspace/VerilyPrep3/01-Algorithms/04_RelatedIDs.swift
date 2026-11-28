//
//  04_RelatedIDs.swift
//  VerilyPrep3
//
//  PROMPT (reported, Sep 2026 screening)
//  Each element has a unique id and 3 properties. Two elements are related if
//  they share any of the 3 properties. Return all related id pairs.
//
//      E1: id1, p1, p2, p3
//      E2: id2, p1, p6, p5
//      E3: id3, p3, p7, p8
//
//      -> [["id1", "id2"], ["id1", "id3"]]
//
//  Note the expected output is *pairs*, not connected components. That is the
//  ambiguity to clarify before coding: pairs or groups?
//
//  REQUIREMENTS
//  1. O(total properties) time using an inverted index, not O(n^2) comparison.
//  2. Emit each pair once, in a deterministic order.
//  3. Handle an element that shares two properties with the same peer.
//
//  FOLLOW-UPS
//  • What if the answer should be connected components instead of pairs?
//  • What if there are 30 properties per element?
//  • How would you page this over millions of elements?
//

import Foundation

enum VP3RelatedIDs {

    struct Element: Equatable, Sendable {
        let id: String
        let properties: [String]

        init(id: String, properties: [String]) {
            self.id = id
            self.properties = properties
        }
    }

    // MARK: - Pairs (matches the reported expected output)

    static func relatedPairs(_ elements: [Element]) -> [[String]] {
        // property -> ids that carry it
        var index: [String: [String]] = [:]
        for element in elements {
            for property in element.properties {
                index[property, default: []].append(element.id)
            }
        }

        var seen = Set<String>()
        var pairs: [[String]] = []

        for element in elements {
            for property in element.properties {
                for other in index[property] ?? [] where other != element.id {
                    let key = element.id < other
                        ? "\(element.id)|\(other)"
                        : "\(other)|\(element.id)"
                    guard seen.insert(key).inserted else { continue }
                    pairs.append([element.id, other])
                }
            }
        }

        return pairs
    }

    // MARK: - Follow-up: connected components

    /// Union-find over ids that share any property. Returns groups sorted by
    /// first appearance. This is the answer if the interviewer says "groups".
    static func relatedGroups(_ elements: [Element]) -> [[String]] {
        var parent: [String: String] = [:]
        var order: [String] = []

        func find(_ id: String) -> String {
            var root = id
            while let next = parent[root], next != root {
                root = next
            }
            // Path compression
            var current = id
            while let next = parent[current], next != root {
                parent[current] = root
                current = next
            }
            return root
        }

        func union(_ lhs: String, _ rhs: String) {
            let leftRoot = find(lhs)
            let rightRoot = find(rhs)
            guard leftRoot != rightRoot else { return }
            parent[rightRoot] = leftRoot
        }

        for element in elements where parent[element.id] == nil {
            parent[element.id] = element.id
            order.append(element.id)
        }

        var index: [String: String] = [:]
        for element in elements {
            for property in element.properties {
                if let existing = index[property] {
                    union(existing, element.id)
                } else {
                    index[property] = element.id
                }
            }
        }

        var groups: [String: [String]] = [:]
        for id in order {
            groups[find(id), default: []].append(id)
        }

        return order.compactMap { groups[find($0)] }.reduce(into: [[String]]()) { result, group in
            if !result.contains(group) { result.append(group) }
        }
    }
}
