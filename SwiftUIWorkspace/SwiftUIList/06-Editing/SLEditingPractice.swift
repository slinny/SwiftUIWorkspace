import SwiftUI

// Editing and swipe actions · Interactions
// Check: Cancel a deletion after reordering. Which item should stay?
// Bonus: Add undo for the last deletion.
struct SLEditingPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample

    var body: some View {
        // TODO 1: Insert a new product with a unique ID.
        // TODO 2: Support dragging and confirmed deletion.
        // TODO 3: Add a leading favorite action.
        List {
            Section("Your challenge") {
                Text("Insert a new product with a unique ID.")
                Text("Support dragging and confirmed deletion.")
                Text("Add a leading favorite action.")
            }
            Button("Shuffle to test identity") { products.shuffle() }
            Section("Starter data") {
                ForEach(products) { product in
                    Label(product.name, systemImage: product.favorite ? "star.fill" : "star")
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLEditingPractice() }
}
