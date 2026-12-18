import SwiftUI

private struct TimerRow: Identifiable {
    let id: Int
    var tenths = 0
    var isPaused = false
}

@MainActor
@Observable
private final class TimerViewModel {
    // The list has a fixed order, so each ID is also its array index.
    private(set) var rows = (0..<100).map { TimerRow(id: $0) }
    private var visible = Set<Int>()
    private var ticks = 0

    var blinkOn: Bool { ticks % 10 < 5 }

    func appear(_ id: Int) { visible.insert(id) }
    func disappear(_ id: Int) { visible.remove(id) }

    func togglePause(_ id: Int) {
        rows[id].isPaused.toggle()
    }

    func tick() {
        // Keep the blink cycle running even when rows are offscreen.
        ticks += 1
        for id in visible where !rows[id].isPaused {
            rows[id].tenths += 1
        }
    }
}

struct RHRecruiterTimerMVVMSolution: View {
    @State private var model = TimerViewModel()

    var body: some View {
        List(model.rows) { row in
            Button {
                model.togglePause(row.id)
            } label: {
                HStack {
                    Circle()
                        .fill(.red)
                        .frame(width: 10, height: 10)
                        .opacity(!row.isPaused && model.blinkOn ? 1 : 0)
                        .accessibilityHidden(true)

                    Text(String(format: "%.1f", Double(row.tenths) / 10))
                        .monospacedDigit()
                        .foregroundStyle(row.isPaused ? Color.gray : .primary)
                }
            }
            .accessibilityHint(row.isPaused ? "Resume counting" : "Pause counting")
            .onAppear { model.appear(row.id) }
            .onDisappear { model.disappear(row.id) }
        }
        .listStyle(.insetGrouped)
        .task {
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) }
                catch { return }
                model.tick()
            }
        }
    }
}

#Preview("45-minute timer · MVVM") {
    RHRecruiterTimerMVVMSolution()
}
