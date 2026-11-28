//
//  05_FunWithDoubles.swift
//  VerilyPrep3
//
//  PROMPT (reported, Jan 2026 onsite)
//  Part 1 — Given an array of integers, double each element and concatenate.
//      [1, 2, 4] -> [1, 2, 4, 2, 4, 8]
//
//  Part 2 — Given an output that may or may not come from part 1, identify the
//  inverse.
//      [1, 2, 4, 2, 4, 8] -> [1, 2, 4]
//      [4, 2, 8, 16]      -> [2, 8]
//      [1, 4]             -> NO INVERSE
//
//  ⚠️ THE POINT OF THIS DRILL
//  The reported third example does not satisfy the stated transformation.
//  If output = original ++ 2*original, then for [4, 2, 8, 16] the only possible
//  split is original = [4, 2] and doubled = [8, 16], but 2*[4, 2] is [8, 4].
//  So [2, 8] is not recoverable under the rule as written.
//
//  This is exactly the Verily interview pattern: an underspecified prompt with
//  an example that does not type-check. Do not silently invent a rule. Say:
//  "the third example doesn't fit — is the transform concatenate, interleave,
//  or is the array sorted first?" Then implement the rule you agreed on.
//
//  REQUIREMENTS
//  1. `doubleAndConcatenate` is O(n) time, O(n) space.
//  2. `inverse` returns nil rather than guessing when the halves disagree.
//  3. Never index out of bounds on odd-length or empty input.
//
//  FOLLOW-UPS
//  • What if the original array is sorted? Does that make the example work?
//  • Can you do the inverse in O(1) extra space?
//  • What if values can overflow when doubled?
//

import Foundation

enum VP3FunWithDoubles {

    // MARK: - Part 1

    static func doubleAndConcatenate(_ array: [Int]) -> [Int] {
        array + array.map { $0 * 2 }
    }

    // MARK: - Part 2

    /// Strict interpretation of "double each element and concatenate".
    ///
    /// The output length must be exactly twice the original, and the second
    /// half must equal the doubled first half.
    static func inverse(_ output: [Int]) -> [Int]? {
        guard !output.isEmpty, output.count.isMultiple(of: 2) else { return nil }

        let half = output.count / 2
        let original = Array(output[..<half])
        let doubled = Array(output[half...])

        guard doubled == original.map({ $0 * 2 }) else { return nil }
        return original
    }

    /// Explains *why* an input has no inverse. Useful for the "narrate your
    /// reasoning" part of the screen.
    static func diagnose(_ output: [Int]) -> String {
        guard !output.isEmpty else { return "Empty input: no inverse." }
        guard output.count.isMultiple(of: 2) else {
            return "Odd length \(output.count): a concatenation of n and 2n always has even length."
        }

        let half = output.count / 2
        let original = Array(output[..<half])
        let doubled = Array(output[half...])
        let expected = original.map { $0 * 2 }

        if doubled == expected {
            return "Valid: original \(original), doubled \(expected)."
        }
        return """
        No inverse under concatenation. \
        First half \(original) would require second half \(expected), but got \(doubled). \
        Ask the interviewer whether the transform is concatenate, interleave, or sort-then-concatenate.
        """
    }

    /// Alternative interpretation worth offering out loud: the output is
    /// `2*original` followed by `original`.
    static func inverseDoubledFirst(_ output: [Int]) -> [Int]? {
        guard !output.isEmpty, output.count.isMultiple(of: 2) else { return nil }
        let half = output.count / 2
        let doubled = Array(output[..<half])
        let original = Array(output[half...])
        guard doubled == original.map({ $0 * 2 }) else { return nil }
        return original
    }

    /// Third interpretation: the array is sorted before concatenation.
    /// This is the only reading that makes the reported [4, 2, 8, 16] example
    /// plausible, and even then the halves are [2, 8] and [4, 16].
    static func inverseSorted(_ output: [Int]) -> [Int]? {
        let sorted = output.sorted()
        return inverse(sorted)
    }
}
