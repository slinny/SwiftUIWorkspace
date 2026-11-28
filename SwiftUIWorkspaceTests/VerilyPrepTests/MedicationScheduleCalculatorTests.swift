//
//  MedicationScheduleCalculatorTests.swift
//  SwiftUIWorkspaceTests
//
//  Covers the date-math drill in
//  VerilyPrep2/MedicationSchedulePractice.swift. Pure logic, no views.
//

import XCTest
@testable import SwiftUIWorkspace

final class VP3MedicationScheduleCalculatorTests: XCTestCase {

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(
            from: DateComponents(
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute
            )
        )!
    }

    private func medication(
        id: String = "metformin",
        times: [(Int, Int)]
    ) -> ScheduledMedication {
        ScheduledMedication(
            id: id,
            name: id,
            dosage: "500 mg",
            times: times.map { DoseTime(hour: $0.0, minute: $0.1) }
        )
    }

    func testEarliestUpcomingDoseWinsAcrossMedications() {
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        let medications = [
            medication(id: "metformin", times: [(8, 0), (20, 0)]),
            medication(id: "lisinopril", times: [(9, 0)])
        ]

        let now = date(2026, 3, 10, 7, 0)
        let next = calculator.nextDose(for: medications, after: now)

        XCTAssertEqual(next?.medication.id, "metformin")
        XCTAssertEqual(next?.dueAt, date(2026, 3, 10, 8, 0))
    }

    func testDoseEarlierTodayRollsToTomorrow() {
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        let medications = [medication(times: [(8, 0), (20, 0)])]

        let now = date(2026, 3, 10, 21, 0)
        let next = calculator.nextDose(for: medications, after: now)

        XCTAssertEqual(next?.dueAt, date(2026, 3, 11, 8, 0))
    }

    func testMedicationWithNoTimesIsIgnored() {
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        let medications = [
            medication(id: "empty", times: []),
            medication(id: "lisinopril", times: [(9, 0)])
        ]

        let now = date(2026, 3, 10, 7, 0)
        let next = calculator.nextDose(for: medications, after: now)

        XCTAssertEqual(next?.medication.id, "lisinopril")
    }

    func testEmptyMedicationListReturnsNil() {
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        XCTAssertNil(calculator.nextDose(for: [], after: date(2026, 3, 10, 7, 0)))
    }

    func testAllTimesInThePastRollOver() {
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        let medications = [medication(times: [(8, 0)])]

        let now = date(2026, 3, 10, 23, 30)
        let next = calculator.nextDose(for: medications, after: now)

        XCTAssertEqual(next?.dueAt, date(2026, 3, 11, 8, 0))
    }

    func testDaylightSavingDayStillSchedulesEightAM() {
        // US spring forward: 2026-03-08. The wall-clock hour must survive.
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        let medications = [medication(times: [(8, 0)])]

        let now = date(2026, 3, 8, 0, 30)
        let next = calculator.nextDose(for: medications, after: now)

        let dueAt = try? XCTUnwrap(next?.dueAt)
        XCTAssertEqual(calendar.component(.hour, from: dueAt!), 8)
        XCTAssertEqual(calendar.component(.day, from: dueAt!), 8)
    }

    func testExactDoseTimeReturnsTheNextOccurrence() {
        // `Calendar.nextDate(after:)` is strictly after, so an exact match
        // schedules the next day. Worth stating out loud in the interview.
        let calculator = MedicationScheduleCalculator(calendar: calendar)
        let medications = [medication(times: [(8, 0)])]

        let now = date(2026, 3, 10, 8, 0)
        let next = calculator.nextDose(for: medications, after: now)

        XCTAssertEqual(next?.dueAt, date(2026, 3, 11, 8, 0))
    }
}
