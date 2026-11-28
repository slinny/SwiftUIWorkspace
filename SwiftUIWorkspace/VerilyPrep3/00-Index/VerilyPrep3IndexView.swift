//
//  VerilyPrep3IndexView.swift
//  VerilyPrep3
//
//  Hub for the additive practice set. Two sections:
//
//  • Runnable — things that render and can be driven in the simulator.
//  • Read — the spoken answers and design documents. Each row shows the
//    outline inline, because a markdown file is not tappable in a simulator.
//
//  VerilyPrep2 and `verify prep` are untouched; the first row links to the
//  existing index.
//

import SwiftUI

enum VP3RunnableDrill: String, CaseIterable, Identifiable {
    case prep2
    case algorithms
    case concurrency
    case networking
    case memory
    case sync
    case keychain
    case trie

    var id: String { rawValue }

    var title: String {
        switch self {
        case .prep2: "VerilyPrep2 exercises"
        case .algorithms: "Algorithm drills"
        case .concurrency: "GCD & concurrency"
        case .networking: "Networking layer"
        case .memory: "ARC & memory"
        case .sync: "Sync engine"
        case .keychain: "Keychain"
        case .trie: "Trie & anagrams"
        }
    }

    var subtitle: String {
        switch self {
        case .prep2: "The original six SwiftUI state exercises"
        case .algorithms: "The reported screens, in Swift"
        case .concurrency: "Queues, barriers, deadlocks, QoS"
        case .networking: "URLSession, Codable, errors, retry, auth"
        case .memory: "Retain cycles and weak/unowned"
        case .sync: "Offline-first queue, idempotency, conflicts"
        case .keychain: "Tokens and PHI at rest"
        case .trie: "Insert, prefix, wildcard, anagrams"
        }
    }

    var systemImage: String {
        switch self {
        case .prep2: "square.stack.3d.up"
        case .algorithms: "function"
        case .concurrency: "arrow.triangle.branch"
        case .networking: "network"
        case .memory: "memorychip"
        case .sync: "arrow.triangle.2.circlepath"
        case .keychain: "lock.shield"
        case .trie: "text.magnifyingglass"
        }
    }
}

struct VP3ReadingTopic: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let bullets: [String]
}

enum VP3ReadingCatalog {
    static let topics: [VP3ReadingTopic] = [
        VP3ReadingTopic(
            id: "gcd",
            title: "Explain GCD out loud",
            subtitle: "02-GCDAndConcurrency/03_SpokenAnswers.md",
            bullets: [
                "Queues are not threads; QoS propagates from the submitting context.",
                "Deadlocks: sync on the current queue, main.sync from main, inconsistent lock order.",
                "Serial queue vs concurrent + barrier vs NSLock vs actor.",
                "Priority inversion, and why a `Task {}` in a @MainActor type stays on main."
            ]
        ),
        VP3ReadingTopic(
            id: "arc",
            title: "weak, unowned, and ARC",
            subtitle: "04-MemoryAndARC/02_WeakUnowned.md",
            bullets: [
                "Retain cycles come from stored closures, strong delegates, timers, and Combine sinks.",
                "Use `weak` unless you can prove the lifetime; `unowned` traps, it does not nil.",
                "Find leaks with the memory graph, then read the retain path.",
                "SwiftUI trap: `.task` is cancelled on disappear; a raw `Task` is not."
            ]
        ),
        VP3ReadingTopic(
            id: "architecture",
            title: "Mobile architecture round",
            subtitle: "05-MobileArchitecture/README.md",
            bullets: [
                "Four layers: views, use cases, repositories, sync engine.",
                "Write locally first, in one transaction with the outbound queue.",
                "At-least-once delivery plus idempotency, not exactly-once.",
                "Per-field conflict policy; never blind last-write-wins for clinical data.",
                "Bounded retry with a dead-letter state; background sync is best-effort."
            ]
        ),
        VP3ReadingTopic(
            id: "security",
            title: "Security and PHI on iOS",
            subtitle: "06-Security/README.md",
            bullets: [
                "Keychain, not UserDefaults; `AfterFirstUnlockThisDeviceOnly` for tokens.",
                "No PHI in logs; use `os.Logger` with `privacy: .private`.",
                "Cover the UI when the scene is inactive — iOS snapshots the screen.",
                "ATS stays on; jailbreak detection is best-effort, authorization is server-side.",
                "Biometric gating via `SecAccessControl` with `.biometryCurrentSet`."
            ]
        ),
        VP3ReadingTopic(
            id: "networking",
            title: "The API-calls answer",
            subtitle: "03-Networking/README.md",
            bullets: [
                "Transport, decode, error taxonomy, retry, auth, cache — name each layer.",
                "One domain error type; the view never sees a URLError.",
                "Retry only idempotent requests, with jitter and Retry-After.",
                "Single-flight 401 refresh; ten 401s produce one refresh.",
                "The backend owns truth, validation, pagination, and the audit trail."
            ]
        ),
        VP3ReadingTopic(
            id: "algorithms",
            title: "How to run the algorithm drill",
            subtitle: "01-Algorithms/README.md",
            bullets: [
                "35-minute timer; read only the PROMPT block.",
                "Ask clarifying questions first — that is the evaluation.",
                "State complexity and one alternative before you finish.",
                "The reported examples sometimes do not type-check. Say so."
            ]
        )
    ]
}

struct VerilyPrep3IndexView: View {
    @State private var showingPrep2 = false

    var body: some View {
        NavigationStack {
            List {
                Section("Runnable") {
                    ForEach(VP3RunnableDrill.allCases) { drill in
                        if drill == .prep2 {
                            Button {
                                showingPrep2 = true
                            } label: {
                                rowLabel(for: drill)
                            }
                            .buttonStyle(.plain)
                        } else {
                            NavigationLink {
                                destination(for: drill)
                            } label: {
                                rowLabel(for: drill)
                            }
                        }
                    }
                }

                Section("Read") {
                    ForEach(VP3ReadingCatalog.topics) { topic in
                        NavigationLink {
                            VP3ReadingDetailView(topic: topic)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(topic.title)
                                    .font(.headline)
                                Text(topic.subtitle)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("Verily Prep 3")
            .sheet(isPresented: $showingPrep2) {
                VerilyPrepIndexView()
            }
        }
    }

    private func rowLabel(for drill: VP3RunnableDrill) -> some View {
        HStack(spacing: 12) {
            Image(systemName: drill.systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(drill.title)
                    .font(.headline)
                Text(drill.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if drill == .prep2 {
                Image(systemName: "arrow.up.forward.square")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func destination(for drill: VP3RunnableDrill) -> some View {
        switch drill {
        case .prep2:
            EmptyView()
        case .algorithms:
            VP3AlgorithmsDemoView()
        case .concurrency:
            VP3ConcurrencyDemoView()
        case .networking:
            VP3NetworkingDemoView()
        case .memory:
            VP3ARCDemoView()
        case .sync:
            VP3SyncDemoView()
        case .keychain:
            VP3KeychainDemoView()
        case .trie:
            VP3TrieDemoView()
        }
    }
}

struct VP3ReadingDetailView: View {
    let topic: VP3ReadingTopic

    var body: some View {
        List {
            Section {
                Text(topic.subtitle)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }

            Section("Say this") {
                ForEach(topic.bullets, id: \.self) { bullet in
                    Text(bullet)
                        .font(.subheadline)
                }
            }
        }
        .navigationTitle(topic.title)
    }
}

#Preview("Verily prep 3 index") {
    VerilyPrep3IndexView()
}
