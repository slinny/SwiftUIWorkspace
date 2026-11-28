//
//  03_RetryAndBackoff.swift
//  VerilyPrep3
//
//  Follow-up to every networking answer: "the request failed — what now?"
//
//  A correct answer distinguishes:
//   - transient (offline, timeout, 5xx, 429): retry with exponential backoff
//   - permanent (400, 401, 403, 404, decode failure): do not retry blindly
//   - cancelled: stop, do not show an error
//
//  And it adds jitter. Without jitter, every client retries at the same instant
//  and the backend sees a thundering herd.
//

import Foundation

struct VP3RetryPolicy: Sendable {
    var maxAttempts: Int = 3
    var baseDelayMilliseconds: Double = 400
    var multiplier: Double = 2
    /// ±20% by default. Spreads retries across clients.
    var jitterFraction: Double = 0.2
    /// Honour a `Retry-After` header when the server sends one.
    var respectsRetryAfter: Bool = true

    static let `default` = VP3RetryPolicy()

    func delay(forAttempt attempt: Int) -> Duration {
        let exponent = Double(max(0, attempt - 1))
        let raw = baseDelayMilliseconds * pow(multiplier, exponent)
        let jitter = raw * jitterFraction * Double.random(in: -1...1)
        let clamped = max(0, raw + jitter)
        return .milliseconds(Int(clamped))
    }

    func delay(forAttempt attempt: Int, error: VP3APIError) -> Duration {
        if respectsRetryAfter,
           case .rateLimited(let retryAfter?) = error,
           retryAfter > 0 {
            return .milliseconds(Int(retryAfter * 1000))
        }
        return delay(forAttempt: attempt)
    }
}

enum VP3Retry {

    /// Runs `operation`, retrying only errors the policy says are retryable.
    /// The original error is rethrown after the final attempt, so the caller
    /// still gets the real cause.
    static func run<T>(
        policy: VP3RetryPolicy = .default,
        operation: () async throws -> T
    ) async throws -> T {
        var attempt = 1

        while true {
            do {
                return try await operation()
            } catch {
                let apiError = VP3APIError.wrap(error)

                guard attempt < policy.maxAttempts,
                      apiError.isRetryable,
                      !Task.isCancelled
                else {
                    throw error
                }

                try await Task.sleep(for: policy.delay(forAttempt: attempt, error: apiError))
                try Task.checkCancellation()
                attempt += 1
            }
        }
    }
}

// MARK: - Retry inside the client

extension VP3APIClient {
    /// Wraps the plain client with retry. Kept as a separate method so the
    /// caller decides whether a particular screen tolerates the latency.
    func labResultsWithRetry(
        cursor: String?,
        policy: VP3RetryPolicy = .default
    ) async throws -> VP3LabResultPageDTO {
        try await VP3Retry.run(policy: policy) {
            try await labResults(cursor: cursor)
        }
    }
}

// MARK: - What to say out loud

enum VP3RetryTalkingPoints {
    static let points: [String] = [
        "Retry only idempotent requests automatically. A POST needs an idempotency key first.",
        "Exponential backoff without jitter synchronises every client — always add jitter.",
        "Cap total attempts and total elapsed time; a user should not wait 60 seconds for a spinner.",
        "Honour Retry-After on 429 instead of guessing.",
        "Cancellation is not retryable. Check Task.isCancelled before sleeping.",
        "If the user is offline, fail fast and offer a manual retry rather than burning the battery."
    ]
}
