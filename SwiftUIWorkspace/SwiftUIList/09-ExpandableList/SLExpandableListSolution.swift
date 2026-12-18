import SwiftUI

// Store expansion by category so changing one group leaves the others alone.
struct SLExpandableListSolution: View {
    // 1. Each category owns its child rows.
    private let groups = Dictionary(grouping: SLProduct.sample, by: \.category)
    @State private var expanded: Set<String> = []
    var body: some View {
        List {
            // 3. One set also supports bulk changes.
            Button("Expand all") { expanded = Set(groups.keys) }
            Button("Collapse all") { expanded.removeAll() }
            ForEach(groups.keys.sorted(), id: \.self) { key in
                // 2. Adapt membership to the Bool needed by DisclosureGroup.
                DisclosureGroup(
                    key,
                    isExpanded: Binding(
                        get: { expanded.contains(key) },
                        set: { open in
                            if open { expanded.insert(key) } else { expanded.remove(key) }
                        })
                ) {
                    ForEach(groups[key, default: []]) { Text($0.name) }
                }
            }
        }
    }
}

#Preview { NavigationStack { SLExpandableListSolution() } }
