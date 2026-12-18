import SwiftUI

// A task keyed by the query cancels stale work. Avoid swallowing cancellation and applying old text.
struct SLSearchAndFilterSolution: View {
    @State private var query = ""
    @State private var applied = ""
    @State private var category = "All"
    var body: some View {
        // 2. Combine predicates before building rows.
        let matches = SLProduct.sample.filter {
            (category == "All" || $0.category == category)
                && (applied.isEmpty || $0.name.localizedCaseInsensitiveContains(applied))
        }
        List(matches) { Text($0.name) }
            .searchable(text: $query)
            .searchScopes($category) {
                ForEach(["All", "Home", "Office", "Travel"], id: \.self) { Text($0).tag($0) }
            }
            // 3. Completions write to the search field.
            .searchSuggestions {
                ForEach(matches.prefix(3)) { Text($0.name).searchCompletion($0.name) }
            }
            .overlay { if matches.isEmpty { ContentUnavailableView.search(text: applied) } }
            // 1. A cancelled sleep exits before committing old input.
            .task(id: query) {
                do {
                    if !query.isEmpty { try await Task.sleep(for: .milliseconds(300)) }
                    try Task.checkCancellation()
                    applied = query
                } catch { return }
            }
    }
}

#Preview { NavigationStack { SLSearchAndFilterSolution() } }
