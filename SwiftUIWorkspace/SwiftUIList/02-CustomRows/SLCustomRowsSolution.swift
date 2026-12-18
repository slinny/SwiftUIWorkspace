import SwiftUI

// A row accepts one value. Let the parent decide list-specific decoration.
struct SLCustomRowsSolution: View {
    var body: some View {
        List(SLProduct.sample) { product in
            Row(product: product)
                // 3. Keep list decoration outside the reusable content.
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                .listRowBackground(Color.indigo.opacity(0.06))
                .listRowSeparatorTint(.indigo)
        }
    }
    // 1. No mutable state needed for a read-only row.
    private struct Row: View {
        let product: SLProduct
        var body: some View {
            // 2. Use semantic fonts to support text scaling.
            HStack {
                Image(systemName: product.symbol).frame(width: 32).foregroundStyle(.indigo)
                VStack(alignment: .leading) {
                    Text(product.name).font(.headline)
                    Text(product.category).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Text(product.cost).monospacedDigit()
            }
        }
    }
}

#Preview { NavigationStack { SLCustomRowsSolution() } }
