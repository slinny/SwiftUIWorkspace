//
//  02_ARCDemoView.swift
//  VerilyPrep3
//
//  Runs the leak probes. The results are deterministic: the leaky variants
//  report "leaked", the fixed variants report "deallocated".
//

import SwiftUI

struct VP3ARCDemoView: View {
    @State private var lines: [String] = []

    var body: some View {
        List {
            Section("Decision table") {
                ForEach(VP3ARCDrills.decisionTable, id: \.situation) { row in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(row.situation)
                            .font(.subheadline.weight(.semibold))
                        Text(row.capture)
                            .font(.caption.monospaced())
                            .foregroundStyle(.tint)
                        Text(row.why)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }

            Section("Run the probes") {
                Button("Check all four") {
                    run()
                }

                ForEach(lines, id: \.self) { line in
                    Text(line)
                        .font(.caption.monospaced())
                }
            }
        }
        .navigationTitle("ARC & memory")
    }

    private func run() {
        lines = [
            "closure, strong self: \(VP3ARCDrills.closureLeaks() ? "leaked (expected)" : "deallocated")",
            "closure, weak self: \(VP3ARCDrills.closureIsFixed() ? "deallocated (expected)" : "leaked")",
            "weak delegate: \(VP3ARCDrills.weakDelegateDeallocates() ? "deallocated (expected)" : "leaked")",
            "timer, weak self: \(VP3ARCDrills.timerWithWeakSelfDeallocates() ? "deallocated (expected)" : "leaked")"
        ]
    }
}

#Preview("ARC drills") {
    NavigationStack {
        VP3ARCDemoView()
    }
}
