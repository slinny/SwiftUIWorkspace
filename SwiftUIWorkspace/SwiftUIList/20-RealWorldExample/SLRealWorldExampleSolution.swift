import SwiftUI

// Use one source of truth for favorites. Include every filter in the request identity so old pages cannot mix with new results.
struct SLRealWorldExampleSolution: View {
    @State private var pager = SLPager()
    @State private var query = ""
    @State private var favoritesOnly = false
    @State private var byPrice = false
    @AppStorage("workbook.catalog.stars") private var stored = ""
    @State private var retry = 0
    private var favorites: Set<Int> {
        Set(stored.split(separator: ",").compactMap { Int($0) })
    }
    // 1. The request describes the whole result set, before pagination.
    private var request: SLRequest {
        SLRequest(
            query: query.trimmingCharacters(in: .whitespacesAndNewlines),
            favorites: favoritesOnly ? favorites : nil, byPrice: byPrice)
    }
    var body: some View {
        let input = request
        let groups = Dictionary(grouping: pager.products, by: \.category)
        List {
            Toggle("Favorites only", isOn: $favoritesOnly)
            Toggle("Lowest price in each category", isOn: $byPrice)
            // 2. Group only the loaded slice. Keep a single paging trigger
            // after all sections because category order differs from page order.
            ForEach(groups.keys.sorted(), id: \.self) { category in
                Section(category) {
                    ForEach(groups[category, default: []]) { product in
                        NavigationLink {
                            SLDetail(product: product)
                        } label: {
                            row(product)
                        }
                        .swipeActions {
                            Button(
                                favorites.contains(product.id) ? "Unstar" : "Star",
                                systemImage: "star"
                            ) {
                                toggle(product.id)
                            }.tint(.orange)
                        }
                        .accessibilityAction(named: "Toggle favorite") { toggle(product.id) }
                    }
                }
            }
            if input != pager.request {
                ProgressView("Updating results")
            } else if pager.failed {
                Button("Retry loading products") { retry += 1 }
            } else if pager.hasMore {
                ProgressView("Loading products")
                    .task(id: pager.products.count) {
                        if !pager.products.isEmpty { await pager.next() }
                    }
            } else if pager.products.isEmpty {
                ContentUnavailableView(
                    "No products", systemImage: "bag",
                    description: Text("Try clearing search or showing all products."))
            }
        }
        .searchable(text: $query, prompt: "Find products")
        .toolbar {
            Button("Simulate error", systemImage: "wifi.slash") {
                pager.failNext = true
                Task { await pager.reset(input) }
            }
        }
        // 3. Cancel stale searches and guard in-flight pages in the pager.
        .task(id: input) {
            do {
                if !input.query.isEmpty { try await Task.sleep(for: .milliseconds(300)) }
                try Task.checkCancellation()
                await pager.reset(input)
            } catch { return }
        }
        .task(id: retry) { if retry > 0 && pager.failed { await pager.next() } }
        .refreshable { await pager.reset(input) }
    }

    private func toggle(_ id: Int) {
        var ids = favorites
        if !ids.insert(id).inserted { ids.remove(id) }
        stored = ids.sorted().map(String.init).joined(separator: ",")
    }
    private func row(_ product: SLProduct) -> some View {
        HStack {
            SwiftUI.AsyncImage(
                url: URL(string: "https://picsum.photos/seed/list-\(product.id)/112")
            ) {
                phase in
                switch phase {
                case .success(let image): image.resizable().scaledToFill()
                case .failure: Image(systemName: product.symbol)
                default: ProgressView()
                }
            }.frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(product.name)
                Text(product.cost).foregroundStyle(.secondary)
            }
            if favorites.contains(product.id) {
                Image(systemName: "star.fill").foregroundStyle(.orange).accessibilityLabel(
                    "Favorite")
            }
        }
    }
}

#Preview { NavigationStack { SLRealWorldExampleSolution() } }
