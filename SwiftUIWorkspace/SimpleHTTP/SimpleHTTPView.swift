import Foundation
import SwiftUI

struct SimpleHTTPView: View {
    @State private var result = "Tap GET or POST."
    @State private var isLoading = false

    private let postsURL = URL(string: "https://jsonplaceholder.typicode.com/posts")!

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Button("GET") {
                    Task { await send(.init(url: postsURL.appendingPathComponent("1"))) }
                }

                Button("POST") {
                    Task { await createPost() }
                }
            }
            .buttonStyle(.bordered)
            .disabled(isLoading)

            ScrollView {
                Text(result)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
    }

    private func createPost() async {
        var request = URLRequest(url: postsURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data(#"{"title":"Hello","body":"A sample post","userId":1}"#.utf8)
        await send(request)
    }

    private func send(_ request: URLRequest) async {
        guard !isLoading else { return }
        isLoading = true
        result = "Loading…"
        defer { isLoading = false }

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let response = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }

            result = "HTTP \(response.statusCode)\n\n\(String(decoding: data, as: UTF8.self))"
        } catch {
            result = error.localizedDescription
        }
    }
}

#Preview {
    SimpleHTTPView()
}
