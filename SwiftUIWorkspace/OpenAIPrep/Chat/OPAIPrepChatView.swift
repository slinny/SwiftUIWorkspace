//
//  ChatView.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 12/9/26.
//

import SwiftUI

struct OPAIPrepChatView: View {
    @State private var viewmodel = OPAIPrepChatViewModel()
    
    var body: some View {
        VStack {
            List(viewmodel.messages) { message in
                let isCurrentUser = message.sender.id == user.id
                let bubbleColor: Color = isCurrentUser ? .gray.opacity(0.2) : .clear
                let rowAlignment: Alignment = isCurrentUser ? .trailing : .leading

                Text(message.text)
                    .padding(8)
                    .background(bubbleColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .frame(maxWidth: .infinity, alignment: rowAlignment)
                    .listRowSeparator(.hidden)
            }
            .frame(maxWidth: .infinity)
            .listStyle(.plain)
            .contentMargins(.vertical, 0, for: .scrollContent)
            
            HStack {
                TextField("Message", text: $viewmodel.inputText)
                Button {
                    if viewmodel.inputText == "" {

                    } else {
                        viewmodel.sendMessages(viewmodel.inputText)
                        viewmodel.inputText = ""
                    }
                } label: {
                    Image(systemName: "arrow.up")
                        .frame(width: 30, height: 30)
                        .foregroundColor(.white)
                        .background(.black)
                        .clipShape(Circle())
                        
                }
            }
            .padding()
        }
        .task {
            viewmodel.fetchMessages()
        }
    }
}

#Preview {
    OPAIPrepChatView()
}
