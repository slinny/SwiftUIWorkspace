import SwiftUI

// Custom rows · Fundamentals
// Check: Does the price still fit with larger text?
// Bonus: Adapt the layout for accessibility sizes.
struct SLCustomRowsPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample

    private struct DraftRow: View {
        let product: SLProduct
        var body: some View { Text(product.name) }
    }

    var body: some View {
        // TODO 1: Extract a reusable product row.
        // TODO 2: Lay out a symbol, name, category and price.
        // TODO 3: Customize spacing, background and separators.
        List {
            Section("Your challenge") {
                Text("Extract a reusable product row.")
                Text("Lay out a symbol, name, category and price.")
                Text("Customize spacing, background and separators.")
            }

            Section("Starter data") {
                ForEach(products) { product in
                    DraftRow(product: product)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLCustomRowsPractice() }
}
