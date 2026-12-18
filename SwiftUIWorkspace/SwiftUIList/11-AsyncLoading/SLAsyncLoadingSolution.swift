import SwiftUI

// Model mutually exclusive states together. Cancellation should never show an error alert.
struct SLAsyncLoadingSolution: View {
    enum Phase {
        case loading
        case loaded([SLProduct])
        case failed
    }
    @State private var phase = Phase.loading
    @State private var response = SLResponse.success
    @State private var generation = 0
    let service = SLService()
    var body: some View {
        List {
            Picker("Response", selection: $response) {
                ForEach(SLResponse.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
            }.pickerStyle(.segmented)
            // 2. Only one state can be on screen.
            switch phase {
            case .loading: ProgressView("Loading products")
            case .loaded(let items) where items.isEmpty:
                ContentUnavailableView("No products", systemImage: "bag")
            case .loaded(let items): ForEach(items) { Text($0.name) }
            case .failed:
                Text("Connection failed")
                Button("Retry") { response = .success }
            }
        }
        // 3. Switching fixtures cancels the previous task.
        .task(id: response) { await load() }
        .refreshable { await load() }
    }
    // 1. Refresh may overlap a fixture change.
    private func load() async {
        generation += 1
        let ticket = generation
        phase = .loading
        do {
            let page = try await service.page(SLRequest(response: response), offset: 0)
            try Task.checkCancellation()
            if ticket == generation { phase = .loaded(page.products) }
        } catch {
            if ticket == generation && !Task.isCancelled { phase = .failed }
        }
    }
}

#Preview { NavigationStack { SLAsyncLoadingSolution() } }
