import SwiftUI

// Selection · Fundamentals
// Check: Select three and exit editing. What should remain?
// Bonus: Add Select All.
struct SLSelectionPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var selection: Set<Int> = []

    var body: some View {
        // TODO 1: Allow one selection in normal mode.
        // TODO 2: Allow multiple IDs while editing.
        // TODO 3: Display the count and clear selection.
        List {
            Section("Your challenge") {
                Text("Allow one selection in normal mode.")
                Text("Allow multiple IDs while editing.")
                Text("Display the count and clear selection.")
            }
            Text("Selected: \(selection.count)")
            Section("Starter data") {
                ForEach(products) { product in
                    Text(product.name)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLSelectionPractice() }
}
