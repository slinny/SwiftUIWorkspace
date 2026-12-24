import SwiftUI

@available(iOS 18, *)
struct RHTimerPractice: View {
    @State private var time = Array(repeating: 0, count: 100)
    @State private var visible = Set<Int>()
    @State private var stopped = Set<Int>()
    @State private var tick = 0
    
    var body: some View {
        List(time.indices, id: \.self) { id in
            Button {
                if stopped.contains(id) {
                    stopped.remove(id)
                } else {
                    stopped.insert(id)
                }
            } label: {
                HStack {
                    Circle()
                        .frame(width: 10, height: 10)
                        .foregroundStyle(.red)
                        .opacity(
                            stopped.contains(id) || tick % 10 < 5 ? 0.0 : 1.0
                        )
                    Text(String(format: "%.1f", Double(time[id])/Double(10)))
                        .monospacedDigit()
                        .foregroundStyle(
                            stopped.contains(id) ? .gray: .black
                        )
                }
            }
//            .onScrollVisibilityChange(threshold: 0.01) { shown in
//                if shown {
//                    visible.insert(id)
//                } else {
//                    visible.remove(id)
//                }
//            }
            .onAppear {
                visible.insert(id)
            }
            .onDisappear {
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
                
                tick += 1
                
                for id in visible {
                    if !stopped.contains(id) {
                        time[id] += 1
                    }
                }
            }
        }
    }
}

#Preview {
    if #available(iOS 18, *) {
        RHTimerPractice()
    } else {
        // Fallback on earlier versions
    }
}
