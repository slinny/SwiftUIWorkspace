import SwiftUI

// Pagination · Advanced
// Check: Refresh mid-request and retry a failure. Are IDs still unique?
// Bonus: Try a data source returning overlapping pages.
struct SLPaginationPractice: View {
    @State private var products: [SLProduct] = []
    let service = SLService()

    @State private var offset = 0

    var body: some View {
        // TODO 1: Fetch 20 items and prefetch near the end.
        // TODO 2: Guard duplicate requests and stop at the last page.
        // TODO 3: Refresh safely and retry a failed page.
        List {
            Section("Your challenge") {
                Text("Fetch 20 items and prefetch near the end.")
                Text("Guard duplicate requests and stop at the last page.")
                Text("Refresh safely and retry a failed page.")
            }
            LabeledContent("Next offset", value: String(offset))
            Section("Starter data") {
                if products.isEmpty {
                    Text("Connect SLService.page to populate these rows.").foregroundStyle(
                        .secondary)
                }
                ForEach(products) { product in
                    Text(product.name)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLPaginationPractice() }
}
