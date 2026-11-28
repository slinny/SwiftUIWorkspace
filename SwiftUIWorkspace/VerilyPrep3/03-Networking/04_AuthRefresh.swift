//
//  04_AuthRefresh.swift
//  VerilyPrep3
//
//  The classic senior follow-up: "the access token expires mid-session. Ten
//  requests are in flight. What happens?"
//
//  Wrong answer: each request refreshes independently. You get ten refresh
//  calls, nine of them invalidate the other eight, and the user is logged out.
//
//  Right answer: single-flight refresh. The first caller starts the refresh;
//  every other caller awaits the same `Task`. After it completes, all of them
//  retry once with the new token.
//

import Foundation

enum VP3AuthError: Error, Equatable {
    case missingRefreshToken
    case refreshFailed
    case stillUnauthorized
}

actor VP3TokenStore {
    struct Tokens: Equatable, Sendable {
        var access: String
        var refresh: String
    }

    private var tokens: Tokens?
    private var inFlightRefresh: Task<Tokens, Error>?

    init(tokens: Tokens? = nil) {
        self.tokens = tokens
    }

    func current() -> Tokens? {
        tokens
    }

    func update(_ tokens: Tokens) {
        self.tokens = tokens
    }

    func clear() {
        tokens = nil
        inFlightRefresh?.cancel()
        inFlightRefresh = nil
    }

    /// Returns a usable token, refreshing at most once across all concurrent
    /// callers.
    ///
    /// `force` is set by the 401 path: the token looked valid locally but the
    /// server rejected it, so we must refresh even though we have one.
    func validTokens(
        force: Bool,
        performRefresh: @escaping @Sendable (String) async throws -> Tokens
    ) async throws -> Tokens {
        if !force, let tokens {
            return tokens
        }

        // Single flight: everyone joins the existing refresh.
        if let inFlightRefresh {
            return try await inFlightRefresh.value
        }

        guard let refreshToken = tokens?.refresh, !refreshToken.isEmpty else {
            throw VP3AuthError.missingRefreshToken
        }

        let task = Task { try await performRefresh(refreshToken) }
        inFlightRefresh = task

        defer { inFlightRefresh = nil }

        do {
            let refreshed = try await task.value
            tokens = refreshed
            return refreshed
        } catch {
            // A failed refresh means the session is over. Clear so the next
            // call fails fast instead of retrying a dead token.
            tokens = nil
            throw VP3AuthError.refreshFailed
        }
    }
}

struct VP3AuthenticatedClient {
    let transport: VP3HTTPTransport
    let tokenStore: VP3TokenStore
    let performRefresh: @Sendable (String) async throws -> VP3TokenStore.Tokens

    /// GET with one transparent 401 retry.
    func get(_ url: URL) async throws -> Data {
        var tokens = try await tokenStore.validTokens(
            force: false,
            performRefresh: performRefresh
        )

        var result = try await send(url, accessToken: tokens.access)

        if result.statusCode == 401 {
            tokens = try await tokenStore.validTokens(
                force: true,
                performRefresh: performRefresh
            )
            result = try await send(url, accessToken: tokens.access)

            if result.statusCode == 401 {
                throw VP3AuthError.stillUnauthorized
            }
        }

        try VP3APIError.validate(result.response)
        return result.data
    }

    private func send(_ url: URL, accessToken: String) async throws -> (
        data: Data,
        statusCode: Int,
        response: HTTPURLResponse
    ) {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await transport.send(request)
        return (data, response.statusCode, response)
    }
}

// MARK: - Talking points

enum VP3AuthTalkingPoints {
    static let points: [String] = [
        "Store refresh tokens in the Keychain with kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly. Never in UserDefaults.",
        "Access tokens are short-lived and can live in memory.",
        "Single-flight the refresh: an actor holding an in-flight Task is the smallest correct implementation.",
        "Refresh proactively at ~80% of the token lifetime so the user never sees the 401 path.",
        "On refresh failure, clear tokens, cancel in-flight work, and route to sign-in once — not once per request.",
        "Never log tokens. Redact the Authorization header in any network logger.",
        "If the app is backgrounded, do not start a refresh; wait until it returns to the foreground."
    ]
}
