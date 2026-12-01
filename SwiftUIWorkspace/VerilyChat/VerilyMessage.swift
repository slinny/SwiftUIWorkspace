import Foundation

struct VerilyMessage: Identifiable, Codable {
    let id: String
    let senderId: String
    let receiverId: String
    let text: String
    let timestamp: Date
}

extension VerilyMessage {
    static let mock: [VerilyMessage] = [
        VerilyMessage(
            id: "m1",
            senderId: VerilyUser.friend.id,
            receiverId: VerilyUser.me.id,
            text: "Hey! How's it going?",
            timestamp: .now.addingTimeInterval(-120)
        ),
        VerilyMessage(
            id: "m2",
            senderId: VerilyUser.me.id,
            receiverId: VerilyUser.friend.id,
            text: "Pretty good — building a chat screen.",
            timestamp: .now.addingTimeInterval(-60)
        ),
        VerilyMessage(
            id: "m3",
            senderId: VerilyUser.friend.id,
            receiverId: VerilyUser.me.id,
            text: "Nice. Show me when it's ready.",
            timestamp: .now.addingTimeInterval(-30)
        ),
    ]
}
