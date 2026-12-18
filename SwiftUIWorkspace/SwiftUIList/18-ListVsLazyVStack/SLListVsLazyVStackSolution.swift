import SwiftUI

// List provides editing conventions. A scroll view gives direct control over layout.
struct SLListVsLazyVStackSolution: View {
    @State private var products = SLProduct.sample
    @State private var useList = true
    var body: some View {
        VStack {
            // 1. The parent owns the data across layout switches.
            Picker("Container", selection: $useList) {
                Text("List").tag(true)
                Text("LazyVStack").tag(false)
            }.pickerStyle(.segmented).padding(.horizontal)
            if useList {
                List {
                    // 2. Native trailing swipe.
                    ForEach(products) { Label($0.name, systemImage: $0.symbol) }
                        .onDelete { products.remove(atOffsets: $0) }
                }
            } else {
                // 3. The stack needs its own affordance for deletion.
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(products) { item in
                            HStack {
                                Label(item.name, systemImage: item.symbol)
                                Spacer()
                                Button(
                                    "Delete \(item.name)", systemImage: "trash", role: .destructive
                                ) {
                                    products.removeAll { $0.id == item.id }
                                }.labelStyle(.iconOnly)
                            }.padding().background(
                                .thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }.padding()
                }
            }
        }
    }
}

#Preview { NavigationStack { SLListVsLazyVStackSolution() } }
