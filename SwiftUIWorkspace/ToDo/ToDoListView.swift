import SwiftUI

struct ToDoListView: View {
    let repository: any ToDoRepository
    @State private var items: [ToDoEntry] = []
    @State private var showLoadError = false

    var body: some View {
        NavigationStack {
            List(items) { item in
                NavigationLink(item.text) {
                    detail(for: item)
                }
            }
            .listStyle(.plain)
            .navigationTitle("ToDo List")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        detail(for: ToDoEntry())
                    } label: {
                        Label("Add Item", systemImage: "plus")
                    }
                }
            }
            .task { reloadItems() }
            .alert("Couldn’t load items", isPresented: $showLoadError) {
                Button("Retry") { reloadItems() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func detail(for item: ToDoEntry) -> some View {
        ToDoDetail(item: item) { updatedItem in
            try repository.save(updatedItem)
            reloadItems()
        }
    }

    private func reloadItems() {
        do {
            items = try repository.fetchItems()
        } catch {
            showLoadError = true
        }
    }
}
