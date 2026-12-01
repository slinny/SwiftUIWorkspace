import Combine
import Foundation

@MainActor
final class VerilyChatViewModel: ObservableObject {
    @Published private(set) var messages: [VerilyMessage] = VerilyMessage.mock
    @Published var inputText = ""

    let currentUser: VerilyUser = .me
    private let otherUser = VerilyUser.friend
    private let apiClient = VerilyAPIClient()

    func fetchMessages() async {
        do {
            messages = try await apiClient.fetchMessages()
        } catch {
            // No live backend yet; keep the mock messages.
        }
    }

    func sendMessage() async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        let message = VerilyMessage(
            id: UUID().uuidString,
            senderId: currentUser.id,
            receiverId: otherUser.id,
            text: text,
            timestamp: .now
        )

        do {
            try await apiClient.sendMessage(message)
            messages.append(message)
            inputText = ""
        } catch {
            // No live backend yet.
        }
    }
}
