//
//  05_FunWithDoublesExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  Part 1 — Given an array of integers, double each element and concatenate.
//      [1, 2, 4] -> [1, 2, 4, 2, 4, 8]
//
//  Part 2 — Given an output that may or may not come from part 1, identify the
//  inverse.
//      [1, 2, 4, 2, 4, 8] -> [1, 2, 4]
//      [4, 2, 8, 16]      -> [2, 8]
//      [1, 4]             -> NO INVERSE
//
//  ⚠️ Before coding: the reported `[4, 2, 8, 16] -> [2, 8]` example does not
//  satisfy the stated transformation. Under `original ++ 2*original`, the
//  second half must be twice the first. Ask which rule the interviewer means,
//  then implement the rule you agreed on. Do not silently invent one.
//
//  TARGET
//  Part 1 is O(n). Part 2 returns nil rather than guessing when the halves
//  disagree. Never index out of bounds on odd-length or empty input.
//
//  Reference: ../05_FunWithDoubles.swift
//

import Foundation

enum VP3FunWithDoublesExercise {

    static func doubleAndConcatenate(_ array: [Int]) -> [Int] {
        // TODO: O(n).
        fatalError("Implement, then compare with ../05_FunWithDoubles.swift")
    }

    static func inverse(_ output: [Int]) -> [Int]? {
        // TODO: length must be even; second half must equal 2 * first half.
        fatalError("Not implemented")
    }

    /// Explain why an input has no inverse. This is the part the interviewer
    /// is actually grading — narrate the mismatch.
    static func diagnose(_ output: [Int]) -> String {
        fatalError("Not implemented")
    }
}
