//
//  APArchitectureTests.swift
//  SwiftUIWorkspaceTests / ApplePrepTests
//
//  Covers 05-Architecture, 06-Testing, 07-DebuggingPerf, and 08-PracticalRounds.
//

import XCTest
@testable import SwiftUIWorkspace

final class APArchitectureTests: XCTestCase {

    private struct MockLoader: AP15FeedLoading {
        let result: Result<[String], Error>

        func load() async throws -> [String] {
            try result.get()
        }
    }

    private struct StubError: Error {}

    @MainActor
    func testInjectedLoaderFeedsTheViewModel() async {
        let viewModel = AP15FeedViewModel(
            loader: MockLoader(result: .success(["Wallet", "Health"]))
        )

        await viewModel.load()

        XCTAssertEqual(viewModel.items, ["Wallet", "Health"])
        XCTAssertNil(viewModel.errorText)
    }

    @MainActor
    func testLoadFailureSurfacesAnErrorAndKeepsOldItems() async {
        let viewModel = AP15FeedViewModel(loader: MockLoader(result: .success(["Kept"])))
        await viewModel.load()

        let failing = AP15FeedViewModel(loader: MockLoader(result: .failure(StubError())))
        await failing.load()

        XCTAssertTrue(failing.items.isEmpty)
        XCTAssertNotNil(failing.errorText)
        XCTAssertEqual(viewModel.items, ["Kept"])
    }

    func testReplayIsIdempotent() {
        let queued = [
            AP16Mutation(id: "wallet", value: 10),
            AP16Mutation(id: "wallet", value: 10)
        ]

        let once = AP16OfflineSyncSolution.apply(queued, to: [:])
        let twice = AP16OfflineSyncSolution.apply(queued, to: once)

        XCTAssertEqual(once["wallet"], 10, "A replay must not add a second time.")
        XCTAssertEqual(once, twice)
    }

    func testDedupeKeepsTheNewestValuePerID() {
        let queued = [
            AP16Mutation(id: "a", value: 1),
            AP16Mutation(id: "b", value: 2),
            AP16Mutation(id: "a", value: 3)
        ]

        let deduped = AP16OfflineSyncSolution.dedupe(queued)

        XCTAssertEqual(deduped, [
            AP16Mutation(id: "a", value: 3),
            AP16Mutation(id: "b", value: 2)
        ])
    }

    func testAsyncObservationWaitsForTheWork() async {
        let value = await AP17AsyncTestSolution.observedValue()
        XCTAssertEqual(value, 1)

        let combined = await AP17AsyncTestSolution.combinedValue()
        XCTAssertEqual(combined, 3)
    }

    func testCountersAreIndependent() {
        let first = AP18Counter()
        let second = AP18Counter()

        XCTAssertEqual(first.increment(), 1)
        XCTAssertEqual(second.increment(), 1)
        XCTAssertEqual(first.increment(), 2)
        XCTAssertEqual(second.count, 1)
    }

    func testLaunchCostsTheSlowestCallNotTheSum() {
        let latencies: [Double] = [1.2, 0.8, 0.4]
        XCTAssertEqual(AP19LaunchSolution.totalLatency(latencies), 1.2, accuracy: 0.0001)
    }

    func testBatchesRespectTheLimit() {
        XCTAssertEqual(
            AP19LaunchSolution.batches([1, 2, 3, 4, 5], limit: 2),
            [[1, 2], [3, 4], [5]]
        )
        XCTAssertTrue(AP19LaunchSolution.batches([1], limit: 0).isEmpty)
    }

    func testSearchMatchesAnywhereAndIgnoresCase() {
        let names = ["Apple", "GRAPE", "Wallet"]

        XCTAssertEqual(
            AP21SearchSolution.filter(names, query: "ap"),
            ["Apple", "GRAPE"]
        )
        XCTAssertEqual(AP21SearchSolution.filter(names, query: "  "), names)
        XCTAssertEqual(AP21SearchSolution.filter(names, query: "zzz"), [])
    }
}
