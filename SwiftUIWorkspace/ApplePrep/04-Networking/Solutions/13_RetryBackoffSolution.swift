//
//  13_RetryBackoffSolution.swift
//  ApplePrep / 04-Networking / Solutions
//
//  Exponential backoff with a cap, plus a retryability decision that is not
//  "all errors". Jitter belongs in production; it is left out here so the
//  drill is deterministic and testable.
//
//  Say out loud: only idempotent requests retry by default. A POST that
//  created something needs an idempotency key before you retry it.
//

import Foundation

enum AP13RetrySolution {
    static func delays(
        attempts: Int,
        base: TimeInterval = 1,
        cap: TimeInterval = 30
    ) -> [TimeInterval] {
        (0..<max(0, attempts)).map { index in
            min(cap, base * pow(2, Double(index)))
        }
    }

    static func shouldRetry(status: Int) -> Bool {
        status == 429 || (500...599).contains(status)
    }

    static func shouldRetry(error: AP12APIError) -> Bool {
        AP12TypedErrorsSolution.isRetryable(error)
    }
}
