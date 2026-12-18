import SwiftUI

// Animate the mutation so the list can match old and new IDs.
struct SLAnimationsSolution: View {
    @State private var products = SLProduct.sample
    @State private var next = 13
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        List {
            // 1. Give inserted products fresh, persistent IDs.
            Button("Insert") {
                change {
                    products.insert(
                        SLProduct(
                            id: next, name: "Draft \(next)", category: "Office", symbol: "book",
                            price: 4), at: 0)
                    next += 1
                }
            }
            // 2. Move the existing value without changing its ID.
            Button("Last to first") {
                change { if let last = products.popLast() { products.insert(last, at: 0) } }
            }.disabled(products.count < 2)
            ForEach(products) { Text($0.name) }
                .onDelete { offsets in change { products.remove(atOffsets: offsets) } }
        }
    }
    // 3. Respect system motion settings.
    private func change(_ action: () -> Void) {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.45)) { action() }
    }
}

#Preview { NavigationStack { SLAnimationsSolution() } }
