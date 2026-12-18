import SwiftUI

// Sections · Fundamentals
// Check: What happens if a category has no items?
// Bonus: Add an alphabetical index.
struct SLSectionsPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample

    var body: some View {
        // TODO 1: Group products by category.
        // TODO 2: Sort section keys alphabetically.
        // TODO 3: Show counts in section footers.
        List {
            Section("Your challenge") {
                Text("Group products by category.")
                Text("Sort section keys alphabetically.")
                Text("Show counts in section footers.")
            }
            Text("Categories: \(Set(products.map(\.category)).count)")
            Section("Starter data") {
                ForEach(products) { product in
                    LabeledContent(product.name, value: product.category)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLSectionsPractice() }
}
