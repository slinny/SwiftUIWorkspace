//
//  VerilyPrepIndexView.swift
//  SwiftUIWorkspace
//
//  Entry point for the VerilyPrep2 practice set.
//
//  Run the app with `--verily-prep-demo` in the scheme's launch arguments, or
//  open this file's preview. Each row pushes one self-contained exercise.
//

import SwiftUI

enum VerilyPractice: String, CaseIterable, Identifiable {
    case heartRate
    case medicationSearch
    case labResults
    case trialEnrollment
    case deviceSync
    case medicationSchedule

    var id: String { rawValue }

    var title: String {
        switch self {
        case .heartRate: "Live heart rate"
        case .medicationSearch: "Medication search"
        case .labResults: "Paginated lab results"
        case .trialEnrollment: "Trial enrollment form"
        case .deviceSync: "Cached device readings"
        case .medicationSchedule: "Medication schedule"
        }
    }

    var subtitle: String {
        switch self {
        case .heartRate: "AsyncStream, task lifecycle, rolling window"
        case .medicationSearch: "Debounce, cancellation, stale responses"
        case .labResults: "Cursor pagination, dedupe, retry"
        case .trialEnrollment: "Validation, async submit, double-tap guard"
        case .deviceSync: "Stale-while-revalidate and offline states"
        case .medicationSchedule: "Calendar math and midnight rollover"
        }
    }

    var systemImage: String {
        switch self {
        case .heartRate: "heart.text.square"
        case .medicationSearch: "magnifyingglass"
        case .labResults: "testtube.2"
        case .trialEnrollment: "checkmark.seal"
        case .deviceSync: "internaldrive"
        case .medicationSchedule: "clock.badge.checkmark"
        }
    }
}

struct VerilyPrepIndexView: View {
    var body: some View {
        NavigationStack {
            List(VerilyPractice.allCases) { practice in
                NavigationLink {
                    destination(for: practice)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: practice.systemImage)
                            .font(.title3)
                            .foregroundStyle(.tint)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(practice.title)
                                .font(.headline)
                            Text(practice.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .navigationTitle("Verily Prep 2")
        }
    }

    @ViewBuilder
    private func destination(for practice: VerilyPractice) -> some View {
        switch practice {
        case .heartRate:
            heartRateView
        case .medicationSearch:
            medicationSearchView
        case .labResults:
            labResultsView
        case .trialEnrollment:
            trialEnrollmentView
        case .deviceSync:
            deviceSyncView
        case .medicationSchedule:
            medicationScheduleView
        }
    }

    private var heartRateView: some View {
        HeartRateMonitorView(
            viewModel: HeartRateMonitorViewModel(
                streamer: SimulatedHeartRateStreamer(),
                windowSize: 8
            )
        )
    }

    private var medicationSearchView: some View {
        MedicationSearchView(
            viewModel: MedicationSearchViewModel { query in
                try await MockMedicationCatalog.search(query)
            }
        )
    }

    private var labResultsView: some View {
        let api = MockLabResultsAPI(pages: MockLabResults.pages)

        return LabResultsPaginationView(
            viewModel: LabResultsPaginationViewModel { cursor in
                try await api.loadPage(cursor: cursor)
            }
        )
    }

    private var trialEnrollmentView: some View {
        TrialEnrollmentFormView(
            viewModel: TrialEnrollmentViewModel { _ in
                try await Task.sleep(for: .milliseconds(900))
            }
        )
    }

    private var deviceSyncView: some View {
        DeviceSyncView(
            viewModel: DeviceSyncViewModel(
                store: MockGlucoseStore(
                    cached: MockGlucoseSnapshots.cached,
                    latest: MockGlucoseSnapshots.latest
                )
            )
        )
    }

    private var medicationScheduleView: some View {
        MedicationScheduleView(
            viewModel: MedicationScheduleViewModel(
                medications: ScheduledMedication.samples
            )
        )
    }
}

#Preview("Verily prep index") {
    VerilyPrepIndexView()
}
