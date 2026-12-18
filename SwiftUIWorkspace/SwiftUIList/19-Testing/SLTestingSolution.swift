import SwiftUI

// Build deterministic fixtures and assert observable results. An index from filtered rows can target the wrong original product.
// 1. Inject the boundary so tests control timing and outcomes.
@MainActor @Observable
final class SLTestModel {
    private(set) var products: [SLProduct] = []
    private(set) var failed = false
    var query = ""
    var visible: [SLProduct] {
        products.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) }
    }
    // 2. Translate offsets before mutating the source.
    func delete(_ offsets: IndexSet) {
        let rows = visible
        let ids = Set(offsets.map { rows[$0].id })
        products.removeAll { ids.contains($0.id) }
    }
    func reload(using load: () async throws -> [SLProduct]) async {
        do {
            let result = try await load()
            try Task.checkCancellation()
            products = result
            failed = false
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }
}

struct SLTestingSolution: View {
    @State private var model = SLTestModel()
    @State private var fixture = SLResponse.success
    var body: some View {
        @Bindable var state = model
        List {
            // 3. Reproduce the same scenarios as SwiftUIListTests.
            Picker("Fixture", selection: $fixture) {
                ForEach(SLResponse.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
            }.pickerStyle(.segmented)
            if model.failed {
                Button("Retry") { fixture = .success }.accessibilityIdentifier("list.retry")
            } else if model.visible.isEmpty {
                Text("No matches")
            } else {
                ForEach(model.visible) { Text($0.name).accessibilityIdentifier("product.\($0.id)") }
                    .onDelete(perform: model.delete)
            }
        }
        .searchable(text: $state.query)
        .task(id: fixture) {
            await model.reload {
                switch fixture {
                case .success: return SLProduct.sample
                case .empty: return []
                case .failure: throw URLError(.timedOut)
                }
            }
        }
    }
}

#Preview { NavigationStack { SLTestingSolution() } }
