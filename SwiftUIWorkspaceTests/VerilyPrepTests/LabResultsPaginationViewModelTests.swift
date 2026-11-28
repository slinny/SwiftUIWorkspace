//
//  LabResultsPaginationViewModelTests.swift
//  SwiftUIWorkspaceTests
//
//  Covers the cursor-pagination drill in
//  VerilyPrep2/LabResultsPaginationPractice.swift.
//

import XCTest
@testable import SwiftUIWorkspace

@MainActor
final class VP3LabResultsPaginationViewModelTests: XCTestCase {

    private func result(_ id: String) -> LabResult {
        LabResult(
            id: id,
            name: id,
            value: 1,
            unit: "mg/dL",
            referenceRange: "0–2",
            isAbnormal: false
        )
    }

    private func makeSpy() -> VP3PageLoaderSpy {
        VP3PageLoaderSpy(
            pages: [
                "1": LabResultPage(
                    results: [result("b"), result("c")],
                    nextCursor: nil
                )
            ],
            fallback: LabResultPage(
                results: [result("a"), result("b")],
                nextCursor: "1"
            )
        )
    }

    func testFirstPageLoadsOnceEvenWhenCalledTwice() async {
        let spy = makeSpy()
        let viewModel = LabResultsPaginationViewModel { cursor in
            try await spy.load(cursor)
        }

        await viewModel.loadInitialIfNeeded()
        await viewModel.loadInitialIfNeeded()

        let calls = await spy.callCount()
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(viewModel.results.map(\.id), ["a", "b"])
        XCTAssertTrue(viewModel.hasMore)
    }

    func testNextPageIsRequestedOnceAndDuplicatesAreFiltered() async {
        let spy = makeSpy()
        let viewModel = LabResultsPaginationViewModel { cursor in
            try await spy.load(cursor)
        }

        await viewModel.loadInitialIfNeeded()
        let last = try? XCTUnwrap(viewModel.results.last)
        await viewModel.loadMoreIfNeeded(current: last!)

        XCTAssertEqual(viewModel.results.map(\.id), ["a", "b", "c"])
        XCTAssertFalse(viewModel.hasMore)

        let cursors = await spy.requestedCursors
        XCTAssertEqual(cursors, [nil, "1"])
    }

    func testLastPageStopsFurtherRequests() async {
        let spy = makeSpy()
        let viewModel = LabResultsPaginationViewModel { cursor in
            try await spy.load(cursor)
        }

        await viewModel.loadInitialIfNeeded()
        let last = viewModel.results.last!
        await viewModel.loadMoreIfNeeded(current: last)

        let afterLastPage = viewModel.results.last!
        await viewModel.loadMoreIfNeeded(current: afterLastPage)

        let calls = await spy.callCount()
        XCTAssertEqual(calls, 2)
    }

    func testFailedNextPageKeepsRowsAndRetryRecovers() async {
        let spy = makeSpy()
        let viewModel = LabResultsPaginationViewModel { cursor in
            try await spy.load(cursor)
        }

        await viewModel.loadInitialIfNeeded()
        await spy.setError(URLError(.timedOut))

        let last = viewModel.results.last!
        await viewModel.loadMoreIfNeeded(current: last)

        XCTAssertEqual(viewModel.results.map(\.id), ["a", "b"])
        XCTAssertNotNil(viewModel.errorMessage)

        await spy.setError(nil)
        await viewModel.retry()

        XCTAssertEqual(viewModel.results.map(\.id), ["a", "b", "c"])
        XCTAssertNil(viewModel.errorMessage)
    }

    func testFailedRefreshKeepsExistingRows() async {
        let spy = makeSpy()
        let viewModel = LabResultsPaginationViewModel { cursor in
            try await spy.load(cursor)
        }

        await viewModel.loadInitialIfNeeded()
        await spy.setError(URLError(.notConnectedToInternet))

        await viewModel.reload()

        XCTAssertEqual(viewModel.results.map(\.id), ["a", "b"])
        XCTAssertNotNil(viewModel.errorMessage)
    }

    func testFailedFirstLoadCanBeRetried() async {
        let spy = makeSpy()
        let viewModel = LabResultsPaginationViewModel { cursor in
            try await spy.load(cursor)
        }

        await spy.setError(URLError(.timedOut))
        await viewModel.loadInitialIfNeeded()
        XCTAssertTrue(viewModel.results.isEmpty)
        XCTAssertNotNil(viewModel.errorMessage)

        await spy.setError(nil)
        await viewModel.retry()

        XCTAssertEqual(viewModel.results.map(\.id), ["a", "b"])
    }
}
