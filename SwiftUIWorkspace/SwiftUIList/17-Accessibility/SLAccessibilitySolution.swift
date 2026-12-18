import SwiftUI

// A single button with a clear value can replace several ambiguous focus stops.
struct SLAccessibilitySolution: View {
    @State private var products = SLProduct.sample
    @Environment(\.dynamicTypeSize) private var size
    var body: some View {
        // 1. Stack vertically when horizontal space gets tight.
        let layout =
            size.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
        List($products) { $item in
            // 3. Double-tap activates the same button as a sighted tap.
            Button {
                item.favorite.toggle()
            } label: {
                layout {
                    Label(item.name, systemImage: item.favorite ? "star.fill" : "star")
                    Text(item.cost).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }
            // 2. Speak the status independently from the symbol.
            .accessibilityLabel("\(item.name), \(item.cost)")
            .accessibilityValue(item.favorite ? "Favorite" : "Not a favorite")
            .accessibilityHint("Toggles favorite status")
        }
    }
}
#Preview("Large text") { SLAccessibilitySolution().dynamicTypeSize(.accessibility4) }

#Preview { NavigationStack { SLAccessibilitySolution() } }
