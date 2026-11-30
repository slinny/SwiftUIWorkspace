//
//  13_RetryBackoffPractice.swift
//  ApplePrep / 04-Networking
//
//  WHY THIS DRILL
//  "Add retry" is one line. "Add retry that does not hammer the server or
//  double-charge a POST" is the interview. The reported slow-launch question
//  (ten API calls, rarely-changing data) is the same family: you need a policy,
//  not a loop.
//
//  PROMPT
//  `delays(attempts:)` currently retries immediately, forever. Add exponential
//  backoff, cap it, and decide which statuses are retryable at all.
//

import Foundation

enum AP13RetryPractice {
    static func delays(attempts: Int, base: TimeInterval = 1) -> [TimeInterval] {
        Array(repeating: base, count: attempts)
    }

    static func shouldRetry(status: Int) -> Bool {
        true
    }
}
