//
//  07_ImplementHeap.swift
//  VerilyPrep3
//
//  PROMPT
//  "Describe the heap data structure and implement it." — reported as a
//  20-minute Google Life Sciences / Verily phone screen.
//
//  REQUIREMENTS
//  1. push and pop are O(log n); peek is O(1).
//  2. Build a heap from an existing array in O(n), not O(n log n).
//  3. No use of Swift's standard library sorting inside push/pop.
//  4. Be ready to say what changes for a max-heap (one comparison).
//
//  FOLLOW-UPS
//  • Where would you use a heap instead of sorting?
//  • How does `Array`'s copy-on-write behaviour affect a heap you pass around?
//  • Implement `replaceTop` and explain the sift-down bound.
//

import Foundation

/// A binary min-heap backed by a flat array.
///
/// The array layout is the classic implicit tree: index `i` has children at
/// `2i + 1` and `2i + 2`, and parent at `(i - 1) / 2`. No pointers, no nodes.
struct VP3MinHeap<Element: Comparable> {
    private var storage: [Element] = []

    init() {}

    /// O(n) heapify. Doing `push` n times would be O(n log n).
    init<S: Sequence>(_ elements: S) where S.Element == Element {
        storage = Array(elements)
        guard storage.count > 1 else { return }
        for index in stride(from: storage.count / 2 - 1, through: 0, by: -1) {
            siftDown(from: index)
        }
    }

    var isEmpty: Bool { storage.isEmpty }
    var count: Int { storage.count }
    var peek: Element? { storage.first }

    mutating func push(_ element: Element) {
        storage.append(element)
        siftUp(from: storage.count - 1)
    }

    mutating func pop() -> Element? {
        guard !storage.isEmpty else { return nil }
        storage.swapAt(0, storage.count - 1)
        let top = storage.removeLast()
        if !storage.isEmpty {
            siftDown(from: 0)
        }
        return top
    }

    /// Pops the minimum and pushes a replacement in one sift-down.
    mutating func replaceTop(with element: Element) -> Element? {
        guard !storage.isEmpty else { return nil }
        let top = storage[0]
        storage[0] = element
        siftDown(from: 0)
        return top
    }

    private mutating func siftUp(from start: Int) {
        var child = start
        while child > 0 {
            let parent = (child - 1) / 2
            guard storage[child] < storage[parent] else { return }
            storage.swapAt(child, parent)
            child = parent
        }
    }

    private mutating func siftDown(from start: Int) {
        var parent = start
        while true {
            let left = parent * 2 + 1
            let right = left + 1
            var candidate = parent

            if left < storage.count, storage[left] < storage[candidate] {
                candidate = left
            }
            if right < storage.count, storage[right] < storage[candidate] {
                candidate = right
            }
            guard candidate != parent else { return }

            storage.swapAt(parent, candidate)
            parent = candidate
        }
    }
}

extension VP3MinHeap where Element == Int {
    /// Drill: keep the k largest values seen so far using a min-heap of size k.
    static func topK(_ values: [Int], k: Int) -> [Int] {
        guard k > 0 else { return [] }
        var heap = VP3MinHeap<Int>()
        for value in values {
            heap.push(value)
            if heap.count > k {
                _ = heap.pop()
            }
        }
        var result: [Int] = []
        while let value = heap.pop() {
            result.append(value)
        }
        return result.reversed()
    }
}
