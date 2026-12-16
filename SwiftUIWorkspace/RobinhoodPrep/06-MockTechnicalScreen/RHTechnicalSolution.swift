import SwiftUI

struct RHTechnicalSolution: View {
    private let changes = ["AAPL": 1.2, "MSFT": -2.5, "TSLA": 3.6, "NVDA": -0.7]
    @State private var pinned: Set<String> = []
    @State private var filter = "All"
    @State private var ascending = false

    private var symbols: [String] {
        changes.keys.filter { symbol in
            switch filter {
            case "Pinned": return pinned.contains(symbol)
            case "Gainers": return changes[symbol, default: 0] > 0
            default: return true
            }
        }.sorted { a, b in
            let x = changes[a, default: 0], y = changes[b, default: 0]
            if x == y { return a < b }
            return ascending ? x < y : x > y
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Show", selection: $filter) {
                    ForEach(["All", "Gainers", "Pinned"], id: \.self) { Text($0) }
                }.pickerStyle(.segmented).padding(.horizontal)
                List(symbols, id: \.self) { symbol in
                    let change = changes[symbol, default: 0]
                    HStack {
                        Text(symbol).bold()
                        Spacer()
                        Text(change / 100, format: .percent.precision(.fractionLength(1)))
                            .foregroundStyle(change < 0 ? Color.red : .green)
                        // Store pins by symbol so reordering never moves a pin.
                        Button {
                            if !pinned.insert(symbol).inserted { pinned.remove(symbol) }
                        } label: {
                            Image(systemName: pinned.contains(symbol) ? "star.fill" : "star")
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(pinned.contains(symbol) ? "Unpin \(symbol)" : "Pin \(symbol)")
                    }
                }
                .overlay {
                    if symbols.isEmpty { ContentUnavailableView("No pins yet", systemImage: "star") }
                }
            }
            .navigationTitle("Market movers")
            .toolbar {
                Button(ascending ? "Lowest first" : "Highest first") { ascending.toggle() }
            }
        }
    }
}

#Preview("Market movers") { RHTechnicalSolution() }
