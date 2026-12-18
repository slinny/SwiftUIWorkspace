import SwiftUI

struct RHRecruiterTimerBasicSolution: View {
    @State private var tenths = Array(repeating: 0, count: 100)
    @State private var visible = Set<Int>()
    @State private var paused = Set<Int>()
    @State private var tick = 0

    var body: some View {
        List(tenths.indices, id: \.self) { id in
            let isPaused = paused.contains(id)
            Button {
                togglePause(id)
            } label: {
                HStack {
                    Circle()
                        .fill(.red)
                        .frame(width: 10, height: 10)
                        .opacity(!isPaused && tick % 10 < 5 ? 1 : 0)
                        .accessibilityHidden(true)
                    Text(String(format: "%.1f", Double(tenths[id]) / 10))
                        .monospacedDigit()
                        .foregroundStyle(isPaused ? Color.gray : .primary)
                }
            }
            .accessibilityHint(isPaused ? "Resume counting" : "Pause counting")
            .onAppear { visible.insert(id) }
            .onDisappear { visible.remove(id) }
        }
        .listStyle(.insetGrouped)
        .task {
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) }
                catch { return }

                // All dots share a blink cycle, even as rows scroll offscreen.
                tick += 1
                for id in visible where !paused.contains(id) {
                    tenths[id] += 1
                }
            }
        }
    }

    private func togglePause(_ id: Int) {
        if paused.contains(id) { paused.remove(id) }
        else { paused.insert(id) }
    }
}

#Preview("Part 2 · Basic pause and blink") {
    RHRecruiterTimerBasicSolution()
}
