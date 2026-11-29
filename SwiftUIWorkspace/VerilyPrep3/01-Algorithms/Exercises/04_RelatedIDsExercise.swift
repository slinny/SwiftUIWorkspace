//
//  04_RelatedIDsExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  Each element has a unique id and three properties. Two elements are related
//  if they share any property. Return all related id pairs.
//
//      E1: id1, p1, p2, p3
//      E2: id2, p1, p6, p5
//      E3: id3, p3, p7, p8
//
//      -> [["id1", "id2"], ["id1", "id3"]]
//
//  The reported output is *pairs*, not groups. Clarify that before coding.
//
//  TARGET
//  O(total properties) with an inverted index, not O(n²) comparison.
//  Emit each pair once, deterministically. An element sharing two properties
//  with the same peer must still produce one pair.
//
//  FOLLOW-UP
//  If the interviewer says "groups", switch to union-find over connected
//  components.
//
//  Reference: ../04_RelatedIDs.swift
//

import Foundation

enum VP3RelatedIDsExercise {

    struct Element: Equatable, Sendable {
        let id: String
        let properties: [String]

        init(id: String, properties: [String]) {
            self.id = id
            self.properties = properties
        }
    }

    static func relatedPairs(_ elements: [Element]) -> [[String]] {
        // TODO: property -> ids, then dedupe pairs.
        fatalError("Implement, then compare with ../04_RelatedIDs.swift")
    }

    static func relatedGroups(_ elements: [Element]) -> [[String]] {
        // TODO: union-find over shared properties.
        fatalError("Not implemented")
    }
}
