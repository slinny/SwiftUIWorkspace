import Foundation

struct ToDoEntry: Identifiable {
    let id: UUID
    var text: String
    let time: Date

    init(id: UUID = UUID(), text: String = "", time: Date = .now) {
        self.id = id
        self.text = text
        self.time = time
    }
}

@MainActor
protocol ToDoRepository {
    func fetchItems() throws -> [ToDoEntry]
    func save(_ item: ToDoEntry) throws
}
