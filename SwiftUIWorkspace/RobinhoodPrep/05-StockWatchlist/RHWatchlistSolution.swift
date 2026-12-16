import SwiftUI

struct RHQuote: Decodable, Identifiable {
    let symbol: String
    let price: Decimal
    var id: String { symbol }
}

@MainActor @Observable
final class RHWatchlistModel {
    enum State {
        case loading, loaded([RHQuote]), failed(String)
    }
    private(set) var state = State.loading
    private var generation = 0

    func load(_ fetch: () async throws -> Data) async {
        generation += 1
        let request = generation
        // Keep the list mounted during pull-to-refresh.
        if case .failed = state { state = .loading }
        do {
            let data = try await fetch()
            guard request == generation, !Task.isCancelled else { return }
            state = .loaded(try JSONDecoder().decode([RHQuote].self, from: data))
        } catch {
            guard request == generation, !Task.isCancelled else { return }
            if (error as? URLError)?.code == .notConnectedToInternet {
                state = .failed("Check your connection and try again.")
            } else {
                state = .failed(error.localizedDescription)
            }
        }
    }
}

struct RHWatchlistSolution: View {
    private let fetch: () async throws -> Data
    @State private var model = RHWatchlistModel()
    @State private var query = ""
    @State private var retry = 0

    init(service: RHMockStockService = .success) { fetch = service.data }

    init(url: URL) {
        fetch = {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode)
            else { throw URLError(.badServerResponse) }
            return data
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                switch model.state {
                case .loading: ProgressView("Fetching quotes")
                case .failed(let message):
                    ContentUnavailableView {
                        Label("Quotes unavailable", systemImage: "wifi.slash")
                    } description: { Text(message) } actions: {
                        Button("Retry") { retry += 1 }
                    }
                case .loaded(let quotes):
                    let matches = quotes.filter { query.isEmpty || $0.symbol.localizedCaseInsensitiveContains(query) }
                    List(matches) { quote in
                        LabeledContent(quote.symbol, value: quote.price.formatted(.currency(code: "USD")))
                    }
                    .overlay {
                        if quotes.isEmpty {
                            ContentUnavailableView("No stocks", systemImage: "chart.line.uptrend.xyaxis")
                        } else if matches.isEmpty {
                            ContentUnavailableView.search(text: query)
                        }
                    }
                    .refreshable { await model.load(fetch) }
                }
            }
            .navigationTitle("Watchlist")
            .searchable(text: $query)
        }
        .task(id: retry) { await model.load(fetch) }
    }
}

#Preview("Quotes") { RHWatchlistSolution() }
#Preview("Loading") { RHWatchlistSolution(service: .loading) }
#Preview("Empty") { RHWatchlistSolution(service: .empty) }
#Preview("Offline") { RHWatchlistSolution(service: .failure) }
