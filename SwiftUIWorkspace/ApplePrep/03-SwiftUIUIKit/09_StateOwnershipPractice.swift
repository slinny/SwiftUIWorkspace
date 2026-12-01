//
//  09_StateOwnershipPractice.swift
//  ApplePrep / 03-SwiftUIUIKit
//
//  WHY THIS DRILL
//  The classic SwiftUI bug: an observable model created in the view's
//  initialiser is a *new object every time the view is recreated*, so its
//  state resets. `@StateObject` owns it; `@ObservedObject` only observes it.
//
//  PROMPT
//  Tap +1 and then cause a re-render (tap the toggle). The count goes back to
//  zero. Fix the ownership, and explain the difference between the five
//  property wrappers without listing them from memory.
//
//  GRADED
//  Whether you can say who owns the lifetime of the object, not whether you
//  can recite the wrapper names.
//

import SwiftUI

final class AP09CounterModel: ObservableObject {
    @Published var count = 0
}

enum AP09StateOwnershipPractice {
    /* starter code with error

    static func model(for screen: String) -> AP09CounterModel {
        AP09CounterModel()
    }

    */

    static func model(for screen: String) -> AP09CounterModel {
        // TODO: return the same instance for the same screen.
        AP09CounterModel()
    }
}

struct AP09CounterPracticeView: View {
    /* starter code with error

    @ObservedObject var model = AP09CounterModel()
    @State private var showDetail = false

    var body: some View {
        VStack(spacing: 16) {
            Text("count: \(model.count)")
                .font(.title2.monospacedDigit())

            Button("+1") { model.count += 1 }

            Toggle("Force a re-render", isOn: $showDetail)
                .onChange(of: showDetail) { _, _ in
                    // Any state change re-evaluates `body`.
                }
        }
        .padding()
    }

    */

    var body: some View {
        // TODO: own the model with @StateObject and rebuild the screen.
        Text("TODO: fix the state ownership")
            .foregroundStyle(.secondary)
            .padding()
    }
}

#Preview("09 State ownership — practice") {
    AP09CounterPracticeView()
}
