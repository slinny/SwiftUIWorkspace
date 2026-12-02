//
//  01_DataRacePractice.swift
//  ApplePrep / 01-Concurrency
//
//  WHY THIS DRILL
//  "Find and fix the data race" is the single most-reported Apple iOS
//  technical round (Blind, fall 2023, Wallet/NYC senior loop; repeated by a
//  2025 recruiter account). This is the smallest version of that round.
//
//  PROMPT
//  `run()` is called from eight threads. The answer should always be
//  threads * iterations. It is not. Explain why, then fix it three ways:
//  a lock, a serial queue, and an actor. Say which one you would ship and why.
//
//  GRADED
//  Do you name the conflicting accesses, or just wrap things until it stops?
//  A fix that accidentally serialises everything is a pass, but a slow one.
//

import SwiftUI

enum AP01DataRacePractice {
    
    actor Box {
        private(set) var total = 0
        func increment() {
            total += 1
        }
    }
    
    static func run(threads: Int = 8, iterations: Int = 1_000) async -> Int {
        let box = Box()
        
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<threads {
                group.addTask {
                    for _ in 0..<iterations {
                        await box.increment()
                    }
                }
            }
        }
        return await box.total
    }
}

#Preview("01 Data race — practice") {
    // The actor-isolated run is awaited, so this shows the real total.
    @Previewable @State var total = 0
    
    Text("total: \(total)")
        .monospaced()
        .padding()
        .task {
            total = await AP01DataRacePractice.run()
        }
}

// MARK: - Live demo

/// Compares this file's implementation with the reference solution.
/// The buggy starter is kept as a comment at the bottom of this file.
struct AP01RaceDemoView: View {
    @State private var practiceTotal: Int?
    @State private var referenceTotal: Int?
    @State private var isRunning = false

    var body: some View {
        List {
            Section("Same work, two implementations") {
                LabeledContent("This file", value: practiceTotal.map(String.init) ?? "—")
                LabeledContent("Reference (locked)", value: referenceTotal.map(String.init) ?? "—")
                LabeledContent("Expected", value: "8000")
            }

            Section {
                Button(isRunning ? "Running…" : "Run both") {
                    Task { await run() }
                }
                .disabled(isRunning)

                Text("The unsynchronised starter is kept as a comment at the bottom of 01_DataRacePractice.swift. Uncomment it and swap it into `run` to watch the total fall short; the actor version above always reaches 8000.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Data race")
        .task { if referenceTotal == nil { await run() } }
    }

    @MainActor
    private func run() async {
        isRunning = true
        practiceTotal = await AP01DataRacePractice.run()
        referenceTotal = AP01DataRaceSolution.run()
        isRunning = false
    }
}

/*
enum AP01DataRacePractice {
    /* starter code with error
     
     final class Box {
     var total = 0
     }
     
     static func run(threads: Int = 8, iterations: Int = 1_000) -> Int {
     let box = Box()
     DispatchQueue.concurrentPerform(iterations: threads) { _ in
     for _ in 0..<iterations {
     box.total += 1
     }
     }
     return box.total
     }
     
     */
    
    static func run(threads: Int = 8, iterations: Int = 1_000) -> Int {
        // TODO: replace the starter code with a correct implementation.
        0
    }
}

#Preview("01 Data race — practice") {
    // Stub returns 0 until you implement `run()`.
    Text("total: \(AP01DataRacePractice.run())")
        .monospaced()
        .padding()
}
*/
