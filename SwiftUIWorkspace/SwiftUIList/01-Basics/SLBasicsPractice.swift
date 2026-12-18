import SwiftUI

// List basics · Fundamentals
// Check: Rename two products alike. Do both still appear?
// Bonus: Add a footer with a total.
struct SLBasicsPractice: View {
    @State private var products: [SLProduct] = SLProduct.make(6)

    @State private var plain = false

    var body: some View {
        // TODO 1: Show a fixed summary above six products.
        // TODO 2: Render each name using a stable ID.
        // TODO 3: Switch between plain and grouped styles.
        List {
            Section("Your challenge") {
                Text("Show a fixed summary above six products.")
                Text("Render each name using a stable ID.")
                Text("Switch between plain and grouped styles.")
            }
            Toggle("Plain style", isOn: $plain)
            Section("Starter data") {
                Text("Replace this row with the products collection.")
            }
        }
    }
}

#Preview {
    NavigationStack { SLBasicsPractice() }
}
