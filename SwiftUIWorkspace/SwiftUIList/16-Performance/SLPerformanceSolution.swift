import SwiftUI

// Cache expensive derived data when inputs change. Keep row construction cheap.
struct SLPerformanceSolution: View {
    @State private var prepared: [SLProduct] = []
    @State private var slow = false
    @State private var updates = 0
    var body: some View {
        List {
            // 3. Profile these taps in both modes.
            Toggle("Repeat sort on every update", isOn: $slow)
            Button("Unrelated updates · \(updates)") { updates += 1 }
            if prepared.isEmpty { ProgressView("Preparing 10,000 rows") }
            // 2. Deliberately repeat work only in comparison mode.
            ForEach(slow ? prepared.reversed().sorted(by: Self.before) : prepared) { item in
                LabeledContent(item.name, value: item.cost)
            }
        }
        .task {
            guard prepared.isEmpty else { return }
            let rows = await Worker().prepare()
            if !Task.isCancelled { prepared = rows }
        }
    }
    nonisolated private static func before(_ a: SLProduct, _ b: SLProduct) -> Bool {
        (a.price, a.id) < (b.price, b.id)
    }
    // 1. Isolate preparation from the UI actor.
    private actor Worker {
        func prepare() -> [SLProduct] {
            SLProduct.make(10_000).sorted(by: SLPerformanceSolution.before)
        }
    }
}

#Preview { NavigationStack { SLPerformanceSolution() } }
