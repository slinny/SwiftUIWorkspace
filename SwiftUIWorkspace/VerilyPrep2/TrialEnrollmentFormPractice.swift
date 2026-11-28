//
//  TrialEnrollmentFormPractice.swift
//  VerilyPrep2
//
//  Practice 4 — Clinical trial enrollment form
//  Suggested time: 25–30 minutes
//
//  PROMPT
//  A research app collects a small enrollment form: name, email, and age.
//  Build the validation and submission state. The API call can fail, and a
//  double tap must never submit twice.
//
//  REQUIREMENTS
//  1. Name must contain at least two non-whitespace characters.
//  2. Email must look like `local@domain.tld`.
//  3. Age must parse as an integer between 18 and 120.
//  4. Validation messages appear after the first submit attempt.
//  5. While submitting, the button shows progress and cannot be tapped again.
//  6. A failed request shows an error and allows another attempt.
//  7. A successful request shows a confirmation screen.
//
//  FOLLOW-UPS
//  • Why might you keep the submit button enabled and explain errors instead
//    of disabling it whenever the form is invalid?
//  • How would you test debouncing, duplicate submissions, and retry?
//  • Where would you put form validation if the backend also validates?
//  • How would you preserve the draft if the app is backgrounded?
//

import SwiftUI
import Observation
import Foundation

// MARK: - Model

struct TrialEnrollmentDraft: Equatable, Sendable {
    var fullName = ""
    var email = ""
    var age = ""
}

struct TrialEnrollmentValidation: Equatable {
    var nameError: String? = nil
    var emailError: String? = nil
    var ageError: String? = nil

    var isValid: Bool {
        nameError == nil && emailError == nil && ageError == nil
    }

    init(draft: TrialEnrollmentDraft) {
        let name = draft.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.count < 2 {
            nameError = "Enter your full name."
        }

        let email = draft.email.trimmingCharacters(in: .whitespacesAndNewlines)
        if !Self.isValidEmail(email) {
            emailError = "Enter a valid email address."
        }

        let ageText = draft.age.trimmingCharacters(in: .whitespaces)
        if let age = Int(ageText), (18...120).contains(age) {
            ageError = nil
        } else {
            ageError = "Enter an age between 18 and 120."
        }
    }

    // Intentionally simple for a live exercise. A production app would use a
    // stricter parser or let the backend be the source of truth.
    private static func isValidEmail(_ email: String) -> Bool {
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else { return false }

        let domain = parts[1]
        return !domain.isEmpty
            && domain.contains(".")
            && !domain.hasPrefix(".")
            && !domain.hasSuffix(".")
    }
}

// MARK: - View model

@MainActor
@Observable
final class TrialEnrollmentViewModel {
    var draft = TrialEnrollmentDraft()

    private(set) var isSubmitting = false
    private(set) var showValidation = false
    private(set) var submissionError: String?
    private(set) var didSubmit = false

    private let submitEnrollment: @Sendable (TrialEnrollmentDraft) async throws -> Void

    init(
        submitEnrollment: @escaping @Sendable (TrialEnrollmentDraft) async throws -> Void
    ) {
        self.submitEnrollment = submitEnrollment
    }

    var validation: TrialEnrollmentValidation {
        TrialEnrollmentValidation(draft: draft)
    }

    func submit() async {
        showValidation = true

        guard validation.isValid, !isSubmitting, !didSubmit else { return }

        submissionError = nil
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            try await submitEnrollment(draft)
            didSubmit = true
        } catch {
            submissionError = "We couldn't submit your enrollment. Please try again."
        }
    }

    func startOver() {
        draft = TrialEnrollmentDraft()
        showValidation = false
        submissionError = nil
        didSubmit = false
    }
}

// MARK: - View

struct TrialEnrollmentFormView: View {
    @State private var viewModel: TrialEnrollmentViewModel

    init(viewModel: TrialEnrollmentViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.didSubmit {
                successView
            } else {
                form
            }
        }
        .navigationTitle("Trial Enrollment")
    }

    private var form: some View {
        Form {
            Section {
                LabeledContent("Study") {
                    Text("PREVENT-2")
                }
                Text("Answer a few questions to see whether you may be eligible for this study.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Participant") {
                TextField("Full name", text: $viewModel.draft.fullName)
                    .textContentType(.name)
                fieldError(
                    viewModel.validation.nameError,
                    isVisible: viewModel.showValidation
                )

                TextField("Email", text: $viewModel.draft.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                fieldError(
                    viewModel.validation.emailError,
                    isVisible: viewModel.showValidation
                )

                TextField("Age", text: $viewModel.draft.age)
                    .keyboardType(.numberPad)
                fieldError(
                    viewModel.validation.ageError,
                    isVisible: viewModel.showValidation
                )
            }

            if let submissionError = viewModel.submissionError {
                Section {
                    Label(submissionError, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }

            Section {
                Button {
                    Task { await viewModel.submit() }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isSubmitting {
                            ProgressView()
                        } else {
                            Text("Submit Enrollment")
                        }
                        Spacer()
                    }
                }
                .disabled(viewModel.isSubmitting)
            } footer: {
                Text("Your information is shared only with the study team.")
            }
        }
    }

    private var successView: some View {
        ContentUnavailableView {
            Label("Enrollment submitted", systemImage: "checkmark.seal.fill")
        } description: {
            Text("The study team will contact you within two business days.")
        } actions: {
            Button("Start over") {
                viewModel.startOver()
            }
            .buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    private func fieldError(_ message: String?, isVisible: Bool) -> some View {
        if isVisible, let message {
            Text(message)
                .font(.caption)
                .foregroundStyle(.red)
        }
    }
}

// MARK: - Preview support

#Preview("Enrollment form") {
    NavigationStack {
        TrialEnrollmentFormView(
            viewModel: TrialEnrollmentViewModel { _ in
                try await Task.sleep(for: .milliseconds(900))
            }
        )
    }
}

#Preview("Submission fails") {
    NavigationStack {
        TrialEnrollmentFormView(
            viewModel: TrialEnrollmentViewModel { _ in
                try await Task.sleep(for: .milliseconds(600))
                throw URLError(.notConnectedToInternet)
            }
        )
    }
}
