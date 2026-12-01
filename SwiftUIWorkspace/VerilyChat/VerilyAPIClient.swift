import Foundation

struct VerilyAPIClient {
    private let baseURL = URL(string: "https://example.com/api")!
    private let session = URLSession.shared

    func fetchMessages() async throws -> [VerilyMessage] {
        let url = baseURL.appendingPathComponent("messages")
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode([VerilyMessage].self, from: data)
    }

    func sendMessage(_ message: VerilyMessage) async throws {
        var request = URLRequest(url: baseURL.appendingPathComponent("messages"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(message)

        _ = try await session.data(for: request)
    }
}
