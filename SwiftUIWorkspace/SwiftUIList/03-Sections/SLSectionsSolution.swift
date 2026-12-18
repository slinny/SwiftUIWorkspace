import SwiftUI

// Dictionary iteration has no display order guarantee. Sort the keys explicitly.
struct SLSectionsSolution: View {
    // 1. The input is static, so group once.
    private static let groups = Dictionary(grouping: SLProduct.sample, by: \.category)
    var body: some View {
        // 2. Use each unique category as its own identifier.
        List(Self.groups.keys.sorted(), id: \.self) { key in
            let items = Self.groups[key, default: []]
            Section {
                ForEach(items) { Text($0.name) }
            } header: {
                Text(key)
            }  // 3. Count the rows in this section.
            footer: {
                Text("\(items.count) products")
            }
        }
    }
}

#Preview { NavigationStack { SLSectionsSolution() } }
