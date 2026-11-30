//
//  APNetworkingTests.swift
//  SwiftUIWorkspaceTests / ApplePrepTests
//
//  Covers 04-Networking.
//

import XCTest
@testable import SwiftUIWorkspace

final class APNetworkingTests: XCTestCase {

    func testStatusMapsToTypedError() {
        XCTAssertEqual(AP12TypedErrorsSolution.error(for: 401), .unauthorized)
        XCTAssertEqual(AP12TypedErrorsSolution.error(for: 403), .unauthorized)
        XCTAssertEqual(AP12TypedErrorsSolution.error(for: 404), .client(404))
        XCTAssertEqual(AP12TypedErrorsSolution.error(for: 503), .server(503))
    }

    func testRetryabilityFollowsTheErrorModel() {
        XCTAssertTrue(AP12TypedErrorsSolution.isRetryable(.unauthorized))
        XCTAssertTrue(AP12TypedErrorsSolution.isRetryable(.server(500)))
        XCTAssertFalse(AP12TypedErrorsSolution.isRetryable(.client(422)))
        XCTAssertFalse(AP12TypedErrorsSolution.isRetryable(.decoding))
    }

    func testBackoffDoubles() {
        XCTAssertEqual(AP13RetrySolution.delays(attempts: 3), [1, 2, 4])
        XCTAssertEqual(AP13RetrySolution.delays(attempts: 4, base: 2), [2, 4, 8, 16])
    }

    func testBackoffIsCapped() {
        let delays = AP13RetrySolution.delays(attempts: 10, base: 1, cap: 8)
        XCTAssertEqual(delays.last, 8)
        XCTAssertTrue(delays.allSatisfy { $0 <= 8 })
    }

    func testRetryPolicyRejectsClientErrors() {
        XCTAssertFalse(AP13RetrySolution.shouldRetry(status: 400))
        XCTAssertTrue(AP13RetrySolution.shouldRetry(status: 429))
        XCTAssertTrue(AP13RetrySolution.shouldRetry(status: 500))
    }

    func testConcurrentCallersShareOneRefresh() async {
        let store = AP14TokenStoreSolution()

        let tokens = await withTaskGroup(of: String.self) { group -> [String] in
            for _ in 0..<5 {
                group.addTask { await store.validToken() }
            }
            var collected: [String] = []
            for await token in group { collected.append(token) }
            return collected
        }

        let refreshes = await store.refreshes
        XCTAssertEqual(refreshes, 1, "Five callers should trigger one refresh.")
        XCTAssertEqual(Set(tokens).count, 1)
    }

    func testRefreshIsReusedAfterCompletion() async {
        let store = AP14TokenStoreSolution()

        let first = await store.validToken()
        let second = await store.validToken()

        XCTAssertEqual(first, second)
        let refreshes = await store.refreshes
        XCTAssertEqual(refreshes, 1)
    }

    func testInvalidationForcesOneMoreRefresh() async {
        let store = AP14TokenStoreSolution()

        _ = await store.validToken()
        await store.invalidate()
        _ = await store.validToken()

        let refreshes = await store.refreshes
        XCTAssertEqual(refreshes, 2)
    }
}
