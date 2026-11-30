//
//  11_MainActorUISolution.swift
//  ApplePrep / 03-SwiftUIUIKit / Solutions
//
//  Hop only the mutation. `MainActor.run` is the blunt instrument; the better
//  answer in a real app is to mark the store `@MainActor` and `await` its
//  methods from the background task, so the compiler enforces the boundary
//  instead of you remembering it.
//
//  "What does @MainActor change?" — it changes the isolation domain of the
//  declaration. Callers from outside must `await`; the body runs on the main
//  actor. It is not a runtime check and it does not make a synchronous call
//  asynchronous on its own.
//

import Foundation

enum AP11MainActorSolution {
    static func update(_ label: AP11Label, to text: String) async {
        await MainActor.run {
            label.text = text
            label.updatedOnMainThread = true
        }
    }
}

/// The shape you would actually ship: isolation on the type, not the call.
@MainActor
final class AP11LabelStore {
    private(set) var text = ""

    func setText(_ value: String) {
        text = value
    }
}
