import SwiftUI

@available(iOS 18, *)
struct RHCarouselSolution: View {
    @State private var group = 0
    @State private var page: Int? = 0
    @State private var busy = false
    @Environment(\.scenePhase) private var scene
    private let decks = [["AAPL", "MSFT", "NVDA"], ["SPY", "QQQ"], []]

    var body: some View {
        let cards = decks[group]
        VStack(spacing: 20) {
            Picker("Collection", selection: $group) {
                Text("Stocks").tag(0)
                Text("Funds").tag(1)
                Text("Empty").tag(2)
            }.pickerStyle(.segmented)
            if cards.isEmpty {
                ContentUnavailableView("No cards", systemImage: "rectangle.stack")
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(cards.indices, id: \.self) { index in
                            VStack {
                                Text(cards[index]).font(.largeTitle.bold())
                                Text("Featured \(group == 0 ? "stock" : "fund")")
                            }
                            .foregroundStyle(.white)
                            .containerRelativeFrame(.horizontal)
                            .frame(height: 220)
                            .background([Color.indigo, .teal, .purple][index].gradient,
                                        in: RoundedRectangle(cornerRadius: 24))
                        }
                    }.scrollTargetLayout()
                }
                .frame(height: 220)
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $page)
                .onScrollPhaseChange { _, phase in busy = phase != .idle }
                .id(group)
                Text("\((page ?? 0) + 1) of \(cards.count)").monospacedDigit()
            }
        }
        .padding()
        .onChange(of: group) {
            page = 0
            busy = false
        }
        // Any interaction cancels the sleep. Idle starts a fresh three seconds.
        .task(id: [group, page ?? -1, busy ? 1 : 0, scene == .active ? 1 : 0]) {
            guard cards.count > 1, !busy, scene == .active else { return }
            do { try await Task.sleep(for: .seconds(3)) } catch { return }
            guard !Task.isCancelled, !busy, scene == .active, cards == decks[group] else { return }
            withAnimation { page = ((page ?? 0) + 1) % cards.count }
        }
    }
}

#Preview("Swipe or wait") {
    if #available(iOS 18, *) {
        // A standalone preview can launch without an active app scene.
        RHCarouselSolution().environment(\.scenePhase, .active)
    }
    else { Text("Select an iOS 18 or newer simulator.") }
}
