import SwiftUI

// Navigation · Fundamentals
// Check: Why pass a lightweight ID when data may change?
// Bonus: Add a programmatic shortcut to the last item.
struct SLNavigationPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample

    var body: some View {
        // TODO 1: Link each row to its product ID.
        // TODO 2: Resolve the ID in a destination.
        // TODO 3: Handle a missing item gracefully.
        List {
            Section("Your challenge") {
                Text("Link each row to its product ID.")
                Text("Resolve the ID in a destination.")
                Text("Handle a missing item gracefully.")
            }

            Section("Starter data") {
                ForEach(products) { product in
                    Text(product.name).foregroundStyle(.tint)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLNavigationPractice() }
}
