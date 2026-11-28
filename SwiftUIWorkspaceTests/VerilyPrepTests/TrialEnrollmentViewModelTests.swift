//
//  TrialEnrollmentViewModelTests.swift
//  SwiftUIWorkspaceTests
//
//  Covers the form-validation drill in
//  VerilyPrep2/TrialEnrollmentFormPractice.swift.
//

import XCTest
@testable import SwiftUIWorkspace

@MainActor
final class VP3TrialEnrollmentViewModelTests: XCTestCase {

    private func validDraft() -> TrialEnrollmentDraft {
        TrialEnrollmentDraft(
            fullName: "Ada Lovelace",
            email: "ada@example.com",
            age: "36"
        )
    }

    func testInvalidDraftShowsFieldErrorsAndNeverSubmits() async {
        let spy = VP3SubmitSpy()
        let viewModel = TrialEnrollmentViewModel { draft in
            try await spy.submit(draft)
        }

        viewModel.draft = TrialEnrollmentDraft(fullName: "A", email: "nope", age: "9")
        await viewModel.submit()

        XCTAssertTrue(viewModel.showValidation)
        XCTAssertNotNil(viewModel.validation.nameError)
        XCTAssertNotNil(viewModel.validation.emailError)
        XCTAssertNotNil(viewModel.validation.ageError)
        XCTAssertFalse(viewModel.didSubmit)

        let submissions = await spy.drafts
        XCTAssertTrue(submissions.isEmpty)
    }

    func testValidDraftSubmitsAndShowsConfirmation() async {
        let spy = VP3SubmitSpy()
        let viewModel = TrialEnrollmentViewModel { draft in
            try await spy.submit(draft)
        }

        viewModel.draft = validDraft()
        await viewModel.submit()

        XCTAssertTrue(viewModel.didSubmit)
        XCTAssertNil(viewModel.submissionError)

        let submissions = await spy.drafts
        XCTAssertEqual(submissions, [validDraft()])
    }

    func testDoubleTapSubmitsExactlyOnce() async {
        let spy = VP3SubmitSpy()
        await spy.setDelay(.milliseconds(80))

        let viewModel = TrialEnrollmentViewModel { draft in
            try await spy.submit(draft)
        }
        viewModel.draft = validDraft()

        async let first: Void = viewModel.submit()
        async let second: Void = viewModel.submit()
        _ = await (first, second)

        let submissions = await spy.drafts
        XCTAssertEqual(submissions.count, 1)
    }

    func testFailureIsReportedAndRetrySucceeds() async {
        let spy = VP3SubmitSpy()
        await spy.setError(URLError(.notConnectedToInternet))

        let viewModel = TrialEnrollmentViewModel { draft in
            try await spy.submit(draft)
        }
        viewModel.draft = validDraft()

        await viewModel.submit()
        XCTAssertNotNil(viewModel.submissionError)
        XCTAssertFalse(viewModel.didSubmit)

        await spy.setError(nil)
        await viewModel.submit()

        XCTAssertNil(viewModel.submissionError)
        XCTAssertTrue(viewModel.didSubmit)

        let submissions = await spy.drafts
        XCTAssertEqual(submissions.count, 2)
    }

    func testStartOverClearsEverything() async {
        let spy = VP3SubmitSpy()
        let viewModel = TrialEnrollmentViewModel { draft in
            try await spy.submit(draft)
        }

        viewModel.draft = validDraft()
        await viewModel.submit()
        viewModel.startOver()

        XCTAssertEqual(viewModel.draft, TrialEnrollmentDraft())
        XCTAssertFalse(viewModel.didSubmit)
        XCTAssertFalse(viewModel.showValidation)
        XCTAssertNil(viewModel.submissionError)
    }

    func testEmailValidationRejectsCommonBadInput() {
        let bad = ["", "a", "a@", "@b.com", "a@b", "a@.com", "a@b."]
        for email in bad {
            let draft = TrialEnrollmentDraft(fullName: "Ada", email: email, age: "30")
            XCTAssertNotNil(
                TrialEnrollmentValidation(draft: draft).emailError,
                "\(email) should be rejected"
            )
        }

        let good = TrialEnrollmentDraft(fullName: "Ada", email: "ada@example.com", age: "30")
        XCTAssertNil(TrialEnrollmentValidation(draft: good).emailError)
    }
}
