//
//  DeviceSyncViewModelTests.swift
//  SwiftUIWorkspaceTests
//
//  Covers the stale-while-revalidate drill in
//  VerilyPrep2/DeviceSyncPractice.swift.
//

import XCTest
@testable import SwiftUIWorkspace

@MainActor
final class VP3DeviceSyncViewModelTests: XCTestCase {

    private func reading(_ id: String, minutesAgo: Int, from now: Date) -> GlucoseReading {
        GlucoseReading(
            id: id,
            value: 100,
            recordedAt: now.addingTimeInterval(-Double(minutesAgo) * 60)
        )
    }

    private func makeFixtures(now: Date) -> (cached: GlucoseSnapshot, latest: GlucoseSnapshot) {
        let cached = GlucoseSnapshot(
            readings: [
                reading("cached-1", minutesAgo: 60, from: now),
                reading("cached-2", minutesAgo: 120, from: now)
            ],
            syncedAt: now.addingTimeInterval(-2 * 60 * 60)
        )
        let latest = GlucoseSnapshot(
            readings: [
                reading("fresh-1", minutesAgo: 5, from: now),
                reading("fresh-2", minutesAgo: 30, from: now),
                reading("fresh-3", minutesAgo: 90, from: now)
            ],
            syncedAt: now
        )
        return (cached, latest)
    }

    func testCachedRowsAppearBeforeTheRefreshFinishes() async {
        let now = Date()
        let fixtures = makeFixtures(now: now)
        let spy = VP3GlucoseStoreSpy(cached: fixtures.cached, latest: fixtures.latest)
        await spy.setDelay(.milliseconds(200))

        let viewModel = DeviceSyncViewModel(store: spy, now: { now })
        let task = Task { await viewModel.load() }

        await vpWaitUntil { !viewModel.readings.isEmpty }

        XCTAssertEqual(viewModel.readings.first?.id, "cached-1")
        XCTAssertTrue(viewModel.isShowingCachedData)

        await task.value

        XCTAssertEqual(viewModel.readings.first?.id, "fresh-1")
        XCTAssertFalse(viewModel.isShowingCachedData)
    }

    func testSuccessfulRefreshReplacesRowsAndSortsNewestFirst() async {
        let now = Date()
        let fixtures = makeFixtures(now: now)
        let spy = VP3GlucoseStoreSpy(cached: nil, latest: fixtures.latest)

        let viewModel = DeviceSyncViewModel(store: spy, now: { now })
        await viewModel.load()

        XCTAssertEqual(viewModel.readings.map(\.id), ["fresh-1", "fresh-2", "fresh-3"])
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.lastSyncedAt, now)
    }

    func testFailedRefreshKeepsCachedRowsAndExplains() async {
        let now = Date()
        let fixtures = makeFixtures(now: now)
        let spy = VP3GlucoseStoreSpy(
            cached: fixtures.cached,
            latest: fixtures.latest,
            shouldFail: true
        )

        let viewModel = DeviceSyncViewModel(store: spy, now: { now })
        await viewModel.load()

        XCTAssertEqual(viewModel.readings.map(\.id), ["cached-1", "cached-2"])
        XCTAssertNotNil(viewModel.errorMessage)
    }

    func testConcurrentRefreshesIssueOneRequest() async {
        let now = Date()
        let fixtures = makeFixtures(now: now)
        let spy = VP3GlucoseStoreSpy(cached: nil, latest: fixtures.latest)
        await spy.setDelay(.milliseconds(100))

        let viewModel = DeviceSyncViewModel(store: spy, now: { now })

        async let first: Void = viewModel.refresh()
        async let second: Void = viewModel.refresh()
        _ = await (first, second)

        let fetches = await spy.fetchCount
        XCTAssertEqual(fetches, 1)
    }

    func testIsStaleAfterFifteenMinutes() async {
        let now = Date()
        let fixtures = makeFixtures(now: now)
        let stale = GlucoseSnapshot(
            readings: fixtures.latest.readings,
            syncedAt: now.addingTimeInterval(-20 * 60)
        )
        let spy = VP3GlucoseStoreSpy(cached: nil, latest: stale)

        let viewModel = DeviceSyncViewModel(store: spy, now: { now })
        await viewModel.load()

        XCTAssertTrue(viewModel.isStale)
    }

    func testIsNotStaleWithinFifteenMinutes() async {
        let now = Date()
        let fixtures = makeFixtures(now: now)
        let fresh = GlucoseSnapshot(
            readings: fixtures.latest.readings,
            syncedAt: now.addingTimeInterval(-5 * 60)
        )
        let spy = VP3GlucoseStoreSpy(cached: nil, latest: fresh)

        let viewModel = DeviceSyncViewModel(store: spy, now: { now })
        await viewModel.load()

        XCTAssertFalse(viewModel.isStale)
    }
}
