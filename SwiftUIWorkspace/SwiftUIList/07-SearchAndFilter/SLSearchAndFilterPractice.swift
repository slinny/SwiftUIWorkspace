import SwiftUI

// Search and filter · Interactions
// Check: Type quickly and clear. Does a previous query return?
// Bonus: Highlight matching text.
struct SLSearchAndFilterPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var query = ""

    var body: some View {
        // TODO 1: Debounce text input by 300 ms.
        // TODO 2: Combine category scope with a name match.
        // TODO 3: Offer completions and an empty state.
        List {
            Section("Your challenge") {
                Text("Debounce text input by 300 ms.")
                Text("Combine category scope with a name match.")
                Text("Offer completions and an empty state.")
            }
            TextField("Test query", text: $query)
            Section("Starter data") {
                ForEach(products) { product in
                    LabeledContent(product.name, value: product.category)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLSearchAndFilterPractice() }
}
