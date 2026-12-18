import SwiftUI

// Row identity · Advanced
// Check: Increment the first counter and reverse. Which product owns the count?
// Bonus: Move counters into the model for persistence across filtering.
struct SLIdentityAndStatePractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var usePositions = false

    var body: some View {
        // TODO 1: Give each row a local counter.
        // TODO 2: Reverse the order using positional identity.
        // TODO 3: Compare with stable product identity.
        List {
            Section("Your challenge") {
                Text("Give each row a local counter.")
                Text("Reverse the order using positional identity.")
                Text("Compare with stable product identity.")
            }
            Toggle("Use positions", isOn: $usePositions)
            Button("Reverse order") { products.reverse() }
            Section("Starter data") {
                ForEach(products) { product in
                    Text("#\(product.id) · \(product.name)")
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLIdentityAndStatePractice() }
}
