import SwiftUI

// Expandable groups · Interactions
// Check: Open two groups, then close one. Which stays open?
// Bonus: Add a third level using OutlineGroup.
struct SLExpandableListPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var expanded: Set<String> = []

    var body: some View {
        // TODO 1: Build a category and product hierarchy.
        // TODO 2: Expand each group independently.
        // TODO 3: Add Expand All and Collapse All.
        List {
            Section("Your challenge") {
                Text("Build a category and product hierarchy.")
                Text("Expand each group independently.")
                Text("Add Expand All and Collapse All.")
            }
            Text("Open groups: \(expanded.count)")
            Section("Starter data") {
                ForEach(products) { product in
                    Text("\(product.category) / \(product.name)")
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLExpandableListPractice() }
}
