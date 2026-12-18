import SwiftUI

// Scroll and restore · Advanced
// Check: Save row 40 and reopen the lesson. Where do you land?
// Bonus: Support a deleted bookmark.
struct SLScrollBehaviorPractice: View {
    @State private var products: [SLProduct] = SLProduct.make(80)
    @State private var bookmark: Int?

    var body: some View {
        // TODO 1: Jump to the first and last rows.
        // TODO 2: Bookmark any visible product.
        // TODO 3: Restore the saved ID on demand and on return.
        List {
            Section("Your challenge") {
                Text("Jump to the first and last rows.")
                Text("Bookmark any visible product.")
                Text("Restore the saved ID on demand and on return.")
            }
            Text("Saved: \(bookmark.map(String.init) ?? "none")")
            Section("Starter data") {
                ForEach(products) { product in
                    Text("#\(product.id) · \(product.name)")
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLScrollBehaviorPractice() }
}
