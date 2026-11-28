//
//  MedicationSearchPractice.swift
//  VerilyPrep2
//
//  Practice 2 — Debounced medication search
//  Suggested time: 25–30 minutes
//
//  PROMPT
//  A clinician-facing app lets care teams search a medication formulary. Each
//  keystroke should not hit the network. After the user pauses typing, run one
//  search and make sure a slow, older request can never overwrite newer results.
//
//  REQUIREMENTS
//  1. Empty or whitespace-only queries return to `.idle` without a request.
//  2. Wait for the debounce interval before calling the search client.
//  3. A new query cancels the previous in-flight search.
//  4. An empty result set is a distinct `.empty` state.
//  5. A thrown error moves to `.failed`; `retry()` runs immediately.
//  6. A cancelled search must not change the state.
//
//  FOLLOW-UPS
//  • Why is `.task(id:)` a good fit for a search field in SwiftUI?
//  • How would you test that a stale response is ignored?
//  • What if the user types the same query again?
//  • How would you add pagination or offline recent searches?
//

import SwiftUI
import Observation

// MARK: - Model

struct Medication: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let strength: String
    let form: String
}

// MARK: - View model

@MainActor
@Observable
final class MedicationSearchViewModel {
    enum State: Equatable {
        case idle
        case searching
        case results([Medication])
        case empty
        case failed
    }

    var query = ""
    private(set) var state: State = .idle

    private let debounce: Duration
    private let search: @Sendable (String) async throws -> [Medication]

    init(
        debounce: Duration = .milliseconds(300),
        search: @escaping @Sendable (String) async throws -> [Medication]
    ) {
        self.debounce = debounce
        self.search = search
    }

    /// Called from `.task(id: viewModel.query)`, so SwiftUI cancels this task
    /// automatically whenever `query` changes.
    func searchCurrentQuery() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            state = .idle
            return
        }

        await performSearch(trimmed, delay: debounce)
    }

    func retry() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        await performSearch(trimmed, delay: .zero)
    }

    private func performSearch(_ text: String, delay: Duration) async {
        state = .searching

        do {
            try await Task.sleep(for: delay)
            try Task.checkCancellation()

            let results = try await search(text)
            try Task.checkCancellation()

            state = results.isEmpty ? .empty : .results(results)
        } catch is CancellationError {
            // A newer query superseded this one. The newer task owns the
            // state, so leave it alone.
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }
}

// MARK: - View

struct MedicationSearchView: View {
    @State private var viewModel: MedicationSearchViewModel

    init(viewModel: MedicationSearchViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle("Medications")
            .searchable(
                text: $viewModel.query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search by name"
            )
            .task(id: viewModel.query) {
                await viewModel.searchCurrentQuery()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView(
                "Find a medication",
                systemImage: "pills",
                description: Text("Search the formulary by medication name.")
            )

        case .searching:
            ProgressView("Searching…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .results(let medications):
            List(medications) { medication in
                VStack(alignment: .leading, spacing: 2) {
                    Text(medication.name)
                        .font(.headline)
                    Text("\(medication.strength) · \(medication.form)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
            }
            .listStyle(.plain)

        case .empty:
            ContentUnavailableView.search(text: viewModel.query)

        case .failed:
            ContentUnavailableView {
                Label("Search failed", systemImage: "exclamationmark.magnifyingglass")
            } description: {
                Text("Check your connection and try again.")
            } actions: {
                Button("Retry") {
                    Task { await viewModel.retry() }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

// MARK: - Preview support

enum MockMedicationCatalog {
    static let medications: [Medication] = [
        Medication(id: "metformin-500", name: "Metformin", strength: "500 mg", form: "Tablet"),
        Medication(id: "metformin-1000", name: "Metformin ER", strength: "1000 mg", form: "Tablet"),
        Medication(id: "metoprolol-25", name: "Metoprolol", strength: "25 mg", form: "Tablet"),
        Medication(id: "lisinopril-10", name: "Lisinopril", strength: "10 mg", form: "Tablet"),
        Medication(id: "atorvastatin-20", name: "Atorvastatin", strength: "20 mg", form: "Tablet"),
        Medication(id: "insulin-glargine", name: "Insulin glargine", strength: "100 units/mL", form: "Injection")
    ]

    static func search(_ query: String) async throws -> [Medication] {
        try await Task.sleep(for: .milliseconds(500))
        return medications.filter {
            $0.name.localizedCaseInsensitiveContains(query)
        }
    }
}

enum FailingMedicationCatalog {
    static func search(_ query: String) async throws -> [Medication] {
        try await Task.sleep(for: .milliseconds(400))
        throw URLError(.notConnectedToInternet)
    }
}

#Preview("Medication search") {
    NavigationStack {
        MedicationSearchView(
            viewModel: MedicationSearchViewModel { query in
                try await MockMedicationCatalog.search(query)
            }
        )
    }
}

#Preview("Search failure") {
    NavigationStack {
        MedicationSearchView(
            viewModel: MedicationSearchViewModel { query in
                try await FailingMedicationCatalog.search(query)
            }
        )
    }
}
