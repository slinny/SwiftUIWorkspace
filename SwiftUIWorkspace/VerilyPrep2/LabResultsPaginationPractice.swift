//
//  LabResultsPaginationPractice.swift
//  VerilyPrep2
//
//  Practice 3 — Paginated lab results
//  Suggested time: 25–30 minutes
//
//  PROMPT
//  A patient app shows lab results returned from a cursor-paginated API.
//  Build the list state so scrolling loads the next page exactly once, duplicate
//  rows never appear, and a failed page can be retried without losing the rows
//  already on screen.
//
//  REQUIREMENTS
//  1. Load the first page when the view appears.
//  2. When the last visible row appears, load the next page if one exists.
//  3. Never run two page requests at the same time.
//  4. De-duplicate results by `id` before appending.
//  5. Stop requesting when `nextCursor` is nil.
//  6. Keep existing rows if a "load more" request fails.
//  7. Pull-to-refresh replaces the list only after a successful response.
//
//  FOLLOW-UPS
//  • Why is cursor pagination usually safer than page-number pagination?
//  • How would you avoid duplicate rows if the server shifts between requests?
//  • What would you change to support prefetching before the last row?
//  • How would you test the "only one request in flight" rule?
//

import SwiftUI
import Observation

// MARK: - Model

struct LabResult: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let value: Double
    let unit: String
    let referenceRange: String
    let isAbnormal: Bool
}

struct LabResultPage: Equatable, Sendable {
    let results: [LabResult]
    let nextCursor: String?
}

typealias LabResultPageLoader = @Sendable (String?) async throws -> LabResultPage

// MARK: - View model

@MainActor
@Observable
final class LabResultsPaginationViewModel {
    private(set) var results: [LabResult] = []
    private(set) var isInitialLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?
    private(set) var hasMore = true

    private var nextCursor: String?
    private var failedRequest: FailedRequest?
    private let loadPage: LabResultPageLoader

    private enum FailedRequest {
        case firstPage
        case nextPage
    }

    init(loadPage: @escaping LabResultPageLoader) {
        self.loadPage = loadPage
    }

    func loadInitialIfNeeded() async {
        // A cancelled or failed first load leaves `results` empty, so the next
        // appearance can try again without duplicating a successful load.
        guard results.isEmpty, !isInitialLoading else { return }
        await reload()
    }

    /// Pull-to-refresh. Existing rows stay visible until the new first page
    /// arrives, so a failed refresh doesn't blank the screen.
    func reload() async {
        guard !isInitialLoading, !isLoadingMore else { return }

        isInitialLoading = true
        defer { isInitialLoading = false }
        errorMessage = nil

        do {
            let page = try await loadPage(nil)
            try Task.checkCancellation()
            results = page.results
            nextCursor = page.nextCursor
            hasMore = page.nextCursor != nil
            failedRequest = nil
        } catch {
            guard !Task.isCancelled else { return }
            failedRequest = .firstPage
            errorMessage = results.isEmpty
                ? "Couldn't load lab results."
                : "Couldn't refresh. Showing the last loaded results."
        }
    }

    func loadMoreIfNeeded(current result: LabResult) async {
        guard result.id == results.last?.id else { return }
        await loadNextPage()
    }

    func retry() async {
        switch failedRequest {
        case .firstPage:
            await reload()
        case .nextPage:
            errorMessage = nil
            await loadNextPage()
        case nil:
            if results.isEmpty {
                await reload()
            } else {
                await loadNextPage()
            }
        }
    }

    private func loadNextPage() async {
        guard hasMore,
              !isInitialLoading,
              !isLoadingMore,
              errorMessage == nil
        else { return }

        isLoadingMore = true
        defer { isLoadingMore = false }

        do {
            let page = try await loadPage(nextCursor)
            try Task.checkCancellation()

            // Cursors can overlap if data changes between requests, so filter
            // out anything already on screen.
            let knownIDs = Set(results.map(\.id))
            results.append(contentsOf: page.results.filter { !knownIDs.contains($0.id) })

            nextCursor = page.nextCursor
            hasMore = page.nextCursor != nil
            failedRequest = nil
        } catch {
            guard !Task.isCancelled else { return }
            failedRequest = .nextPage
            errorMessage = "Couldn't load more results."
        }
    }
}

// MARK: - View

struct LabResultsPaginationView: View {
    @State private var viewModel: LabResultsPaginationViewModel

    init(viewModel: LabResultsPaginationViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.isInitialLoading && viewModel.results.isEmpty {
                ProgressView("Loading results…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.results.isEmpty {
                emptyOrError
            } else {
                resultsList
            }
        }
        .navigationTitle("Lab Results")
        .task { await viewModel.loadInitialIfNeeded() }
    }

    @ViewBuilder
    private var emptyOrError: some View {
        if let message = viewModel.errorMessage {
            ContentUnavailableView {
                Label("Unable to load results", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") {
                    Task { await viewModel.retry() }
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            ContentUnavailableView(
                "No lab results",
                systemImage: "testtube.2",
                description: Text("Results will appear here when they're ready.")
            )
        }
    }

    private var resultsList: some View {
        List {
            ForEach(viewModel.results) { result in
                LabResultRow(result: result)
                    .task { await viewModel.loadMoreIfNeeded(current: result) }
            }

            if viewModel.isLoadingMore {
                HStack {
                    Spacer()
                    ProgressView("Loading more…")
                    Spacer()
                }
            }

            if let message = viewModel.errorMessage {
                VStack(spacing: 8) {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task { await viewModel.retry() }
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
        }
        .refreshable { await viewModel.reload() }
    }
}

struct LabResultRow: View {
    let result: LabResult

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(result.name)
                    .font(.headline)
                Text("Reference: \(result.referenceRange)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(result.value.formatted()) \(result.unit)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(result.isAbnormal ? .red : .primary)

                if result.isAbnormal {
                    Text("Out of range")
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Preview support

actor MockLabResultsAPI {
    private let pages: [LabResultPage]

    init(pages: [LabResultPage]) {
        self.pages = pages
    }

    func loadPage(cursor: String?) async throws -> LabResultPage {
        try await Task.sleep(for: .milliseconds(700))

        let index = cursor.flatMap(Int.init) ?? 0
        guard pages.indices.contains(index) else {
            return LabResultPage(results: [], nextCursor: nil)
        }
        return pages[index]
    }
}

enum MockLabResults {
    static let pages: [LabResultPage] = [
        LabResultPage(
            results: [
                LabResult(id: "cbc-hemoglobin", name: "Hemoglobin", value: 13.8, unit: "g/dL", referenceRange: "13.5–17.5", isAbnormal: false),
                LabResult(id: "cbc-wbc", name: "White blood cells", value: 12.4, unit: "K/µL", referenceRange: "4.5–11.0", isAbnormal: true),
                LabResult(id: "cbc-platelets", name: "Platelets", value: 250, unit: "K/µL", referenceRange: "150–400", isAbnormal: false),
                LabResult(id: "bmp-sodium", name: "Sodium", value: 139, unit: "mmol/L", referenceRange: "135–145", isAbnormal: false)
            ],
            nextCursor: "1"
        ),
        LabResultPage(
            results: [
                LabResult(id: "bmp-potassium", name: "Potassium", value: 5.6, unit: "mmol/L", referenceRange: "3.5–5.1", isAbnormal: true),
                LabResult(id: "bmp-chloride", name: "Chloride", value: 101, unit: "mmol/L", referenceRange: "98–107", isAbnormal: false),
                LabResult(id: "bmp-glucose", name: "Glucose", value: 92, unit: "mg/dL", referenceRange: "70–99", isAbnormal: false),
                // Same ID as a page-one row on purpose. The view model should
                // filter this duplicate out.
                LabResult(id: "cbc-hemoglobin", name: "Hemoglobin", value: 13.8, unit: "g/dL", referenceRange: "13.5–17.5", isAbnormal: false)
            ],
            nextCursor: "2"
        ),
        LabResultPage(
            results: [
                LabResult(id: "hba1c", name: "Hemoglobin A1c", value: 5.4, unit: "%", referenceRange: "4.0–5.6", isAbnormal: false),
                LabResult(id: "tsh", name: "TSH", value: 2.1, unit: "mIU/L", referenceRange: "0.4–4.0", isAbnormal: false),
                LabResult(id: "ldl", name: "LDL cholesterol", value: 128, unit: "mg/dL", referenceRange: "0–99", isAbnormal: true),
                LabResult(id: "hdl", name: "HDL cholesterol", value: 58, unit: "mg/dL", referenceRange: "40–60", isAbnormal: false)
            ],
            nextCursor: nil
        )
    ]
}

#Preview("Paginated lab results") {
    let api = MockLabResultsAPI(pages: MockLabResults.pages)

    NavigationStack {
        LabResultsPaginationView(
            viewModel: LabResultsPaginationViewModel { cursor in
                try await api.loadPage(cursor: cursor)
            }
        )
    }
}
