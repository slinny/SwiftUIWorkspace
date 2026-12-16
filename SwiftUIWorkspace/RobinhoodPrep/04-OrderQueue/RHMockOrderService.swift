import Foundation

struct RHMockOrderService: Sendable {
    var delay: Duration = .milliseconds(650)

    func submit(_ symbol: String, attempt: Int) async throws {
        try await Task.sleep(for: delay)
        if symbol == "NVDA" || (symbol == "TSLA" && attempt < 3) {
            throw URLError(.timedOut)
        }
    }
}
