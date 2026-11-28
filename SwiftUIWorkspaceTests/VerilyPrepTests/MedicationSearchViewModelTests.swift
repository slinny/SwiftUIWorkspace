//
//  MedicationSearchViewModelTests.swift
//  SwiftUIWorkspaceTests
//
//  Covers the debounce / cancellation drill in
//  VerilyPrep2/MedicationSearchPractice.swift.
//

import XCTest
@testable import SwiftUIWorkspace

@MainActor
final class VP3MedicationSearchViewModelTests: XCTestCase {

    private func makeMedication(_ name: String) -> Medication {
        Medication(id: name, name: name, strength: "10 mg", form: "Tablet")
    }

    func testEmptyQueryStaysIdleAndNeverCallsTheClient() async {
        let counter = VP3Counter()
        let viewModel = MedicationSearchViewModel(debounce: .zero) { _ in
            await counter.increment()
            return []
        }

        viewModel.query = "   "
        await viewModel.searchCurrentQuery()

        XCTAssertEqual(viewModel.state, .idle)
        let calls = await counter.value
        XCTAssertEqual(calls, 0)
    }

    func testResultsAreExposed() async {
        let viewModel = MedicationSearchViewModel(debounce: .zero) { _ in
            [Medication(id: "metformin", name: "Metformin", strength: "500 mg", form: "Tablet")]
        }

        viewModel.query = "met"
        await viewModel.searchCurrentQuery()

        XCTAssertEqual(
            viewModel.state,
            .results([Medication(id: "metformin", name: "Metformin", strength: "500 mg", form: "Tablet")])
        )
    }

    func testEmptyResultIsItsOwnState() async {
        let viewModel = MedicationSearchViewModel(debounce: .zero) { _ in [] }

        viewModel.query = "zzz"
        await viewModel.searchCurrentQuery()

        XCTAssertEqual(viewModel.state, .empty)
    }

    func testFailureIsReportedAndRetryCallsAgain() async {
        let counter = VP3Counter()
        let viewModel = MedicationSearchViewModel(debounce: .zero) { _ in
            await counter.increment()
            throw URLError(.notConnectedToInternet)
        }

        viewModel.query = "met"
        await viewModel.searchCurrentQuery()
        XCTAssertEqual(viewModel.state, .failed)

        await viewModel.retry()
        XCTAssertEqual(viewModel.state, .failed)

        let calls = await counter.value
        XCTAssertEqual(calls, 2)
    }

    func testCancelledSearchDoesNotOverwriteState() async {
        // A five second debounce means the sleep is still pending when we cancel,
        // so the CancellationError path runs and must leave state untouched.
        let viewModel = MedicationSearchViewModel(debounce: .seconds(5)) { _ in
            [Medication(id: "metformin", name: "Metformin", strength: "500 mg", form: "Tablet")]
        }

        viewModel.query = "met"
        let task = Task { await viewModel.searchCurrentQuery() }
        await vpWaitUntil { viewModel.state == .searching }

        task.cancel()
        await task.value

        XCTAssertEqual(viewModel.state, .searching)
    }

    func testNewQuerySupersedesPrevious() async {
        let viewModel = MedicationSearchViewModel(debounce: .zero) { query in
            [Medication(id: query, name: query, strength: "1 mg", form: "Tablet")]
        }

        viewModel.query = "met"
        await viewModel.searchCurrentQuery()

        viewModel.query = "lisinopril"
        await viewModel.searchCurrentQuery()

        guard case .results(let medications) = viewModel.state else {
            return XCTFail("Expected results, got \(viewModel.state)")
        }
        XCTAssertEqual(medications.map(\.id), ["lisinopril"])
    }
}
