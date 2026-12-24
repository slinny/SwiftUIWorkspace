import SwiftUI

struct RHAdvancedTimerPractice: View {
    @State private var seconds = Array(repeating: 0, count: 100)
    @State private var running = Set<Int>()
    @State private var stopped = Set<Int>()
    @State private var tick = 0
    
    var body: some View {
        // TODO: Replace this placeholder using the checklist in README.md.
        List (seconds.indices, id: \.self) { id in
            Button {
                if stopped.contains(id) {
                    stopped.remove(id)
                    running.insert(id)
                } else {
                    stopped.insert(id)
                    running.remove(id)
                }
            } label: {
                HStack {
                    Circle()
                        .foregroundStyle(.red)
                        .frame(width: 10, height: 10)
                        .opacity (
                            !stopped.contains(id) && tick % 10 < 5 ? 1: 0
                        )
                    Text(String(format: "%.1f", Double(seconds[id])/Double(10)))
                        .monospacedDigit()
                        .foregroundStyle(
                            stopped.contains(id) ? .gray :
                                    .black)
                }
                .onAppear{
                    if !stopped.contains(id) {
                        running.insert(id)
                    }
                }
                .onDisappear{
                    running.remove(id)
                }
            }
        }
        .task {
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }
                
                tick += 1
                
                for id in running {
                    seconds[id] += 1
                }
            }
        }
    }
}

#Preview("Day 2 · Practice") {
    RHAdvancedTimerPractice()
}
