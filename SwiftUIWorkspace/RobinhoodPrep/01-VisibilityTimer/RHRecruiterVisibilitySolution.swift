import SwiftUI

@available(iOS 18, *)
struct RHRecruiterVisibilitySolution: View {
    @State private var saved: [Int: Duration] = [:]
    @State private var started: [Int: ContinuousClock.Instant] = [:]

    var body: some View {
        List(0..<100, id: \.self) { id in
            TimelineView(.periodic(from: .now, by: 0.1)) { _ in
                let current = started[id]?.duration(to: .now) ?? .zero
                let elapsed = saved[id, default: .zero] + current
                // Keep fractional tenths across scrolls. Only truncate for display.
                let tenths = elapsed / Duration.milliseconds(100)
                Text(String(format: "%.1f", tenths.rounded(.down) / 10))
                    .monospacedDigit()
            }
            .onScrollVisibilityChange(threshold: 0.01) { visible in
                if visible {
                    started[id] = started[id] ?? .now
                } else if let start = started.removeValue(forKey: id) {
                    saved[id, default: .zero] += start.duration(to: .now)
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

#Preview("Recruiter · Part 1") {
    if #available(iOS 18, *) {
        RHRecruiterVisibilitySolution()
    } else {
        Text("Select an iOS 18 or newer simulator.")
    }
}
