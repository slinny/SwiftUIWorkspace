//
//  08_WarmupsExercise.swift
//  VerilyPrep3
//
//  The short-form bank. Do these at 10 minutes each. The point is speed and
//  clean edge cases, not cleverness.
//
//  1. Flatten an N-dimensional array.
//  2. First non-repeating character.
//  3. Merge intervals.
//  4. Container with most water.
//  5. Happy number.
//  6. Jump game.
//  7. Weighted random key (inject the generator so it is testable).
//  8. Recover the original array from a doubled array.
//
//  Reference: ../08_Warmups.swift
//

import Foundation

enum VP3WarmupsExercise {

    // MARK: - 1. Flatten

    static func flatten(_ input: [Any]) -> [Int] {
        fatalError("Implement, then compare with ../08_Warmups.swift")
    }

    // MARK: - 2. First non-repeating character

    static func firstUniqueCharacter(in text: String) -> Character? {
        fatalError("Not implemented")
    }

    // MARK: - 3. Merge intervals

    struct Interval: Equatable, Sendable {
        var start: Int
        var end: Int

        init(_ start: Int, _ end: Int) {
            self.start = start
            self.end = end
        }
    }

    static func mergeIntervals(_ intervals: [Interval]) -> [Interval] {
        fatalError("Not implemented")
    }

    // MARK: - 4. Container with most water

    static func maxWater(_ heights: [Int]) -> Int {
        fatalError("Not implemented")
    }

    // MARK: - 5. Happy number

    static func isHappy(_ number: Int) -> Bool {
        fatalError("Not implemented")
    }

    // MARK: - 6. Jump game

    static func canJump(_ jumps: [Int]) -> Bool {
        fatalError("Not implemented")
    }

    // MARK: - 7. Weighted random key

    static func weightedKey<G: RandomNumberGenerator>(
        _ weights: [String: Double],
        using generator: inout G
    ) -> String? {
        fatalError("Not implemented")
    }

    // MARK: - 8. Find original array from doubled array

    static func findOriginalArray(_ doubled: [Int]) -> [Int]? {
        fatalError("Not implemented")
    }
}
