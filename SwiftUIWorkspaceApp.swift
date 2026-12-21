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
            if ProcessInfo.processInfo.arguments.contains("--list-demo") {
                ListShowcaseView()
            } else if ProcessInfo.processInfo.arguments.contains("--verily-prep-demo") {
                VerilyPrepIndexView()
            } else if ProcessInfo.processInfo.arguments.contains("--robinhood-prep-demo") {
                RHChartScreen()
            } else if ProcessInfo.processInfo.arguments.contains("--telemetry-demo") {
                TelemetryPracticeView()
            } else if ProcessInfo.processInfo.arguments.contains("--todo-demo") {
                ToDoListView(repository: toDoRepository)
            } else {
                BioAuthView()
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
