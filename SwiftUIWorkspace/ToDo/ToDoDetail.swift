import SwiftUI

struct ToDoDetail: View {
    @Environment(\.dismiss) private var dismiss
    @State private var item: ToDoEntry
    @State private var showSaveError = false
    private let save: (ToDoEntry) throws -> Void

    init(item: ToDoEntry, save: @escaping (ToDoEntry) throws -> Void) {
        _item = State(initialValue: item)
        self.save = save
    }

    var body: some View {
        VStack(alignment: .leading) {
            TextField("New item", text: $item.text)
                .font(.title)
            Spacer()
        }
        .padding()
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    do {
                        try save(item)
                        dismiss()
                    } catch {
                        showSaveError = true
                    }
                }
                .disabled(item.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        })
        .alert("Couldn’t save item", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        }
    }
}
