//
//  03_ConcurrencyDemoView.swift
//  VerilyPrep3
//
//  Runs the safe drills and renders the answers. The deadlock cases are listed
//  but deliberately not executed — running them hangs the app.
//

import SwiftUI

struct VP3ConcurrencyDemoView: View {
    @State private var results: [String] = []
    @State private var isRunning = false

    var body: some View {
        List {
            Section("Drills") {
                ForEach(VP3DispatchDrills.Deadlock.allCases) { deadlock in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(deadlock.title)
                            .font(.subheadline.weight(.semibold))
                        Text(deadlock.explanation)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Fix: \(deadlock.fix)")
                            .font(.caption)
                            .foregroundStyle(.tint)
                    }
                    .padding(.vertical, 4)
                }
            }

            Section("QoS") {
                ForEach(
                    [
                        DispatchQoS.QoSClass.userInteractive,
                        .userInitiated,
                        .utility,
                        .background,
                        .default
                    ],
                    id: \.self
                ) { qos in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(describing: qos))
                            .font(.caption.monospaced())
                        Text(VP3DispatchDrills.qosExplanation(qos))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Shared-state choices") {
                ForEach(VP3ConcurrencyChoice.guidance, id: \.title) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                        Text(item.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Run") {
                Button(isRunning ? "Running…" : "Run the safe drills") {
                    run()
                }
                .disabled(isRunning)

                ForEach(results, id: \.self) { line in
                    Text(line)
                        .font(.caption.monospaced())
                }
            }
        }
        .navigationTitle("GCD & concurrency")
    }

    private func run() {
        isRunning = true
        results = []

        let serial = VP3DispatchDrills.serialOrdering()
        let concurrent = VP3DispatchDrills.concurrentCompletionOrder()
        let sum = VP3DispatchDrills.parallelSum(Array(0...9_999))

        let cache = VP3ReadWriteCache<String, Int>()
        cache.setMany(["a": 1, "b": 2])
        cache.setSynchronously(3, for: "c")

        let lockCounter = VP3LockedCounter()
        for _ in 0..<100 { lockCounter.incrementSafely() }

        results = [
            "serial order: \(serial)",
            "concurrent completion order: \(concurrent)",
            "parallelSum(0...9999): \(sum) (expected 49995000)",
            "barrier cache snapshot: \(cache.snapshot())",
            "NSLock counter: \(lockCounter.value)"
        ]

        isRunning = false
    }
}

#Preview("GCD drills") {
    NavigationStack {
        VP3ConcurrencyDemoView()
    }
}
