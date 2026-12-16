import Foundation

enum RHMockStockService: Sendable {
    case success, empty, failure, loading

    func data() async throws -> Data {
        try await Task.sleep(for: .milliseconds(350))
        switch self {
        case .loading:
            try await Task.sleep(for: .seconds(3600))
            throw URLError(.timedOut)
        case .empty: return Data("[]".utf8)
        case .failure: throw URLError(.notConnectedToInternet)
        case .success:
            return Data(#"[{"symbol":"AAPL","price":212.45},{"symbol":"MSFT","price":402.1},{"symbol":"TSLA","price":182.75}]"#.utf8)
        }
    }
}
