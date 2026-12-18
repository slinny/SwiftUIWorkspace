import SwiftUI

// Loading and retry · Advanced
// Check: Try each response, then retry. What should happen on cancellation?
// Bonus: Keep old results visible during refresh.
struct SLAsyncLoadingPractice: View {
    @State private var products: [SLProduct] = []
    let service = SLService()

    @State private var response = SLResponse.success

    var body: some View {
        // TODO 1: Load products asynchronously.
        // TODO 2: Show progress, empty, failure and retry states.
        // TODO 3: Support refresh and cancellation.
        List {
            Section("Your challenge") {
                Text("Load products asynchronously.")
                Text("Show progress, empty, failure and retry states.")
                Text("Support refresh and cancellation.")
            }
            Picker("Response", selection: $response) {
                ForEach(SLResponse.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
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
    NavigationStack { SLAsyncLoadingPractice() }
}
