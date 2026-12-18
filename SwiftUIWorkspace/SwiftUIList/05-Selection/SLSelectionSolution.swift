import SwiftUI

// Use the same ID type as the row tag. Keep the edit mode and selection consistent.
struct SLSelectionSolution: View {
    @State private var selected: Set<Int> = []
    @State private var editing = false
    // 1. Adapt the set to a single optional ID outside edit mode.
    private var single: Binding<Int?> {
        Binding(get: { selected.first }, set: { selected = $0.map { [$0] } ?? [] })
    }
    var body: some View {
        VStack {
            HStack {
                Button(editing ? "Done" : "Edit") {
                    editing.toggle()
                    if !editing && selected.count > 1 { selected.removeAll() }
                }
                Spacer()
                // 3. Report the same state that drives highlighting.
                Text("\(selected.count) selected")
                Button("Clear") { selected.removeAll() }
            }.padding(.horizontal)
            if editing {
                // 2. Explicit edit mode exposes multiple checkmarks.
                List(SLProduct.sample, selection: $selected) { Text($0.name) }
                    .environment(\.editMode, .constant(.active))
            } else {
                List(SLProduct.sample, selection: single) { Text($0.name) }
            }
        }
    }
}

#Preview { NavigationStack { SLSelectionSolution() } }
