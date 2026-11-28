//
//  HeartRateMonitorViewModelTests.swift
//  SwiftUIWorkspaceTests
//
//  Covers the AsyncStream lifecycle drill in
//  VerilyPrep2/HeartRateMonitorPractice.swift.
//

import XCTest
@testable import SwiftUIWorkspace

@MainActor
final class VP3HeartRateMonitorViewModelTests: XCTestCase {

    func testInitialStateIsIdleAndEmpty() {
        let viewModel = HeartRateMonitorViewModel(
            streamer: VP3ControllableHeartRateStreamer(),
            windowSize: 3
        )

        XCTAssertEqual(viewModel.status, .idle)
        XCTAssertTrue(viewModel.readings.isEmpty)
        XCTAssertNil(viewModel.averageBPM)
        XCTAssertNil(viewModel.latestBPM)
    }

    func testStartMonitoringMovesToMonitoring() {
        let viewModel = HeartRateMonitorViewModel(
            streamer: VP3ControllableHeartRateStreamer(),
            windowSize: 3
        )

        viewModel.startMonitoring()
        XCTAssertEqual(viewModel.status, .monitoring)

        viewModel.stopMonitoring()
    }

    func testReadingsAreCappedAtWindowSize() async {
        let streamer = VP3ControllableHeartRateStreamer()
        let viewModel = HeartRateMonitorViewModel(streamer: streamer, windowSize: 3)

        viewModel.startMonitoring()
        for bpm in [60, 70, 80, 90, 100] {
            streamer.emit(bpm: bpm)
        }

        await vpWaitUntil { viewModel.readings.count == 3 }

        XCTAssertEqual(viewModel.readings.map(\.bpm), [80, 90, 100])
        XCTAssertEqual(viewModel.latestBPM, 100)

        viewModel.stopMonitoring()
    }

    func testAverageUsesOnlyTheCurrentWindow() async {
        let streamer = VP3ControllableHeartRateStreamer()
        let viewModel = HeartRateMonitorViewModel(streamer: streamer, windowSize: 2)

        viewModel.startMonitoring()
        streamer.emit(bpm: 10)
        streamer.emit(bpm: 70)
        streamer.emit(bpm: 90)

        await vpWaitUntil { viewModel.readings.count == 2 }

        XCTAssertEqual(viewModel.averageBPM, 80)

        viewModel.stopMonitoring()
    }

    func testStopCancelsConsumptionAndReturnsToIdle() async {
        let streamer = VP3ControllableHeartRateStreamer()
        let viewModel = HeartRateMonitorViewModel(streamer: streamer, windowSize: 5)

        viewModel.startMonitoring()
        streamer.emit(bpm: 70)
        await vpWaitUntil { viewModel.readings.count == 1 }

        viewModel.stopMonitoring()
        streamer.emit(bpm: 80)

        try? await Task.sleep(for: .milliseconds(50))

        XCTAssertEqual(viewModel.readings.count, 1)
        XCTAssertEqual(viewModel.status, .idle)
    }

    func testNaturalStreamFinishDisconnects() async {
        let streamer = VP3ControllableHeartRateStreamer()
        let viewModel = HeartRateMonitorViewModel(streamer: streamer, windowSize: 5)

        viewModel.startMonitoring()
        streamer.finish()

        await vpWaitUntil { viewModel.status == .disconnected }
        XCTAssertEqual(viewModel.status, .disconnected)
    }

    func testResetClearsReadingsAndStatus() async {
        let streamer = VP3ControllableHeartRateStreamer()
        let viewModel = HeartRateMonitorViewModel(streamer: streamer, windowSize: 5)

        viewModel.startMonitoring()
        streamer.emit(bpm: 70)
        await vpWaitUntil { viewModel.readings.count == 1 }

        viewModel.reset()

        XCTAssertTrue(viewModel.readings.isEmpty)
        XCTAssertEqual(viewModel.status, .idle)
        XCTAssertNil(viewModel.averageBPM)
    }
}
