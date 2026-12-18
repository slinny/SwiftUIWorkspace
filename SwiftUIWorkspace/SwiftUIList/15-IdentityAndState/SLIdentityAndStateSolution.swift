import SwiftUI

// State belongs to a view identity. An array position can point to a different product after sorting.
struct SLIdentityAndStateSolution: View {
    @State private var products = SLProduct.sample
    @State private var broken = false
    var body: some View {
        List {
            Toggle("Broken · identify by position", isOn: $broken)
            Button("Reverse order") { products.reverse() }
            if broken {
                // 2. Intentionally wrong. The counter stays with the slot.
                ForEach(products.indices, id: \.self) { index in
                    Counter(product: products[index])
                }
            } else {
                // 3. The counter follows the product through a move.
                ForEach(products) { Counter(product: $0) }
            }
        }
    }
    // 1. Each row owns temporary UI state.
    private struct Counter: View {
        let product: SLProduct
        @State private var count = 0
        var body: some View {
            Button {
                count += 1
            } label: {
                LabeledContent(product.name, value: "\(count)")
            }
        }
    }
}

#Preview { NavigationStack { SLIdentityAndStateSolution() } }
