//
//  05_FakeURLProtocol.swift
//  VerilyPrep3
//
//  How to test the client without a network. This is the pattern an interviewer
//  means by "how would you test your networking layer?"
//
//  Two seams, pick one:
//   1. `VP3HTTPTransport` stub — fastest, no URLSession involved.
//   2. `URLProtocol` subclass — exercises the real URLSession stack, including
//      status codes, headers, and cancellation.
//
//  This file implements (2). The transport stub is trivial enough to write in
//  the test itself, but both are shown so the trade-off is explicit.
//

import Foundation

final class VP3URLProtocolStub: URLProtocol {
    struct Stub {
        var statusCode: Int = 200
        var headers: [String: String] = ["Content-Type": "application/json"]
        var body: Data = Data()
        var error: Error?
        /// Delay before delivering, so cancellation can be tested.
        var delay: TimeInterval = 0
    }

    private static let lock = NSLock()
    private static var stubHandler: ((URLRequest) -> Stub)?

    /// Call in `setUp`, and reset in `tearDown`.
    static func setHandler(_ handler: ((URLRequest) -> Stub)?) {
        lock.lock()
        stubHandler = handler
        lock.unlock()
    }

    static func reset() {
        setHandler(nil)
    }

    private static func currentHandler() -> ((URLRequest) -> Stub)? {
        lock.lock()
        defer { lock.unlock() }
        return stubHandler
    }

    /// A session wired to this stub.
    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [VP3URLProtocolStub.self]
        return URLSession(configuration: configuration)
    }

    // MARK: URLProtocol

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.currentHandler() else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        let stub = handler(request)

        if let error = stub.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        let deliver = { [weak self] in
            guard let self else { return }
            guard let url = self.request.url,
                  let response = HTTPURLResponse(
                    url: url,
                    statusCode: stub.statusCode,
                    httpVersion: "HTTP/1.1",
                    headerFields: stub.headers
                  )
            else {
                self.client?.urlProtocol(self, didFailWithError: URLError(.badURL))
                return
            }

            self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            if !stub.body.isEmpty {
                self.client?.urlProtocol(self, didLoad: stub.body)
            }
            self.client?.urlProtocolDidFinishLoading(self)
        }

        if stub.delay > 0 {
            DispatchQueue.global().asyncAfter(deadline: .now() + stub.delay, execute: deliver)
        } else {
            deliver()
        }
    }

    override func stopLoading() {
        // Nothing to clean up: the delayed delivery checks `client` implicitly
        // and URLSession ignores callbacks after cancellation.
    }
}

// MARK: - Transport stub (the other seam)

/// Records requests and returns canned responses. No URLSession, no threads.
final class VP3StubTransport: VP3HTTPTransport, @unchecked Sendable {
    private let lock = NSLock()
    private var responses: [(Data, HTTPURLResponse)]
    private var errors: [Error]
    private(set) var requests: [URLRequest] = []

    init() {
        responses = []
        errors = []
    }

    func enqueue(json: String, statusCode: Int = 200, url: URL = URL(string: "https://example.test")!) {
        let response = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        lock.lock()
        responses.append((Data(json.utf8), response))
        lock.unlock()
    }

    func enqueue(error: Error) {
        lock.lock()
        errors.append(error)
        lock.unlock()
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        lock.lock()
        requests.append(request)
        let error = errors.isEmpty ? nil : errors.removeFirst()
        let response = responses.isEmpty ? nil : responses.removeFirst()
        lock.unlock()

        if let error {
            throw error
        }
        guard let response else {
            throw URLError(.badServerResponse)
        }
        return response
    }
}

// MARK: - Test recipe

enum VP3NetworkingTestRecipe {
    static let steps: [String] = [
        "Build the client with a stub transport, not URLSession.shared.",
        "Assert the request: method, path, query items, headers, body.",
        "Return a fixture JSON string and assert the decoded model.",
        "Return 401 and assert the token refresh runs exactly once.",
        "Return 500 three times and assert retry count and total delay.",
        "Return invalid JSON and assert `.decoding`, not a crash.",
        "Cancel the task mid-flight and assert no error is surfaced to the UI."
    ]
}
