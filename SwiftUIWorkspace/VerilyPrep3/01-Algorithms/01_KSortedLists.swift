//
//  01_KSortedLists.swift
//  VerilyPrep3
//
//  PROMPT (reported, May 2023 tech screen)
//  Given M sorted lists with N integers each, find the K smallest integers.
//
//      [[2, 4, 4, 7],
//       [1, 3, 4, 7],
//       [0, 2, 3, 4]]
//      K = 4  ->  [0, 1, 2, 2]
//
//  The twist that was actually asked: "the matrix can be very large and cannot
//  fit in memory." You may not flatten it and you may not scan all M*N values.
//
//  REQUIREMENTS
//  1. O(K log M) time and O(M) extra memory — one cursor per list.
//  2. Never materialise the whole matrix.
//  3. Handle empty lists, duplicate values, and K larger than the input.
//
//  FOLLOW-UPS
//  • What if the lists arrive as streams rather than arrays?
//  • What if you only need the k-th value, not all k values?
//  • What breaks if the lists are sorted descending?
//

import Foundation

enum VP3KSortedLists {

    // MARK: - Reference solution: heap of size M

    /// Keeps one element per list in a min-heap and pops K times.
    ///
    /// Memory is O(M), which is the property the interviewer is probing for.
    /// The naive "flatten then sort" answer is O(M*N) memory and fails the
    /// stated constraint.
    static func kSmallest(_ lists: [[Int]], k: Int) -> [Int] {
        guard k > 0, !lists.isEmpty else { return [] }

        struct Cursor: Comparable {
            let value: Int
            let list: Int
            let index: Int

            static func < (lhs: Cursor, rhs: Cursor) -> Bool {
                if lhs.value != rhs.value { return lhs.value < rhs.value }
                if lhs.list != rhs.list { return lhs.list < rhs.list }
                return lhs.index < rhs.index
            }
        }

        var heap = VP3MinHeap<Cursor>()
        for (listIndex, list) in lists.enumerated() where !list.isEmpty {
            heap.push(Cursor(value: list[0], list: listIndex, index: 0))
        }

        var result: [Int] = []
        result.reserveCapacity(k)

        while result.count < k, let cursor = heap.pop() {
            result.append(cursor.value)

            let next = cursor.index + 1
            if next < lists[cursor.list].count {
                heap.push(
                    Cursor(
                        value: lists[cursor.list][next],
                        list: cursor.list,
                        index: next
                    )
                )
            }
        }

        return result
    }

    // MARK: - Follow-up: value-only binary search

    /// Answers "what is the k-th smallest value" without producing the values,
    /// using binary search over the value range and one binary search per list.
    ///
    /// O(M log N log(range)) time, O(1) extra memory. Worth mentioning as the
    /// follow-up even if you only code the heap version.
    static func kthSmallestValue(_ lists: [[Int]], k: Int) -> Int? {
        guard k > 0, !lists.isEmpty else { return nil }

        var low = lists.compactMap(\.first).min() ?? 0
        var high = lists.compactMap(\.last).max() ?? 0

        while low < high {
            let mid = low + (high - low) / 2
            let atMostMid = lists.reduce(0) { $0 + upperBound($1, mid) }
            if atMostMid >= k {
                high = mid
            } else {
                low = mid + 1
            }
        }
        return low
    }

    /// Number of elements in a sorted array that are `<= value`.
    private static func upperBound(_ list: [Int], _ value: Int) -> Int {
        var low = 0
        var high = list.count
        while low < high {
            let mid = low + (high - low) / 2
            if list[mid] <= value {
                low = mid + 1
            } else {
                high = mid
            }
        }
        return low
    }
}
