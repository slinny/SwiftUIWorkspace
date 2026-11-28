//
//  01_APIClient.swift
//  VerilyPrep3
//
//  PROMPT (reported, 2024 iOS screen, verbatim)
//  "How would you handle API calls in an iOS application? What role does the
//   backend play?"
//
//  That is the whole question. The interviewer wants a layered answer:
//  transport, decoding, errors, auth, caching, and testability — not a single
//  `URLSession.shared.dataTask` call.
//
//  This file is the transport + decode layer. Errors live in
//  `02_ErrorTaxonomy.swift`, retry in `03_RetryAndBackoff.swift`, and token
//  refresh in `04_AuthRefresh.swift`.
//

import Foundation

// MARK: - Wire models

struct VP3LabResultDTO: Codable, Equatable, Sendable {
    let id: String
    let name: String
    let value: Double
    let unit: String
    let referenceRange: String
    let isAbnormal: Bool
}

struct VP3LabResultPageDTO: Codable, Equatable, Sendable {
    let results: [VP3LabResultDTO]
    let nextCursor: String?
}

struct VP3EnrollmentRequest: Encodable, Equatable, Sendable {
    let fullName: String
    let email: String
    let age: Int
}

struct VP3EnrollmentResponse: Decodable, Equatable, Sendable {
    let enrollmentID: String
    let status: String
}

// MARK: - Transport abstraction

/// The seam that makes the client testable. In production this is `URLSession`;
/// in tests it is a stub, so no test ever touches the network.
protocol VP3HTTPTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
}

struct VP3URLSessionTransport: VP3HTTPTransport {
    let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw VP3APIError.unexpectedStatus(-1)
        }
        return (data, http)
    }
}

// MARK: - Client

/// A small, explicit API client.
///
/// Things an interviewer listens for:
/// - one place that knows the base URL,
/// - one place that decodes,
/// - errors mapped to a domain type, not leaked `URLError`s,
/// - no `try!` and no force-unwrapped URLs,
/// - a transport seam so the client can be tested without a network.
struct VP3APIClient {
    let baseURL: URL
    let transport: VP3HTTPTransport
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL, transport: VP3HTTPTransport = VP3URLSessionTransport()) {
        self.baseURL = baseURL
        self.transport = transport

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
    }

    // MARK: GET with cursor

    func labResults(cursor: String?) async throws -> VP3LabResultPageDTO {
        guard var components = URLComponents(
            url: baseURL.appending(path: "lab-results"),
            resolvingAgainstBaseURL: false
        ) else {
            throw VP3APIError.invalidURL
        }

        if let cursor, !cursor.isEmpty {
            components.queryItems = [URLQueryItem(name: "cursor", value: cursor)]
        }

        guard let url = components.url else {
            throw VP3APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30

        return try await perform(request, as: VP3LabResultPageDTO.self)
    }

    // MARK: POST with a body

    func submitEnrollment(_ body: VP3EnrollmentRequest) async throws -> VP3EnrollmentResponse {
        var request = URLRequest(url: baseURL.appending(path: "enrollments"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30

        do {
            request.httpBody = try encoder.encode(body)
        } catch {
            throw VP3APIError.decoding(String(describing: error))
        }

        return try await perform(request, as: VP3EnrollmentResponse.self)
    }

    // MARK: Shared path

    private func perform<T: Decodable>(_ request: URLRequest, as type: T.Type) async throws -> T {
        do {
            let (data, response) = try await transport.send(request)
            try VP3APIError.validate(response)
            return try decoder.decode(type, from: data)
        } catch {
            throw VP3APIError.wrap(error)
        }
    }
}

// MARK: - The answer to "what role does the backend play?"

enum VP3BackendResponsibilities {
    static let points: [(String, String)] = [
        (
            "Source of truth",
            "The server owns identity, authorization, and the canonical record. The client caches; it does not decide."
        ),
        (
            "Validation",
            "The client validates for responsiveness. The server validates for correctness and security. Never trust the client."
        ),
        (
            "Pagination and filtering",
            "Cursor pagination belongs on the server. Fetching everything and filtering on device does not scale and leaks data."
        ),
        (
            "Idempotency",
            "Mutations carry an idempotency key so a retried POST does not create two enrollments."
        ),
        (
            "Conflict resolution",
            "The server decides the winner for concurrent writes, or exposes versions/ETags so the client can merge."
        ),
        (
            "Audit trail",
            "Regulated health data needs an append-only record of who changed what and when. That is a server responsibility."
        )
    ]
}
