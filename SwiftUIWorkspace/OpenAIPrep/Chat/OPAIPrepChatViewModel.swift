//
//  OPAIPrepChatViewModel.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 12/9/26.
//

import Foundation

@MainActor
@Observable
class OPAIPrepChatViewModel {
    var messages: [OPAIPrepChatMessage] = []
    var inputText: String = ""
    
    init() {
        messages = mock
    }
    
    func fetchMessages() {
        
    }
    
    func sendMessages(_ inputText: String) {
        let message = OPAIPrepChatMessage(
            id: UUID(),
            text: inputText,
            sender: user,
            receipient: chatBot
        )
        messages.append(message)
    }
}
