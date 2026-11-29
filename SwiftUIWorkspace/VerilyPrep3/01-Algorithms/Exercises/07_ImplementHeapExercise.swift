//
//  07_ImplementHeapExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  "Describe the heap data structure and implement it." — reported as a
//  20-minute phone screen.
//
//  TARGET
//  push/pop O(log n), peek O(1), build from an array in O(n) (not n pushes).
//  No sorting inside push/pop.
//
//  FOLLOW-UPS
//  What changes for a max-heap? Where would you use a heap instead of sorting?
//  How does Array copy-on-write affect a heap you pass around?
//
//  Reference: ../07_ImplementHeap.swift
//

import Foundation

struct VP3MinHeapExercise<Element: Comparable> {
    private var storage: [Element] = []

    init() {}

    /// O(n) heapify. Doing `push` n times would be O(n log n).
    init<S: Sequence>(_ elements: S) where S.Element == Element {
        fatalError("Not implemented")
    }

    var isEmpty: Bool { storage.isEmpty }
    var count: Int { storage.count }
    var peek: Element? { storage.first }

    mutating func push(_ element: Element) {
        // TODO: append, then sift up.
        fatalError("Implement, then compare with ../07_ImplementHeap.swift")
    }

    mutating func pop() -> Element? {
        // TODO: swap the last element to the root, remove, sift down.
        fatalError("Not implemented")
    }

    /// Pops the minimum and pushes a replacement in one sift-down.
    mutating func replaceTop(with element: Element) -> Element? {
        fatalError("Not implemented")
    }
}

extension VP3MinHeapExercise where Element == Int {
    /// Drill: keep the k largest values seen so far using a min-heap of size k.
    static func topK(_ values: [Int], k: Int) -> [Int] {
        fatalError("Not implemented")
    }
}
