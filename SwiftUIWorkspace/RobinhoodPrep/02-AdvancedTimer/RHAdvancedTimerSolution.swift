import SwiftUI

@Observable
final class RHStopwatch {
    private var accumulated = Duration.zero
    private var start: ContinuousClock.Instant?
    private(set) var paused = false
    var running: Bool { start != nil }

    func elapsed(at now: ContinuousClock.Instant) -> Duration {
        accumulated + (start?.duration(to: now) ?? .zero)
    }

    // Visibility, scene activity and manual pause are independent conditions.
    func update(active: Bool, toggle: Bool = false, now: ContinuousClock.Instant = .now) {
        if toggle { paused.toggle() }
        if active && !paused {
            start = start ?? now
        } else {
            accumulated = elapsed(at: now)
            start = nil
        }
    }
}

@available(iOS 18, *)
struct RHAdvancedTimerSolution: View {
    @Environment(\.scenePhase) private var phase
    @State private var clocks = (0..<100).map { _ in RHStopwatch() }
    @State private var visible: Set<Int> = []

    var body: some View {
        List(clocks.indices, id: \.self) { id in
            let clock = clocks[id]
            Button {
                clock.update(active: phase == .active && visible.contains(id), toggle: true)
            } label: {
                TimelineView(.periodic(from: .now, by: 0.5)) { tick in
                    let blink = Int(tick.date.timeIntervalSinceReferenceDate * 2).isMultiple(of: 2)
                    HStack {
                        Circle().fill(clock.running ? Color.green : .gray)
                            .frame(width: 10, height: 10)
                            .opacity(clock.running && blink ? 0.25 : 1)
                            .animation(.easeInOut(duration: 0.25), value: blink)
                        Text("Row \(id + 1)")
                        Spacer()
                        Text(clock.elapsed(at: .now).formatted(.time(pattern: .minuteSecond)))
                            .monospacedDigit()
                        Image(systemName: clock.paused ? "play.fill" : "pause.fill")
                    }
                }
            }
            .onScrollVisibilityChange(threshold: 0.5) { shown in
                if shown { visible.insert(id) } else { visible.remove(id) }
                clock.update(active: shown && phase == .active)
            }
        }
        .onChange(of: phase) {
            for id in visible { clocks[id].update(active: phase == .active) }
        }
    }
}

#Preview("Tap a timer") {
    if #available(iOS 18, *) {
        // A standalone preview can launch without an active app scene.
        RHAdvancedTimerSolution().environment(\.scenePhase, .active)
    }
    else { Text("Select an iOS 18 or newer simulator.") }
}
