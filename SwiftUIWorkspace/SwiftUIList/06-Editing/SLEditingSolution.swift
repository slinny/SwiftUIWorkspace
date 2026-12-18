import SwiftUI

// Capture IDs before asking for confirmation. Offsets describe only the current order.
struct SLEditingSolution: View {
    @State private var products = SLProduct.sample
    @State private var nextID = SLProduct.sample.count + 1
    @State private var pending: Set<Int> = []
    var body: some View {
        List {
            // 1. Never recycle an ID after deletion.
            Button("Add product", systemImage: "plus") {
                products.insert(
                    SLProduct(
                        id: nextID, name: "New \(nextID)", category: "Office", symbol: "pencil",
                        price: 5), at: 0)
                nextID += 1
            }
            ForEach($products) { $item in
                Label(item.name, systemImage: item.favorite ? "star.fill" : item.symbol)
                    // 3. Keep the default trailing delete action.
                    .swipeActions(edge: .leading) {
                        Button("Favorite", systemImage: "star") { item.favorite.toggle() }.tint(
                            .orange)
                    }
            }
            // 2. Snapshot IDs while offsets are valid.
            .onMove { products.move(fromOffsets: $0, toOffset: $1) }
            .onDelete { offsets in pending = Set(offsets.map { products[$0].id }) }
        }
        .toolbar { EditButton() }
        .confirmationDialog(
            "Delete selected products?",
            isPresented: Binding(
                get: { !pending.isEmpty }, set: { if !$0 { pending.removeAll() } }),
            presenting: pending
        ) { ids in
            Button("Delete", role: .destructive) { products.removeAll { ids.contains($0.id) } }
        }
    }
}

#Preview { NavigationStack { SLEditingSolution() } }
