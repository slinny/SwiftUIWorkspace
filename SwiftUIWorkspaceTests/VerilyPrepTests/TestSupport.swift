//
//  TestSupport.swift
//  SwiftUIWorkspaceTests
//
//  Shared fakes for the VerilyPrep3 tests. Nothing here touches the network,
//  the clock, or a real sensor.
//

import Foundation
import XCTest
@testable import SwiftUIWorkspace

/// Polls a main-actor condition until it holds or the timeout elapses.
/// Used instead of arbitrary sleeps so the tests stay fast and deterministic.
@MainActor
func vpWaitUntil(
    timeout: TimeInterval = 2,
    file: StaticString = #filePath,
    line: UInt = #line,
    _ condition: @MainActor () -> Bool
) async {
    let deadline = Date().addingTimeInterval(timeout)
    while Date() < deadline {
        if condition() { return }
        try? await Task.sleep(for: .milliseconds(10))
    }
    XCTFail("Condition not satisfied within \(timeout)s", file: file, line: line)
}

/// Thread-safe call counter for asserting "exactly one request".
actor VP3Counter {
    private(set) var value = 0

    func increment() {
        value += 1
    }
}

/// A heart-rate source whose emissions the test controls.
final class VP3ControllableHeartRateStreamer: HeartRateStreaming, @unchecked Sendable {
    private let stream: AsyncStream<HeartRateReading>
    private let continuation: AsyncStream<HeartRateReading>.Continuation

    init() {
        var captured: AsyncStream<HeartRateReading>.Continuation!
        stream = AsyncStream<HeartRateReading> { captured = $0 }
        continuation = captured
    }

    func readings() -> AsyncStream<HeartRateReading> {
        stream
    }

    func emit(bpm: Int) {
        continuation.yield(HeartRateReading(bpm: bpm))
    }

    func finish() {
        continuation.finish()
    }
}

/// Records the cursors it was asked for and returns canned pages.
actor VP3PageLoaderSpy {
    private(set) var requestedCursors: [String?] = []

    private var pages: [String: LabResultPage]
    private var fallback: LabResultPage
    private var error: Error?
    private var delay: Duration = .zero

    init(
        pages: [String: LabResultPage] = [:],
        fallback: LabResultPage = LabResultPage(results: [], nextCursor: nil)
    ) {
        self.pages = pages
        self.fallback = fallback
    }

    func setError(_ error: Error?) {
        self.error = error
    }

    func setDelay(_ delay: Duration) {
        self.delay = delay
    }

    func callCount() -> Int {
        requestedCursors.count
    }

    func load(_ cursor: String?) async throws -> LabResultPage {
        requestedCursors.append(cursor)

        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        if let error {
            throw error
        }
        if let cursor, let page = pages[cursor] {
            return page
        }
        return fallback
    }
}

/// A glucose store with a controllable cache, network result, and latency.
actor VP3GlucoseStoreSpy: GlucoseStore {
    private let cached: GlucoseSnapshot?
    private let latest: GlucoseSnapshot
    private var shouldFail: Bool
    private var delay: Duration = .zero
    private(set) var fetchCount = 0

    init(
        cached: GlucoseSnapshot?,
        latest: GlucoseSnapshot,
        shouldFail: Bool = false
    ) {
        self.cached = cached
        self.latest = latest
        self.shouldFail = shouldFail
    }

    func setDelay(_ delay: Duration) {
        self.delay = delay
    }

    func setShouldFail(_ shouldFail: Bool) {
        self.shouldFail = shouldFail
    }

    func cachedSnapshot() async -> GlucoseSnapshot? {
        cached
    }

    func fetchLatestSnapshot() async throws -> GlucoseSnapshot {
        fetchCount += 1

        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        if shouldFail {
            throw URLError(.notConnectedToInternet)
        }
        return latest
    }
}

/// Records enrollment submissions so a double tap can be proven harmless.
actor VP3SubmitSpy {
    private(set) var drafts: [TrialEnrollmentDraft] = []
    private var error: Error?
    private var delay: Duration = .zero

    func setError(_ error: Error?) {
        self.error = error
    }

    func setDelay(_ delay: Duration) {
        self.delay = delay
    }

    func submit(_ draft: TrialEnrollmentDraft) async throws {
        drafts.append(draft)

        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        if let error {
            throw error
        }
    }
}
