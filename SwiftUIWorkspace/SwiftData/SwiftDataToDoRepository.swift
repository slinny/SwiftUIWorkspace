import Foundation
import SwiftData

@MainActor
struct SwiftDataToDoRepository: ToDoRepository {
    private let context: ModelContext

    init(container: ModelContainer) {
        context = ModelContext(container)
        context.autosaveEnabled = false
    }

    func fetchItems() throws -> [ToDoEntry] {
        let descriptor = FetchDescriptor<ToDoItem>(sortBy: [SortDescriptor(\.time, order: .reverse)])
        return try context.fetch(descriptor).map {
            ToDoEntry(id: $0.id, text: $0.text, time: $0.time)
        }
    }

    func save(_ item: ToDoEntry) throws {
        let id = item.id
        var descriptor = FetchDescriptor<ToDoItem>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1

        if let existing = try context.fetch(descriptor).first {
            existing.text = item.text
        } else {
            context.insert(ToDoItem(id: item.id, text: item.text, time: item.time))
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
