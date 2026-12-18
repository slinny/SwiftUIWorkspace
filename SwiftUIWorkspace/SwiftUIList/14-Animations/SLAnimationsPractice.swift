import SwiftUI

// Animated changes · Advanced
// Check: Does an existing row keep its identity after a move?
// Bonus: Try a different spring.
struct SLAnimationsPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // TODO 1: Animate insertions and deletions.
        // TODO 2: Move the last product to the front.
        // TODO 3: Honor Reduce Motion.
        List {
            Section("Your challenge") {
                Text("Animate insertions and deletions.")
                Text("Move the last product to the front.")
                Text("Honor Reduce Motion.")
            }
            Text(reduceMotion ? "Reduce Motion is on" : "Motion enabled")
            Button("Reverse without animation") { products.reverse() }
            Section("Starter data") {
                ForEach(products) { product in
                    Text(product.name)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLAnimationsPractice() }
}
