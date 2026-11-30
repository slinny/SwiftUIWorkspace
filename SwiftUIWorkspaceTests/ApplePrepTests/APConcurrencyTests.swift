//
//  APConcurrencyTests.swift
//  SwiftUIWorkspaceTests / ApplePrepTests
//
//  Covers 01-Concurrency. Every assertion targets the *solution* type; the
//  practice type is the same surface with the bug left in, so swapping the
//  identifier is the self-check.
//

import XCTest
@testable import SwiftUIWorkspace

final class APConcurrencyTests: XCTestCase {

    func testDataRaceSolutionIsAlwaysCorrect() {
        let expected = 8 * 1_000
        for _ in 0..<3 {
            XCTAssertEqual(AP01DataRaceSolution.run(), expected)
        }
    }

    func testActorVersionIsAlwaysCorrect() async {
        let value = await AP01DataRaceSolution.runWithActor()
        XCTAssertEqual(value, 8 * 1_000)
    }

    /// The practice version hangs here. The guard is the whole drill.
    func testSameQueueSyncDoesNotDeadlock() {
        let queue = DispatchQueue(label: "ap02.serial")
        let key = DispatchSpecificKey<Int>()
        queue.setSpecific(key: key, value: 1)

        var result = 0
        queue.sync {
            result = AP02DeadlockSolution.readValue(
                on: queue,
                key: key,
                value: 42
            )
        }

        XCTAssertEqual(result, 42)
    }

    func testActorReentrancyReservesBeforeSuspending() async {
        let account = AP03AccountSolution(balance: 100)

        var successes = 0
        await withTaskGroup(of: Bool.self) { group in
            for _ in 0..<5 {
                group.addTask { await account.withdraw(30) }
            }
            for await didWithdraw in group where didWithdraw {
                successes += 1
            }
        }

        let balance = await account.balance
        XCTAssertEqual(successes, 3)
        XCTAssertEqual(balance, 10)
    }

    func testCancellationStopsTheLoop() async {
        let task = Task { await AP04CancellationSolution.process() }
        task.cancel()

        let completed = await task.value
        XCTAssertLessThan(completed, 1_000)
    }

    func testThrowingCancellationThrows() async {
        let task = Task {
            try await AP04CancellationSolution.processThrowing()
        }
        task.cancel()

        do {
            _ = try await task.value
            XCTFail("Expected CancellationError")
        } catch is CancellationError {
            // Expected.
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
