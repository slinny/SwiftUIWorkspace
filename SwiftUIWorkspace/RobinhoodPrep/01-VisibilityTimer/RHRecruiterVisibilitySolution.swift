import SwiftUI

@available(iOS 18, *)
struct RHRecruiterVisibilitySolution: View {
    @State var tenths = Array(repeating: 0, count: 100)
    @State var visible = Set<Int>()

    var body: some View {
        List(tenths.indices, id: \.self) { id in
            Text(String(format: "%.1f", Double(tenths[id]) / 10))
                .monospacedDigit()
                .onScrollVisibilityChange(threshold: 0.01) { shown in
                    if shown { visible.insert(id) }
                    else { visible.remove(id) }
                }
        }
        .listStyle(.insetGrouped)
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

#Preview("Recruiter · Part 1") {
    if #available(iOS 18, *) {
        RHRecruiterVisibilitySolution()
    } else {
        Text("Select an iOS 18 or newer simulator.")
    }
}
