//
//  01_KSortedListsExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  Given M sorted lists with N integers each, return the K smallest integers.
//
//      [[2, 4, 4, 7],
//       [1, 3, 4, 7],
//       [0, 2, 3, 4]]
//      K = 4  ->  [0, 1, 2, 2]
//
//  Constraint given in the interview: the matrix is too large to fit in memory.
//  You may not flatten it, and you may not scan all M*N values.
//
//  TARGET
//  O(K log M) time, O(M) extra memory. Handle empty lists, duplicates, and
//  K larger than the total input.
//
//  Reference: ../01_KSortedLists.swift
//

import Foundation

enum VP3KSortedListsExercise {

    static func kSmallest(_ lists: [[Int]], k: Int) -> [Int] {
        // TODO: one cursor per list. Do not flatten. Do not sort the whole input.
        fatalError("Implement, then compare with ../01_KSortedLists.swift")
    }

    /// Follow-up: only the k-th smallest value, not all k values.
    /// Target: O(M log N log(range)) time, O(1) extra memory.
    static func kthSmallestValue(_ lists: [[Int]], k: Int) -> Int? {
        // TODO: binary search over the value range.
        fatalError("Not implemented")
    }
}
