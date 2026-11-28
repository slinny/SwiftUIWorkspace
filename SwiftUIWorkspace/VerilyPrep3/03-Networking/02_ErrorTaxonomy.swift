//
//  02_ErrorTaxonomy.swift
//  VerilyPrep3
//
//  The single highest-signal part of the networking answer. Candidates who
//  throw raw `URLError`s to the view are immediately marked down.
//
//  Rules:
//  1. One domain error type crosses the client boundary.
//  2. The view never switches on `URLError.Code`.
//  3. Retryability is a property of the error, not a decision made in the view.
//  4. Every case has a user-facing message, and none of them leak internals.
//

import Foundation

enum VP3APIError: Error, Equatable {
    case invalidURL
    case offline
    case timedOut
    case unauthorized
    case forbidden
    case notFound
    case rateLimited(retryAfter: TimeInterval?)
    case server(status: Int)
    case unexpectedStatus(Int)
    case decoding(String)
    case transport(code: Int)

    /// Only these are worth retrying automatically. Retrying a 401 or a 404
    /// wastes the user's time and can trip rate limits.
    var isRetryable: Bool {
        switch self {
        case .offline, .timedOut, .rateLimited, .server:
            return true
        case .invalidURL, .unauthorized, .forbidden, .notFound,
             .unexpectedStatus, .decoding, .transport:
            return false
        }
    }

    /// What the UI shows. No status codes, no stack traces, no PII.
    var userMessage: String {
        switch self {
        case .offline:
            return "You appear to be offline. Check your connection and try again."
        case .timedOut:
            return "The request took too long. Please try again."
        case .unauthorized:
            return "Your session has expired. Please sign in again."
        case .forbidden:
            return "You don't have access to this information."
        case .notFound:
            return "We couldn't find that record."
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again."
        case .server:
            return "The service is temporarily unavailable. Please try again."
        case .invalidURL, .unexpectedStatus, .decoding, .transport:
            return "Something went wrong. Please try again."
        }
    }

    /// Maps anything thrown by `URLSession`, `JSONDecoder`, or the transport
    /// into the domain type. Call this once, at the client boundary.
    static func wrap(_ error: Error) -> VP3APIError {
        if let apiError = error as? VP3APIError {
            return apiError
        }

        if error is CancellationError {
            return .transport(code: NSURLErrorCancelled)
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
                 .internationalRoamingOff, .callIsActive:
                return .offline
            case .timedOut:
                return .timedOut
            case .cancelled:
                return .transport(code: NSURLErrorCancelled)
            case .userAuthenticationRequired:
                return .unauthorized
            default:
                return .transport(code: urlError.code.rawValue)
            }
        }

        if error is DecodingError {
            return .decoding(String(describing: error))
        }

        return .transport(code: -1)
    }

    /// Turns an HTTP status into a domain error. 2xx returns normally.
    static func validate(_ response: HTTPURLResponse) throws {
        switch response.statusCode {
        case 200..<300:
            return
        case 401:
            throw VP3APIError.unauthorized
        case 403:
            throw VP3APIError.forbidden
        case 404:
            throw VP3APIError.notFound
        case 429:
            let retryAfter = response
                .value(forHTTPHeaderField: "Retry-After")
                .flatMap(TimeInterval.init)
            throw VP3APIError.rateLimited(retryAfter: retryAfter)
        case 500..<600:
            throw VP3APIError.server(status: response.statusCode)
        default:
            throw VP3APIError.unexpectedStatus(response.statusCode)
        }
    }
}

// MARK: - Why this shape

enum VP3ErrorDesignNotes {
    static let notes: [String] = [
        "Equatable so tests can assert on the exact case, including the status code.",
        "isRetryable lives on the error so retry policy and error mapping cannot drift apart.",
        "decoding carries a description for logs, never for the UI.",
        "`transport(code:)` keeps unknown URLError codes visible without exposing them to the view.",
        "Cancellation is not a user-facing failure. The view model checks Task.isCancelled before rendering an error."
    ]
}
