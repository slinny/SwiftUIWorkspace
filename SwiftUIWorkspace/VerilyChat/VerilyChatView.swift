import SwiftUI

struct VerilyChatView: View {
    @StateObject private var viewModel: VerilyChatViewModel = VerilyChatViewModel()

    var body: some View {
        VStack {
            List(viewModel.messages) { message in
                Text(message.text)
                    .padding(8)
                    .background(message.senderId == viewModel.currentUser.id ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .frame(maxWidth: .infinity, alignment: message.senderId == viewModel.currentUser.id ? .trailing : .leading)
                    .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .contentMargins(.vertical, 0, for: .scrollContent)
            
            Divider()

            HStack {
                TextField("Message", text: $viewModel.inputText)

                Button("Send") {
                    Task { await viewModel.sendMessage() }
                }
            }
            .padding()
        }
        .task {
            await viewModel.fetchMessages()
        }
    }
}

#Preview {
    VerilyChatView()
}
