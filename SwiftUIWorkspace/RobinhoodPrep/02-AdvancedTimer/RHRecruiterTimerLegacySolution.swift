import SwiftUI

// iOS 16+ with Xcode 16 or newer.
struct RHRecruiterTimerLegacySolution: View {
    @State private var tenths = Array(repeating: 0, count: 100)
    @State private var visible = Set<Int>()
    @State private var paused = Set<Int>()
    @State private var tick = 0

    var body: some View {
        GeometryReader { viewport in
            let bounds = viewport.frame(in: .global)
            let bottom = bounds.maxY + viewport.safeAreaInsets.bottom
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
                            .accessibilityHidden(true)
                        Text(String(format: "%.1f", Double(tenths[id]) / 10))
                            .monospacedDigit()
                            .foregroundStyle(isPaused ? Color.gray : .primary)
                    }
                }
                .accessibilityHint(isPaused ? "Resume counting" : "Pause counting")
                // Check the row against the list bounds, even if List preloads it.
                .onGeometryChange(for: Bool.self) { row in
                    let frame = row.frame(in: .global)
                    return frame.maxY > bounds.minY && frame.minY < bottom
                } action: { shown in
                    if shown { visible.insert(id) }
                    else { visible.remove(id) }
                }
                .onDisappear { visible.remove(id) }
            }
            .listStyle(.insetGrouped)
        }
        .task {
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

#Preview("Recruiter · iOS 16+") {
    RHRecruiterTimerLegacySolution()
}
