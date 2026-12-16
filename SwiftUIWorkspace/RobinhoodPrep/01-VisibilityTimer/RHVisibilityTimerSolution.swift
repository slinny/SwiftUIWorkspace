import SwiftUI

@available(iOS 18, *)
struct RHVisibilityTimerSolution: View {
    // The list owns elapsed time so recycling a row cannot reset it.
    @State private var totals: [Int: Duration] = [:]
    @State private var starts: [Int: ContinuousClock.Instant] = [:]

    var body: some View {
        List(1...100, id: \.self) { id in
            LabeledContent("Row \(id)") {
                TimelineView(.periodic(from: .now, by: 0.25)) { _ in
                    let running = starts[id]?.duration(to: .now) ?? .zero
                    Text((totals[id, default: .zero] + running).formatted(.time(pattern: .minuteSecond)))
                        .monospacedDigit()
                }
            }
            .onScrollVisibilityChange(threshold: 0.5) { visible in
                if visible {
                    starts[id] = starts[id] ?? .now
                } else if let start = starts.removeValue(forKey: id) {
                    totals[id, default: .zero] += start.duration(to: .now)
                }
            }
        }
    }
}

#Preview("Visible rows") {
    if #available(iOS 18, *) { RHVisibilityTimerSolution() }
    else { Text("Select an iOS 18 or newer simulator.") }
}
