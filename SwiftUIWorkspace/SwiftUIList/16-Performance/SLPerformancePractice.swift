import SwiftUI

// Large lists · Engineering
// Check: Profile both modes with Time Profiler. Where is the sort called?
// Bonus: Invalidate the snapshot when the sort changes.
struct SLPerformancePractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @State private var updates = 0

    var body: some View {
        // TODO 1: Prepare 10,000 products off the main actor.
        // TODO 2: Compare repeated sorting with a prepared snapshot.
        // TODO 3: Trigger unrelated updates and measure them.
        List {
            Section("Your challenge") {
                Text("Prepare 10,000 products off the main actor.")
                Text("Compare repeated sorting with a prepared snapshot.")
                Text("Trigger unrelated updates and measure them.")
            }
            Button("Trigger update · \(updates)") { updates += 1 }
            Section("Starter data") {
                ForEach(products) { product in
                    LabeledContent(product.name, value: product.cost)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLPerformancePractice() }
}
