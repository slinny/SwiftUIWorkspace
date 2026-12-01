//
//  APIndexView.swift
//  ApplePrep / 00-Index
//
//  Hub for the set. Runnable things are tappable; the rest list their file so
//  you can jump to the practice/solution pair in the navigator.
//
//  Run it from the canvas (#Preview) or add it to the app when you want it in
//  the simulator. No launch argument is wired, so existing entry points are
//  untouched.
//

import SwiftUI

struct APIndexView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Apple iOS loops are team-set. Two independent reports describe technical rounds as finding and fixing a data race or deadlock, or extending an existing app — not LeetCode. Start with concurrency.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Section("Live") {
                    NavigationLink("01 · Data race, before and after") {
                        AP01RaceDemoView()
                    }
                    NavigationLink("09 · State ownership") {
                        AP09CounterPracticeView()
                    }
                    NavigationLink("09 · State ownership — fixed") {
                        AP09CounterSolutionView()
                    }
                    NavigationLink("10 · List identity") {
                        AP10ListPracticeView()
                    }
                    NavigationLink("20 · Jobs screen brief") {
                        AP20JobsSolutionView()
                    }
                }

                Section("Drills — practice / Solutions") {
                    ForEach(APDrill.allCases) { drill in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(drill.title)
                            Text(drill.path)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Reading") {
                    ForEach(APReading.allCases) { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                            Text(item.path)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Tests") {
                    Text("xcodebuild test -scheme SwiftUIWorkspace -destination 'platform=iOS Simulator,name=iPhone 17'")
                        .font(.caption.monospaced())
                        .textSelection(.enabled)
                }
            }
            .navigationTitle("ApplePrep")
        }
    }
}

// MARK: - Live demo

struct AP01RaceDemoView: View {
    @State private var unsafeTotal: Int?
    @State private var safeTotal: Int?
    @State private var isRunning = false

    var body: some View {
        List {
            Section("Same work, two implementations") {
                LabeledContent("Starter stub", value: unsafeTotal.map(String.init) ?? "—")
                LabeledContent("Locked", value: safeTotal.map(String.init) ?? "—")
                LabeledContent("Expected", value: "8000")
            }

            Section {
                Button(isRunning ? "Running…" : "Run both") {
                    run()
                }
                .disabled(isRunning)

                Text("The starter's unsynchronised loop is commented out, so its stub returns 0. Uncomment it in 01_DataRacePractice.swift to watch the total fall short; the locked version always reaches 8000.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Data race")
        .task { if safeTotal == nil { run() } }
    }

    private func run() {
        isRunning = true
        unsafeTotal = AP01DataRacePractice.run()
        safeTotal = AP01DataRaceSolution.run()
        isRunning = false
    }
}

// MARK: - Catalogs

enum APDrill: String, CaseIterable, Identifiable {
    case dataRace, deadlock, actorReentrancy, cancellation
    case closureCycle, strongDelegate, timerCycle, unownedCrash
    case stateOwnership, listIdentity, mainActorUI
    case typedErrors, retryBackoff, tokenRefresh
    case testableViewModel, offlineSync
    case asyncTest, flakyTest
    case launchFanOut
    case buildAScreen, fixTheBug

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dataRace: "01 · Data race"
        case .deadlock: "02 · Deadlock"
        case .actorReentrancy: "03 · Actor reentrancy"
        case .cancellation: "04 · Cancellation"
        case .closureCycle: "05 · Closure retain cycle"
        case .strongDelegate: "06 · Strong delegate"
        case .timerCycle: "07 · Timer retain cycle"
        case .unownedCrash: "08 · Unowned crash"
        case .stateOwnership: "09 · State ownership"
        case .listIdentity: "10 · List identity"
        case .mainActorUI: "11 · Main-actor UI"
        case .typedErrors: "12 · Typed errors"
        case .retryBackoff: "13 · Retry backoff"
        case .tokenRefresh: "14 · Single-flight refresh"
        case .testableViewModel: "15 · Testable view model"
        case .offlineSync: "16 · Idempotent sync"
        case .asyncTest: "17 · Async test"
        case .flakyTest: "18 · Flaky test"
        case .launchFanOut: "19 · Launch fan-out"
        case .buildAScreen: "20 · Build a screen"
        case .fixTheBug: "21 · Fix the bug"
        }
    }

    var path: String {
        switch self {
        case .dataRace: "01-Concurrency/01_DataRacePractice.swift"
        case .deadlock: "01-Concurrency/02_DeadlockPractice.swift"
        case .actorReentrancy: "01-Concurrency/03_ActorReentrancyPractice.swift"
        case .cancellation: "01-Concurrency/04_CancellationPractice.swift"
        case .closureCycle: "02-MemoryARC/05_ClosureCyclePractice.swift"
        case .strongDelegate: "02-MemoryARC/06_StrongDelegatePractice.swift"
        case .timerCycle: "02-MemoryARC/07_TimerCyclePractice.swift"
        case .unownedCrash: "02-MemoryARC/08_UnownedCrashPractice.swift"
        case .stateOwnership: "03-SwiftUIUIKit/09_StateOwnershipPractice.swift"
        case .listIdentity: "03-SwiftUIUIKit/10_ListIdentityPractice.swift"
        case .mainActorUI: "03-SwiftUIUIKit/11_MainActorUIPractice.swift"
        case .typedErrors: "04-Networking/12_TypedErrorsPractice.swift"
        case .retryBackoff: "04-Networking/13_RetryBackoffPractice.swift"
        case .tokenRefresh: "04-Networking/14_TokenRefreshPractice.swift"
        case .testableViewModel: "05-Architecture/15_TestableViewModelPractice.swift"
        case .offlineSync: "05-Architecture/16_OfflineSyncPractice.swift"
        case .asyncTest: "06-Testing/17_AsyncTestPractice.swift"
        case .flakyTest: "06-Testing/18_FlakyTestPractice.swift"
        case .launchFanOut: "07-DebuggingPerf/19_LaunchFanOutPractice.swift"
        case .buildAScreen: "08-PracticalRounds/20_BuildAScreenPractice.swift"
        case .fixTheBug: "08-PracticalRounds/21_FixTheBugPractice.swift"
        }
    }
}

enum APReading: String, CaseIterable, Identifiable {
    case roundMap, concurrency, memory, performance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .roundMap: "The round map"
        case .concurrency: "Concurrency — spoken answers"
        case .memory: "Memory and ARC — spoken answers"
        case .performance: "Performance — spoken answers"
        }
    }

    var path: String {
        switch self {
        case .roundMap: "10-Reading/01-round-map.md"
        case .concurrency: "10-Reading/02-concurrency-notes.md"
        case .memory: "10-Reading/03-memory-notes.md"
        case .performance: "10-Reading/04-performance-notes.md"
        }
    }
}

#Preview("ApplePrep index") {
    APIndexView()
}
