import SwiftUI

// List vs LazyVStack · Engineering
// Check: Delete in one mode and switch. Is the item still gone?
// Bonus: Compare memory while scrolling through 1,000 products.
struct SLListVsLazyVStackPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var useList = true

    var body: some View {
        // TODO 1: Render the same products with both containers.
        // TODO 2: Support native swipe deletion in List.
        // TODO 3: Provide a visible delete control and custom spacing in the stack.
        List {
            Section("Your challenge") {
                Text("Render the same products with both containers.")
                Text("Support native swipe deletion in List.")
                Text("Provide a visible delete control and custom spacing in the stack.")
            }
            Toggle("Use List", isOn: $useList)
            Section("Starter data") {
                ForEach(products) { product in
                    Label(product.name, systemImage: product.symbol)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLListVsLazyVStackPractice() }
}
