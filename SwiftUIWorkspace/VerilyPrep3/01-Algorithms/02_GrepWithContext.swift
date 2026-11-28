//
//  02_GrepWithContext.swift
//  VerilyPrep3
//
//  PROMPT (reported, Aug 2024 tech screen — candidate received an offer)
//  Implement `grep` with context as an online algorithm.
//
//  You receive lines one at a time from a stream you cannot rewind. For every
//  line that matches, emit the N lines before it and the N lines after it, in
//  input order, without emitting a line twice.
//
//  REQUIREMENTS
//  1. `feed(_:)` is called once per line and returns the lines to print now.
//  2. Before-context requires buffering at most N lines.
//  3. After-context requires remembering that you are inside a match window.
//  4. Overlapping match windows must not duplicate output.
//
//  FOLLOW-UPS
//  • Why can't you answer this by scanning an array twice?
//  • What changes if the pattern is a regex and may span lines?
//  • How would you bound memory if N were user-supplied and huge?
//

import Foundation

/// A stateful streaming matcher. Feed it lines; it returns the lines to emit.
struct VP3StreamingGrep {
    private let pattern: String
    private let before: Int
    private let after: Int

    /// Lines seen recently that were neither matched nor emitted as after-context.
    private var pending: [String] = []
    /// How many more non-matching lines are still part of the current match window.
    private var remainingAfter = 0

    init(pattern: String, before: Int = 2, after: Int = 2) {
        self.pattern = pattern
        self.before = max(0, before)
        self.after = max(0, after)
    }

    mutating func feed(_ line: String) -> [String] {
        var output: [String] = []
        let isMatch = line.localizedCaseInsensitiveContains(pattern)

        if isMatch {
            // Flush the buffered before-context first, then the match itself.
            output.append(contentsOf: pending)
            pending.removeAll(keepingCapacity: true)
            output.append(line)
            remainingAfter = after
        } else if remainingAfter > 0 {
            // Still inside a match window: emit and do not buffer.
            output.append(line)
            remainingAfter -= 1
        } else {
            // Keep only the last `before` lines. This is the whole memory story.
            pending.append(line)
            if pending.count > before {
                pending.removeFirst(pending.count - before)
            }
        }

        return output
    }

    /// Convenience for a finished stream. Nothing is emitted for trailing
    /// before-context that never matched.
    mutating func finish() -> [String] {
        pending.removeAll()
        remainingAfter = 0
        return []
    }
}

extension VP3StreamingGrep {
    /// Same semantics over a materialised array, for comparison in a playground.
    static func grep(_ lines: [String], pattern: String, before: Int, after: Int) -> [String] {
        var matcher = VP3StreamingGrep(pattern: pattern, before: before, after: after)
        return lines.flatMap { matcher.feed($0) }
    }
}
