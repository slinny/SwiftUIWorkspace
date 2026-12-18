import SwiftUI

// ForEach can share a List with a fixed row. Keep identity independent of display text.
struct SLBasicsSolution: View {
    @State private var plain = false
    let products = SLProduct.make(6)
    var body: some View {
        // 3. Apply the style to the entire list.
        if plain { rows.listStyle(.plain) } else { rows.listStyle(.insetGrouped) }
    }
    private var rows: some View {
        List {
            // 1. Fixed controls can live beside generated rows.
            Toggle("Plain style · \(products.count) products", isOn: $plain)
            // 2. Identifiable supplies the key.
            ForEach(products) { Text($0.name) }
        }
    }
}

#Preview { NavigationStack { SLBasicsSolution() } }
