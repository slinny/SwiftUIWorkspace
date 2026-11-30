//
//  09_StateOwnershipSolution.swift
//  ApplePrep / 03-SwiftUIUIKit / Solutions
//
//  `@StateObject` creates and owns the object once per view identity.
//  `@ObservedObject` is for an object somebody else owns and passes in.
//
//  The decision table:
//  • @State        — value type owned by this view.
//  • @StateObject  — reference type owned by this view (iOS 14+).
//  • @ObservedObject — reference type owned elsewhere, injected.
//  • @EnvironmentObject — owned further up, injected through the environment.
//  • @Binding      — a reference to somebody else's @State.
//
//  The cache below exists so the drill is unit-testable: `model(for:)` is the
//  ownership decision in function form, returning the same instance per screen.
//

import SwiftUI

@MainActor
enum AP09StateOwnershipSolution {
    private static var models: [String: AP09CounterModel] = [:]

    static func model(for screen: String) -> AP09CounterModel {
        if let existing = models[screen] { return existing }
        let model = AP09CounterModel()
        models[screen] = model
        return model
    }
}

struct AP09CounterSolutionView: View {
    // Owned once for the lifetime of this view identity.
    @StateObject private var model = AP09CounterModel()
    @State private var showDetail = false

    var body: some View {
        VStack(spacing: 16) {
            Text("count: \(model.count)")
                .font(.title2.monospacedDigit())

            Button("+1") { model.count += 1 }

            Toggle("Force a re-render", isOn: $showDetail)
        }
        .padding()
    }
}

#Preview("09 State ownership — solution") {
    AP09CounterSolutionView()
}
