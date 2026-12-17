import SwiftUI

@available(iOS 18, *)
struct RHRecruiterTimerSolution: View {
    @State var tenths = Array(repeating: 0, count: 100)
    @State var paused = Set<Int>()
    @State var visible = Set<Int>()
    @State var tick = 0

    var body: some View {
        List(tenths.indices, id: \.self) { id in
            let isPaused = paused.contains(id)
            Button {
                if isPaused { paused.remove(id) }
                else { paused.insert(id) }
            } label: {
                HStack {
                    Circle()
                        .fill(.red)
                        .frame(width: 10, height: 10)
                        .opacity(!isPaused && tick % 10 < 5 ? 1 : 0)
                    Text(String(format: "%.1f", Double(tenths[id]) / 10))
                        .monospacedDigit()
                        .foregroundStyle(isPaused ? Color.gray : .primary)
                }
            }
            .accessibilityHint(isPaused ? "Resume counting" : "Pause counting")
            .onScrollVisibilityChange(threshold: 0.01) { shown in
                if shown { visible.insert(id) }
                else { visible.remove(id) }
            }
        }
        .listStyle(.insetGrouped)
        .task {
            // One clock drives every dot, even when its number is offscreen.
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) }
                catch { return }
                tick += 1
                for id in visible where !paused.contains(id) {
                    tenths[id] += 1
                }
            }
        }
    }
}

#Preview("Recruiter · Part 2 + bonus") {
    if #available(iOS 18, *) {
        let sample = [264, 561, 566, 568, 575, 580, 270, 583, 613, 622, 625, 627, 636, 638, 637]
        RHRecruiterTimerSolution(tenths: sample + Array(repeating: 0, count: 85), paused: [0, 6])
    } else {
        Text("Select an iOS 18 or newer simulator.")
    }
}
