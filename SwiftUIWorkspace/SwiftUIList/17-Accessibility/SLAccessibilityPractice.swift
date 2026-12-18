import SwiftUI

// Accessible rows · Engineering
// Check: Use VoiceOver and the largest text size. Can you hear the price and status?
// Bonus: Test increased contrast.
struct SLAccessibilityPractice: View {
    @State private var products: [SLProduct] = SLProduct.sample
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        // TODO 1: Adapt layout to Dynamic Type.
        // TODO 2: Provide a spoken label, value and favorite action.
        // TODO 3: Keep the action usable without a swipe.
        List {
            Section("Your challenge") {
                Text("Adapt layout to Dynamic Type.")
                Text("Provide a spoken label, value and favorite action.")
                Text("Keep the action usable without a swipe.")
            }
            Text(size.isAccessibilitySize ? "Accessibility size" : "Standard size")
            Section("Starter data") {
                ForEach(products) { product in
                    HStack {
                        Image(systemName: "star")
                        Text(product.name)
                        Text(product.cost)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack { SLAccessibilityPractice() }
}
