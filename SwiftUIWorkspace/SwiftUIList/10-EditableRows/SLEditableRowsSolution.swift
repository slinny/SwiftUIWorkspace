import SwiftUI

// Bindings write through to the collection. A copied value can drift away from its source.
struct SLEditableRowsSolution: View {
    @State private var products = SLProduct.sample
    @FocusState private var focus: Int?
    var body: some View {
        List {
            // 1. Both controls write directly into the same product.
            ForEach($products) { $item in
                HStack {
                    TextField("Name", text: $item.name)
                        // 2. The keyboard follows an ID instead of a position.
                        .focused($focus, equals: item.id)
                        .onSubmit {
                            focus = products.drop(while: { $0.id != item.id }).dropFirst().first?.id
                        }
                    Toggle("Favorite", isOn: $item.favorite).labelsHidden()
                }
                // 3. Preserve the invalid draft so it can be fixed.
                if item.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Name required").foregroundStyle(.red)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focus = nil }
            }
        }
    }
}

#Preview { NavigationStack { SLEditableRowsSolution() } }
