//
//  MedicationSchedulePractice.swift
//  VerilyPrep2
//
//  Practice 6 — Next-dose calculation
//  Suggested time: 20–25 minutes
//
//  PROMPT
//  A medication-reminder screen shows the user's daily dosing schedule and the
//  next dose that is due. Build the pure date logic first, then render it.
//
//  REQUIREMENTS
//  1. Each medication has one or more daily dose times (hour + minute).
//  2. `nextDose(after:)` returns the earliest upcoming occurrence across all
//     medications, including doses that roll over to tomorrow.
//  3. A dose scheduled earlier today is not returned; the next occurrence is
//     tomorrow at that time.
//  4. An empty medication list or empty times array returns nil.
//  5. The screen displays the next dose and the full daily schedule.
//
//  FOLLOW-UPS
//  • How do time zones and daylight-saving transitions affect this logic?
//  • What should happen when `now` is exactly a dose time?
//  • How would you represent "take with food" or "every 8 hours" schedules?
//  • How would you unit-test midnight rollover without waiting until midnight?
//

import SwiftUI
import Observation

// MARK: - Model

struct DoseTime: Identifiable, Equatable, Sendable {
    let hour: Int
    let minute: Int

    var id: String {
        String(format: "%02d:%02d", hour, minute)
    }

    var label: String {
        let calendar = Calendar.current
        let date = calendar.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: .now
        ) ?? .now

        return date.formatted(date: .omitted, time: .shortened)
    }
}

struct ScheduledMedication: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let dosage: String
    let times: [DoseTime]
}

struct DoseOccurrence: Identifiable, Equatable, Sendable {
    let medication: ScheduledMedication
    let dueAt: Date

    var id: String {
        "\(medication.id)-\(dueAt.timeIntervalSince1970)"
    }
}

// MARK: - Calculator

struct MedicationScheduleCalculator {
    var calendar: Calendar = .current

    func nextDose(
        for medications: [ScheduledMedication],
        after now: Date = .now
    ) -> DoseOccurrence? {
        var next: DoseOccurrence?

        for medication in medications {
            for time in medication.times {
                guard let dueAt = nextOccurrence(
                    hour: time.hour,
                    minute: time.minute,
                    after: now
                ) else { continue }

                if next == nil || dueAt < next!.dueAt {
                    next = DoseOccurrence(medication: medication, dueAt: dueAt)
                }
            }
        }

        return next
    }

    func nextOccurrence(hour: Int, minute: Int, after now: Date) -> Date? {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute

        return calendar.nextDate(
            after: now,
            matching: components,
            matchingPolicy: .nextTime
        )
    }
}

// MARK: - View model

@MainActor
@Observable
final class MedicationScheduleViewModel {
    let medications: [ScheduledMedication]

    private let calculator: MedicationScheduleCalculator
    private let now: @Sendable () -> Date

    init(
        medications: [ScheduledMedication],
        calculator: MedicationScheduleCalculator = MedicationScheduleCalculator(),
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.medications = medications
        self.calculator = calculator
        self.now = now
    }

    var nextDose: DoseOccurrence? {
        calculator.nextDose(for: medications, after: now())
    }
}

// MARK: - View

struct MedicationScheduleView: View {
    @State private var viewModel: MedicationScheduleViewModel

    init(viewModel: MedicationScheduleViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            Section("Next dose") {
                if let nextDose = viewModel.nextDose {
                    nextDoseRow(nextDose)
                } else {
                    Text("No upcoming doses scheduled.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Daily schedule") {
                if viewModel.medications.isEmpty {
                    Text("No medications added yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.medications) { medication in
                        medicationRow(medication)
                    }
                }
            }
        }
        .navigationTitle("Medications")
    }

    private func nextDoseRow(_ nextDose: DoseOccurrence) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(nextDose.medication.name)
                .font(.title3.weight(.semibold))

            Text(nextDose.medication.dosage)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Label(
                    nextDose.dueAt.formatted(date: .omitted, time: .shortened),
                    systemImage: "clock"
                )

                Text(nextDose.dueAt, style: .relative)
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
        }
        .padding(.vertical, 4)
    }

    private func medicationRow(_ medication: ScheduledMedication) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(medication.name)
                .font(.headline)

            Text(medication.dosage)
                .font(.caption)
                .foregroundStyle(.secondary)

            if medication.times.isEmpty {
                Text("No times scheduled")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text(medication.times.map(\.label).joined(separator: " · "))
                    .font(.subheadline)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Preview support

extension ScheduledMedication {
    static let samples: [ScheduledMedication] = [
        ScheduledMedication(
            id: "metformin",
            name: "Metformin",
            dosage: "500 mg",
            times: [DoseTime(hour: 8, minute: 0), DoseTime(hour: 20, minute: 0)]
        ),
        ScheduledMedication(
            id: "lisinopril",
            name: "Lisinopril",
            dosage: "10 mg",
            times: [DoseTime(hour: 9, minute: 0)]
        ),
        ScheduledMedication(
            id: "vitamin-d",
            name: "Vitamin D3",
            dosage: "1000 IU",
            times: [DoseTime(hour: 13, minute: 30)]
        )
    ]
}

#Preview("Medication schedule") {
    NavigationStack {
        MedicationScheduleView(
            viewModel: MedicationScheduleViewModel(
                medications: ScheduledMedication.samples
            )
        )
    }
}
