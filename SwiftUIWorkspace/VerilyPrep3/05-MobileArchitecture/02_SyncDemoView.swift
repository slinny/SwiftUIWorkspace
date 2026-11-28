//
//  02_SyncDemoView.swift
//  VerilyPrep3
//
//  Drives the sync engine: enqueue three records, fail once, drain twice, and
//  show that every record lands exactly once.
//

import SwiftUI

struct VP3SyncDemoView: View {
    @State private var lines: [String] = []
    @State private var isRunning = false

    var body: some View {
        List {
            Section("Design questions") {
                ForEach(VP3ArchitectureQuestions.prompts, id: \.self) { prompt in
                    Text(prompt)
                        .font(.caption)
                }
            }

            Section("Conflict policies") {
                ForEach(VP3ConflictResolution.allCases) { policy in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(policy.title)
                            .font(.subheadline.weight(.semibold))
                        Text(policy.explanation)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Run") {
                Button(isRunning ? "Running…" : "Sync three records") {
                    Task { await run() }
                }
                .disabled(isRunning)

                ForEach(lines, id: \.self) { line in
                    Text(line)
                        .font(.caption.monospaced())
                }
            }
        }
        .navigationTitle("Sync engine")
    }

    private func run() async {
        isRunning = true
        lines = []
        defer { isRunning = false }

        let transport = VP3InMemorySyncTransport()
        await transport.setFailuresRemaining(1)

        let engine = VP3SyncEngine(transport: transport, maxAttempts: 3)

        for index in 1...3 {
            await engine.enqueue(
                VP3SyncRecord(payload: ["field": "value-\(index)"])
            )
        }

        let queued = await engine.pendingCount
        lines.append("queued: \(queued)")

        await engine.drain()
        let stateAfterFirst = await engine.state
        let uploadedAfterFirst = await transport.uploaded.count
        lines.append("after drain 1: \(stateAfterFirst)")
        lines.append("uploaded: \(uploadedAfterFirst)")

        await engine.drain()
        let stateAfterSecond = await engine.state
        let uploaded = await transport.uploaded
        lines.append("after drain 2: \(stateAfterSecond)")
        lines.append("uploaded: \(uploaded.count)")

        let uniqueKeys = Set(uploaded.map(\.idempotencyKey))
        lines.append("unique idempotency keys: \(uniqueKeys.count)")

        let policy = VP3ConflictResolution.lastWriteWins
        lines.append("policy demo: \(policy.title) — \(policy.explanation)")
    }
}

#Preview("Sync engine") {
    NavigationStack {
        VP3SyncDemoView()
    }
}
