import SwiftUI

// Product catalog · Final project
// Check: Star a product, filter to favorites and relaunch. Is it still there?
// Bonus: Cache image responses for offline use.
struct SLRealWorldExamplePractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var query = ""

    @State private var favoritesOnly = false
    let service = SLService()

    var body: some View {
        // TODO 1: Search, filter and sort the full catalog before paging.
        // TODO 2: Group results, load images and open product details.
        // TODO 3: Persist favorites and handle retry, refresh and cancellation.
        List {
            Section("Your challenge") {
                Text("Search, filter and sort the full catalog before paging.")
                Text("Group results, load images and open product details.")
                Text("Persist favorites and handle retry, refresh and cancellation.")
            }
            TextField("Search catalog", text: $query)
            Toggle("Favorites only", isOn: $favoritesOnly)
            Section("Starter data") {
                ForEach(products) { product in
                    LabeledContent(product.name, value: product.cost)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLRealWorldExamplePractice() }
}
