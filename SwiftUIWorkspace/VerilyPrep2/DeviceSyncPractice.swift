//
//  DeviceSyncPractice.swift
//  VerilyPrep2
//
//  Practice 5 — Cached device readings (stale-while-revalidate)
//  Suggested time: 25–30 minutes
//
//  PROMPT
//  A glucose-monitoring screen must feel instant on launch. Show the cached
//  snapshot immediately, then refresh from the network. If the refresh fails,
//  keep the cached readings visible and explain that the data is stale.
//
//  REQUIREMENTS
//  1. On first load, read the cache and render it right away.
//  2. After the cache is applied, refresh from the network.
//  3. Never run two refreshes at once.
//  4. A successful refresh replaces the rows and updates "last synced".
//  5. A failed refresh keeps existing rows and shows a non-blocking message.
//  6. Readings are sorted newest first.
//  7. Expose a `isStale` flag when the last sync is older than 15 minutes.
//
//  FOLLOW-UPS
//  • What would you cache in a real app: the raw response, a decoded model,
//    or both? What are the migration risks?
//  • How would you avoid showing the "cached" badge when the refresh finishes
//    in under 100 ms?
//  • Should the cache be scoped per user? What happens on logout?
//  • How would you test this without hitting the network?
//

import SwiftUI
import Observation
import Foundation

// MARK: - Model

struct GlucoseReading: Identifiable, Equatable, Sendable {
    let id: String
    let value: Int
    let recordedAt: Date
}

struct GlucoseSnapshot: Equatable, Sendable {
    let readings: [GlucoseReading]
    let syncedAt: Date
}

protocol GlucoseStore: Sendable {
    func cachedSnapshot() async -> GlucoseSnapshot?
    func fetchLatestSnapshot() async throws -> GlucoseSnapshot
}

// MARK: - View model

@MainActor
@Observable
final class DeviceSyncViewModel {
    private(set) var readings: [GlucoseReading] = []
    private(set) var lastSyncedAt: Date?
    private(set) var isRefreshing = false
    private(set) var errorMessage: String?
    private(set) var isShowingCachedData = false

    private let store: GlucoseStore
    private let now: @Sendable () -> Date

    init(store: GlucoseStore, now: @escaping @Sendable () -> Date = { .now }) {
        self.store = store
        self.now = now
    }

    var latestReading: GlucoseReading? {
        readings.first
    }

    var isStale: Bool {
        guard let lastSyncedAt else { return false }
        return now().timeIntervalSince(lastSyncedAt) > 15 * 60
    }

    /// Renders the cache first, then revalidates. Called from `.task`, so it runs
    /// again when the screen reappears.
    func load() async {
        if let cached = await store.cachedSnapshot() {
            apply(cached, isCached: true)
        }

        await refresh()
    }

    func refresh() async {
        guard !isRefreshing else { return }

        isRefreshing = true
        errorMessage = nil
        defer { isRefreshing = false }

        do {
            let snapshot = try await store.fetchLatestSnapshot()
            try Task.checkCancellation()
            apply(snapshot, isCached: false)
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = readings.isEmpty
                ? "Couldn't load your readings."
                : "Couldn't refresh. Showing your last synced readings."
        }
    }

    private func apply(_ snapshot: GlucoseSnapshot, isCached: Bool) {
        readings = snapshot.readings.sorted { $0.recordedAt > $1.recordedAt }
        lastSyncedAt = snapshot.syncedAt
        isShowingCachedData = isCached
    }
}

// MARK: - View

struct DeviceSyncView: View {
    @State private var viewModel: DeviceSyncViewModel

    init(viewModel: DeviceSyncViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            summarySection
            errorSection
            readingsSection
        }
        .navigationTitle("Glucose")
        .refreshable { await viewModel.refresh() }
        .overlay { initialLoadingOverlay }
        .task { await viewModel.load() }
    }

    private var summarySection: some View {
        Section {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Latest")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.latestReading.map { "\($0.value) mg/dL" } ?? "—")
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }

                Spacer()

                if viewModel.isRefreshing {
                    ProgressView()
                }
            }

            HStack {
                Text("Last synced")
                Spacer()
                if let lastSyncedAt = viewModel.lastSyncedAt {
                    Text(lastSyncedAt, format: .relative(presentation: .named))
                } else {
                    Text("Never")
                }
                if viewModel.isStale {
                    Text("Stale")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.orange.opacity(0.15), in: Capsule())
                        .foregroundStyle(.orange)
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            if viewModel.isShowingCachedData {
                Label("Showing cached data", systemImage: "internaldrive")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }

    @ViewBuilder
    private var errorSection: some View {
        if let errorMessage = viewModel.errorMessage {
            Section {
                Label(errorMessage, systemImage: "wifi.exclamationmark")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
    }

    private var readingsSection: some View {
        Section("Recent readings") {
            if viewModel.readings.isEmpty {
                Text(viewModel.isRefreshing ? "Syncing…" : "No readings yet.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.readings) { reading in
                    HStack {
                        Text("\(reading.value) mg/dL")
                            .monospacedDigit()
                        Spacer()
                        Text(reading.recordedAt, format: .dateTime.hour().minute())
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var initialLoadingOverlay: some View {
        if viewModel.isRefreshing && viewModel.readings.isEmpty {
            ProgressView("Syncing…")
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

// MARK: - Preview support

actor MockGlucoseStore: GlucoseStore {
    private let cached: GlucoseSnapshot?
    private let latest: GlucoseSnapshot
    private let shouldFail: Bool

    init(cached: GlucoseSnapshot?, latest: GlucoseSnapshot, shouldFail: Bool = false) {
        self.cached = cached
        self.latest = latest
        self.shouldFail = shouldFail
    }

    func cachedSnapshot() async -> GlucoseSnapshot? {
        cached
    }

    func fetchLatestSnapshot() async throws -> GlucoseSnapshot {
        try await Task.sleep(for: .milliseconds(900))

        if shouldFail {
            throw URLError(.notConnectedToInternet)
        }
        return latest
    }
}

enum MockGlucoseSnapshots {
    static let cached = GlucoseSnapshot(
        readings: [
            GlucoseReading(id: "cached-1", value: 118, recordedAt: .now.addingTimeInterval(-2 * 60 * 60)),
            GlucoseReading(id: "cached-2", value: 124, recordedAt: .now.addingTimeInterval(-3 * 60 * 60)),
            GlucoseReading(id: "cached-3", value: 109, recordedAt: .now.addingTimeInterval(-4 * 60 * 60))
        ],
        syncedAt: .now.addingTimeInterval(-2 * 60 * 60)
    )

    static let latest = GlucoseSnapshot(
        readings: [
            GlucoseReading(id: "fresh-1", value: 112, recordedAt: .now.addingTimeInterval(-10 * 60)),
            GlucoseReading(id: "fresh-2", value: 118, recordedAt: .now.addingTimeInterval(-70 * 60)),
            GlucoseReading(id: "fresh-3", value: 124, recordedAt: .now.addingTimeInterval(-130 * 60)),
            GlucoseReading(id: "fresh-4", value: 109, recordedAt: .now.addingTimeInterval(-190 * 60))
        ],
        syncedAt: .now
    )
}

#Preview("Cached, then refreshed") {
    NavigationStack {
        DeviceSyncView(
            viewModel: DeviceSyncViewModel(
                store: MockGlucoseStore(
                    cached: MockGlucoseSnapshots.cached,
                    latest: MockGlucoseSnapshots.latest
                )
            )
        )
    }
}

#Preview("Offline with cache") {
    NavigationStack {
        DeviceSyncView(
            viewModel: DeviceSyncViewModel(
                store: MockGlucoseStore(
                    cached: MockGlucoseSnapshots.cached,
                    latest: MockGlucoseSnapshots.latest,
                    shouldFail: true
                )
            )
        )
    }
}
