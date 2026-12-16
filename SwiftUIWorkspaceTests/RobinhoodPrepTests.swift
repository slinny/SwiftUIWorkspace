import XCTest
@testable import SwiftUIWorkspace

final class RobinhoodPrepTests: XCTestCase {
    func testManualPauseSurvivesVisibilityChanges() {
        let clock = RHStopwatch()
        let t = ContinuousClock.now
        clock.update(active: true, now: t)
        clock.update(active: true, toggle: true, now: t + .seconds(2))
        clock.update(active: false, now: t + .seconds(3))
        clock.update(active: true, now: t + .seconds(8))
        XCTAssertEqual(clock.elapsed(at: t + .seconds(10)), .seconds(2))
    }

    func testQueueContinuesAfterFailure() async {
        let queue = RHOrderQueue { symbol, attempt in
            try await RHMockOrderService(delay: .zero).submit(symbol, attempt: attempt)
        }
        for symbol in ["NVDA", "TSLA", "AAPL"] { await queue.enqueue(symbol) }
        var iterator = queue.updates.makeAsyncIterator()
        let orders = await iterator.next()
        XCTAssertEqual(orders?.map(\.status), ["Failed", "Completed", "Completed"])
    }

    func testOrdersArrivingDuringRetryWaitTheirTurn() async {
        actor Recorder {
            var calls: [String] = []
            func record(_ call: String) { calls.append(call) }
        }
        let recorder = Recorder()
        let (started, signal) = AsyncStream<Void>.makeStream()
        let (gate, release) = AsyncStream<Void>.makeStream()
        let queue = RHOrderQueue { symbol, attempt in
            await recorder.record("\(symbol)\(attempt)")
            if symbol == "TSLA" && attempt == 1 {
                signal.yield(())
                for await _ in gate { break }
            }
            try await RHMockOrderService(delay: .zero).submit(symbol, attempt: attempt)
        }
        let worker = Task { await queue.enqueue("TSLA") }
        for await _ in started { break }
        await queue.enqueue("NVDA")
        await queue.enqueue("AAPL")
        release.finish()
        await worker.value
        let calls = await recorder.calls
        XCTAssertEqual(calls, ["TSLA1", "TSLA2", "TSLA3", "NVDA1", "NVDA2", "NVDA3", "AAPL1"])
    }

    func testBatchKeepsOrderAndPartialFailures() async throws {
        let rows = try await RHBatch.run(["B", "A", "C"]) { key in
            if key == "A" { throw URLError(.timedOut) }
            return 10
        }
        XCTAssertEqual(rows, ["B · $10", "A · Unavailable", "C · $10"])
    }

    @MainActor func testWatchlistDecoding() async {
        let model = RHWatchlistModel()
        await model.load { Data("[]".utf8) }
        guard case .loaded(let quotes) = model.state else { return XCTFail() }
        XCTAssertTrue(quotes.isEmpty)
        await model.load { Data("invalid".utf8) }
        guard case .failed = model.state else { return XCTFail() }
    }
}

extension RobinhoodPrepTests {
    func testStoppingQueueSkipsPendingOrdersAndRetries() async {
        let (started, signal) = AsyncStream<Void>.makeStream()
        let (gate, release) = AsyncStream<Void>.makeStream()
        let queue = RHOrderQueue { symbol, attempt in
            XCTAssertEqual(symbol, "First")
            XCTAssertEqual(attempt, 1)
            signal.yield(())
            for await _ in gate { break }
            throw URLError(.timedOut)
        }
        let worker = Task { await queue.enqueue("First") }
        for await _ in started { break }
        await queue.enqueue("Second")
        await queue.stop()
        release.finish()
        await worker.value
    }

    @MainActor func testSlowWatchlistResultCannotReplaceNewerQuotes() async {
        let model = RHWatchlistModel()
        let (started, signal) = AsyncStream<Void>.makeStream()
        let (gate, release) = AsyncStream<Void>.makeStream()
        let slow = Task {
            await model.load {
                signal.yield(())
                for await _ in gate { break }
                return Data("[]".utf8)
            }
        }
        for await _ in started { break }
        await model.load { Data(#"[{"symbol":"MSFT","price":402}]"#.utf8) }
        release.finish()
        await slow.value
        guard case .loaded(let quotes) = model.state else { return XCTFail() }
        XCTAssertEqual(quotes.map(\.symbol), ["MSFT"])
    }
}
