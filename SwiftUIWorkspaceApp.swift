//
//  SwiftUIWorkspaceApp.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 6/27/24.
//

import SwiftUI
import SwiftData

@main
struct SwiftUIWorkspaceApp: App {
    
    private let toDoRepository: SwiftDataToDoRepository
    let persistenceController = PersistenceController.shared // CoreData
    
    // SwiftData
    init() {
        do {
            let container = try ModelContainer(for: ToDoItem.self)
            toDoRepository = SwiftDataToDoRepository(container: container)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            if ProcessInfo.processInfo.arguments.contains("--todo-demo") {
                ToDoListView(repository: toDoRepository)
            } else {
                BioAuthView()
                    .task {
                        await viewModel.load()
                        print(viewModel.state)
                    }
            }
        }
    }
}

#Preview("SwiftData ToDo") {
    let container = try! ModelContainer(
        for: ToDoItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    ToDoListView(repository: SwiftDataToDoRepository(container: container))
}
