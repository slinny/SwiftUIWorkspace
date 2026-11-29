//
//  02_GrepWithContextExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  Implement `grep` with context as an online algorithm.
//
//  Lines arrive one at a time from a stream you cannot rewind. For every line
//  that matches, emit the N lines before it and the N lines after it, in input
//  order, without emitting a line twice.
//
//  TARGET
//  `feed(_:)` is called once per line and returns only the lines to print now.
//  Buffer at most N lines for before-context. Overlapping match windows must
//  not duplicate output.
//
//  Reference: ../02_GrepWithContext.swift
//

import Foundation

struct VP3StreamingGrepExercise {
    let pattern: String
    let before: Int
    let after: Int

    init(pattern: String, before: Int = 2, after: Int = 2) {
        self.pattern = pattern
        self.before = max(0, before)
        self.after = max(0, after)
    }

    mutating func feed(_ line: String) -> [String] {
        // TODO: before-context buffer + after-context counter.
        fatalError("Implement, then compare with ../02_GrepWithContext.swift")
    }

    /// Called once at end of stream. Anything still buffered as before-context
    /// was never followed by a match, so it must not be emitted.
    mutating func finish() -> [String] {
        fatalError("Not implemented")
    }

    /// Convenience over a materialised array, for comparison in a playground.
    static func grep(
        _ lines: [String],
        pattern: String,
        before: Int,
        after: Int
    ) -> [String] {
        fatalError("Not implemented")
    }
}
