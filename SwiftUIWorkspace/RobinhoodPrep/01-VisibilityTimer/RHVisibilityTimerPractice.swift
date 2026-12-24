import SwiftUI

struct RHVisibilityTimerPractice: View {
    @State private var seconds = Array(repeating: 0.0, count: 20)
    @State private var visible = Set<Int>()
    
    var body: some View {
        // TODO: Replace this placeholder using the checklist in README.md.
        List (seconds.indices, id: \.self) { id in
            Text(String(format: "%.1f", seconds[id]/10))
                .monospacedDigit()
                .onAppear{
                    visible.insert(id)
                }
                .onDisappear{
                    visible.remove(id)
                }
        }
        .task {
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }
                
                for id in visible {
                    seconds[id] += 1.0
                }
            }
        }
    }
}

#Preview("Day 1 · Practice") {
    RHVisibilityTimerPractice()
}
