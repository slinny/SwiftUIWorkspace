import SwiftUI

// Testing a list · Engineering
// Check: Search for the second item and remove it. Does the first survive?
// Bonus: Add a UI test for the retry button.
struct SLTestingPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    var load: () async throws -> [SLProduct] = { SLProduct.sample }

    @State private var query = ""

    var body: some View {
        // TODO 1: Inject a mock product loader.
        // TODO 2: Delete a filtered result by ID.
        // TODO 3: Verify success, empty and failure outcomes.
        List {
            Section("Your challenge") {
                Text("Inject a mock product loader.")
                Text("Delete a filtered result by ID.")
                Text("Verify success, empty and failure outcomes.")
            }
            TextField("Filter fixture", text: $query)
            Section("Starter data") {
                ForEach(products) { product in
                    Text(product.name)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLTestingPractice() }
}
