import SwiftUI

struct RHRecruiterVisibilityBasicSolution: View {
    @State private var tenths = Array(repeating: 0, count: 100)
    @State private var visible = Set<Int>()

    var body: some View {
        List(tenths.indices, id: \.self) { id in
            Text(String(format: "%.1f", Double(tenths[id]) / 10))
                .monospacedDigit()
                // First pass: assume an appeared row is visible.
                .onAppear { visible.insert(id) }
                .onDisappear { visible.remove(id) }
        }
        .listStyle(.insetGrouped)
        .task {
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }

                for id in visible {
                    tenths[id] += 1
                }
            }
        }
    }
}

#Preview("Part 1 · Basic row lifecycle") {
    RHRecruiterVisibilityBasicSolution()
}
