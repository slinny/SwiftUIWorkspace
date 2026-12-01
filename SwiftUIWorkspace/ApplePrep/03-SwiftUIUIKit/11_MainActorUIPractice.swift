//
//  11_MainActorUIPractice.swift
//  ApplePrep / 03-SwiftUIUIKit
//
//  WHY THIS DRILL
//  "Update UI on the main thread" is table stakes, but the failure shows up as
//  a purple runtime warning or a crash under load, not a compile error —
//  unless you model the boundary the way Swift 6 does.
//
//  PROMPT
//  `update` is called after a background load. It writes straight through.
//  Make the mutation happen on the main actor without making the whole load
//  main-actor-bound. Explain what `@MainActor` actually changes.
//

import Foundation

final class AP11Label {
    var text = ""
    var updatedOnMainThread = false
}

enum AP11MainActorPractice {
    /* starter code with error

    static func update(_ label: AP11Label, to text: String) async {
        // Called from a background task; the write lands on the caller's thread.
        label.text = text
        label.updatedOnMainThread = Thread.isMainThread
    }

    */

    static func update(_ label: AP11Label, to text: String) async {
        // TODO: hop the mutation to the main actor.
    }
}
