import SwiftUI

// The preview and showcase already supply a NavigationStack. Register destinations outside lazy rows.
struct SLNavigationSolution: View {
    let products = SLProduct.sample
    var body: some View {
        // 1. Push a value, leaving destination building to the stack.
        List(products) { product in
            NavigationLink(product.name, value: product.id)
        }
        // 2. Resolve against the latest data.
        .navigationDestination(for: Int.self) { id in
            if let item = products.first(where: { $0.id == id }) {
                SLDetail(product: item)
            } else {
                // 3. A previously valid link may become stale.
                ContentUnavailableView("Product removed", systemImage: "trash")
            }
        }
    }
}

#Preview { NavigationStack { SLNavigationSolution() } }
