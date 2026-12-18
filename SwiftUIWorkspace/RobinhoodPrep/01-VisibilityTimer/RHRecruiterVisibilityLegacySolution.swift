import SwiftUI

// iOS 16+ with Xcode 16 or newer.
struct RHRecruiterVisibilityLegacySolution: View {
    @State private var tenths = Array(repeating: 0, count: 100)
    @State private var visible = Set<Int>()

    var body: some View {
        GeometryReader { viewport in
            let bounds = viewport.frame(in: .global)
            let bottom = bounds.maxY + viewport.safeAreaInsets.bottom
            List(tenths.indices, id: \.self) { id in
                Text(String(format: "%.1f", Double(tenths[id]) / 10))
                    .monospacedDigit()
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
                for id in visible {
                    tenths[id] += 1
                }
            }
        }
    }
}

#Preview("Recruiter · Part 1 · iOS 16+") {
    RHRecruiterVisibilityLegacySolution()
}
