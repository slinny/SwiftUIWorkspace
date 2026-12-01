//
//  20_BuildAScreenPractice.swift
//  ApplePrep / 08-PracticalRounds
//
//  WHY THIS DRILL
//  "Build a screen from scratch in about 30 minutes" is the most common
//  practical iOS round, and the one prep sets skip because it is not a puzzle.
//  Practise it on a timer, with the canvas closed for the first ten minutes.
//
//  BRIEF (30 minutes, no network)
//  Build a jobs list for a recruiting app.
//  • Each row: title, company, location, and a "new" badge when posted today.
//  • Tap a row to push a detail screen with the full description.
//  • Loading state, empty state, and a pull-to-refresh that reloads one page.
//  • The list must keep row identity stable when it refreshes.
//
//  GRADED
//  Structure and naming, the states you remembered, and whether the list
//  survives a refresh. Not pixel polish.
//
//  This file is the empty scaffold. Write in it, then compare with
//  Solutions/20_BuildAScreenSolution.swift.
//
//  Unlike the other practice files, this brief has no erroneous starter code,
//  so there is no `/* starter code with error */` block to uncomment.
//

import SwiftUI

struct AP20Job: Identifiable, Hashable {
    let id: String
    let title: String
    let company: String
    let location: String
    let description: String
    let postedToday: Bool
}

enum AP20SampleData {
    static let jobs: [AP20Job] = [
        AP20Job(
            id: "1",
            title: "iOS Engineer, Wallet",
            company: "Apple",
            location: "Cupertino",
            description: "Build the pass and payment surfaces used by millions.",
            postedToday: true
        ),
        AP20Job(
            id: "2",
            title: "Senior iOS Engineer, Games",
            company: "Apple",
            location: "Cupertino",
            description: "Work on the frameworks game developers build against.",
            postedToday: false
        )
    ]
}

struct AP20JobsPracticeView: View {
    // TODO: loading state, list, detail navigation, refresh, empty state.
    var body: some View {
        Text("TODO: build the jobs list")
            .foregroundStyle(.secondary)
    }
}

#Preview("20 Build a screen — practice") {
    NavigationStack { AP20JobsPracticeView() }
}
