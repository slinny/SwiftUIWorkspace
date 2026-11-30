//
//  12_TypedErrorsSolution.swift
//  ApplePrep / 04-Networking / Solutions
//
//  A small enum beats a big one. The cases exist because the *caller* behaves
//  differently for each:
//  • unauthorized -> re-authenticate, then retry once.
//  • client       -> do not retry; the request is wrong.
//  • server       -> retry with backoff.
//  • decoding     -> do not retry; the contract changed. Log and fail.
//  • transport    -> retry if the connection is worth retrying.
//
//  Conform to Equatable so tests read as `XCTAssertEqual(error, .unauthorized)`.
//

import Foundation

enum AP12APIError: Error, Equatable {
    case unauthorized
    case client(Int)
    case server(Int)
    case decoding
    case transport
}

enum AP12TypedErrorsSolution {
    static func error(for status: Int) -> AP12APIError {
        switch status {
        case 401, 403:
            return .unauthorized
        case 400..<500:
            return .client(status)
        case 500...599:
            return .server(status)
        default:
            return .transport
        }
    }

    static func isRetryable(_ error: AP12APIError) -> Bool {
        switch error {
        case .unauthorized, .server, .transport:
            return true
        case .client, .decoding:
            return false
        }
    }
}
