//
//  08_Warmups.swift
//  VerilyPrep3
//
//  The short-form bank. These are the problems that show up as a warm-up, as a
//  second question when you finish early, or as the "easy" half of a screen.
//
//  From the Verily question bank across Taro, InterviewQuery and Dataford:
//  flatten N-D array, first non-repeating character, merge intervals, container
//  with most water, happy number, jump game, weighted random key, and
//  find-original-array-from-doubled-array.
//
//  Do these at 10 minutes each. The point is speed and clean edge cases, not
//  cleverness.
//

import Foundation

enum VP3Warmups {

    // MARK: - Flatten an N-dimensional array

    static func flatten(_ input: [Any]) -> [Int] {
        var result: [Int] = []
        func walk(_ value: Any) {
            if let number = value as? Int {
                result.append(number)
            } else if let array = value as? [Any] {
                for element in array { walk(element) }
            }
        }
        for element in input { walk(element) }
        return result
    }

    // MARK: - First non-repeating character

    static func firstUniqueCharacter(in text: String) -> Character? {
        var counts: [Character: Int] = [:]
        for character in text {
            counts[character, default: 0] += 1
        }
        for character in text where counts[character] == 1 {
            return character
        }
        return nil
    }

    // MARK: - Merge intervals

    struct Interval: Equatable, Sendable {
        var start: Int
        var end: Int

        init(_ start: Int, _ end: Int) {
            self.start = start
            self.end = end
        }
    }

    /// Sorting first is the whole trick: O(n log n), O(n) output.
    static func mergeIntervals(_ intervals: [Interval]) -> [Interval] {
        guard !intervals.isEmpty else { return [] }

        let sorted = intervals.sorted {
            $0.start != $1.start ? $0.start < $1.start : $0.end < $1.end
        }

        var merged: [Interval] = [sorted[0]]
        for interval in sorted.dropFirst() {
            if interval.start <= merged[merged.count - 1].end {
                merged[merged.count - 1].end = max(
                    merged[merged.count - 1].end,
                    interval.end
                )
            } else {
                merged.append(interval)
            }
        }
        return merged
    }

    // MARK: - Container with most water

    static func maxWater(_ heights: [Int]) -> Int {
        var left = 0
        var right = heights.count - 1
        var best = 0

        while left < right {
            let width = right - left
            let height = min(heights[left], heights[right])
            best = max(best, width * height)

            if heights[left] < heights[right] {
                left += 1
            } else {
                right -= 1
            }
        }
        return best
    }

    // MARK: - Happy number

    static func isHappy(_ number: Int) -> Bool {
        var seen = Set<Int>()
        var current = number

        while current != 1, !seen.contains(current) {
            seen.insert(current)
            var sum = 0
            var value = current
            while value > 0 {
                let digit = value % 10
                sum += digit * digit
                value /= 10
            }
            current = sum
        }

        return current == 1
    }

    // MARK: - Jump game

    static func canJump(_ jumps: [Int]) -> Bool {
        var reachable = 0
        for index in jumps.indices {
            guard index <= reachable else { return false }
            reachable = max(reachable, index + jumps[index])
        }
        return true
    }

    // MARK: - Weighted random key

    /// Returns a key with probability proportional to its weight.
    /// The generator is injected so the result is testable.
    static func weightedKey<G: RandomNumberGenerator>(
        _ weights: [String: Double],
        using generator: inout G
    ) -> String? {
        let total = weights.values.reduce(0, +)
        guard total > 0 else { return nil }

        let target = Double.random(in: 0..<total, using: &generator)
        var running = 0.0

        // Sorted keys keep the behaviour deterministic for a fixed generator.
        for key in weights.keys.sorted() {
            running += weights[key] ?? 0
            if target < running { return key }
        }

        return weights.keys.sorted().last
    }

    // MARK: - Find original array from doubled array

    /// Given an array that may be `original + 2*original` shuffled, recover the
    /// original. Returns nil if impossible.
    static func findOriginalArray(_ doubled: [Int]) -> [Int]? {
        guard doubled.count.isMultiple(of: 2) else { return nil }

        var counts: [Int: Int] = [:]
        for value in doubled {
            counts[value, default: 0] += 1
        }

        var original: [Int] = []
        for value in doubled.sorted() {
            guard let count = counts[value], count > 0 else { continue }
            guard value != 0 else {
                // Zeros pair with themselves; need an even count.
                if count % 2 != 0 { return nil }
                counts[value] = count - 2
                original.append(0)
                continue
            }
            counts[value] = count - 1
            guard let doubleCount = counts[value * 2], doubleCount > 0 else {
                return nil
            }
            counts[value * 2] = doubleCount - 1
            original.append(value)
        }

        return original.count == doubled.count / 2 ? original : nil
    }
}
