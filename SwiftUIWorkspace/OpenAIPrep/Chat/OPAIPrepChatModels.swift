//
//  OPAIPrepChatMessageModel.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 12/9/26.
//

import Foundation

struct OPAIPrepChatMessage: Codable, Identifiable {
    let id: UUID
    let text: String
    let sender: OPAIPrepChatUser
    let receipient: OPAIPrepChatUser
}

struct OPAIPrepChatUser: Codable, Identifiable {
    let id: UUID
    let name: String
    var messages: [OPAIPrepChatMessage]
}

let user = OPAIPrepChatUser(
    id: UUID(),
    name: "User",
    messages: []
)

let chatBot = OPAIPrepChatUser(
    id: UUID(),
    name: "assistant",
    messages: []
)

let mock = [
    OPAIPrepChatMessage(
        id: UUID(),
        text: "What is an actor in swift?",
        sender: user,
        receipient: chatBot
    ),
    OPAIPrepChatMessage(
        id: UUID(),
        text: "An actor protects its mutable state from concurrent access.",
        sender: chatBot,
        receipient: user
    ),
]


