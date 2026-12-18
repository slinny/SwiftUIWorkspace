import SwiftUI

// Sorting · Interactions
// Check: What happens to two products with the same price?
// Bonus: Add category as a primary key.
struct SLSortingPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var ascending = true

    var body: some View {
        // TODO 1: Sort by price, name or date.
        // TODO 2: Reverse direction without mutating the source.
        // TODO 3: Break ties consistently by ID.
        List {
            Section("Your challenge") {
                Text("Sort by price, name or date.")
                Text("Reverse direction without mutating the source.")
                Text("Break ties consistently by ID.")
            }
            Toggle("Ascending", isOn: $ascending)
            Section("Starter data") {
                ForEach(products) { product in
                    LabeledContent(product.name, value: product.cost)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLSortingPractice() }
}
