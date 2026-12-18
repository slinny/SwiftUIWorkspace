import SwiftUI

// Inline editing · Interactions
// Check: Can you edit two names without losing the first change?
// Bonus: Add validation for duplicate names.
struct SLEditableRowsPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @FocusState private var focus: Int?

    var body: some View {
        // TODO 1: Bind a name and favorite toggle to each row.
        // TODO 2: Move keyboard focus by ID.
        // TODO 3: Dismiss the keyboard and flag blank names.
        List {
            Section("Your challenge") {
                Text("Bind a name and favorite toggle to each row.")
                Text("Move keyboard focus by ID.")
                Text("Dismiss the keyboard and flag blank names.")
            }
            Text("Focused ID: \(focus.map(String.init) ?? "none")")
            Section("Starter data") {
                ForEach(products) { product in
                    LabeledContent(product.name, value: product.favorite ? "Favorite" : "Regular")
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLEditableRowsPractice() }
}
