// Verily iOS first-round mock · 25 minutes
// Run the "Appointment List" preview in Xcode.
//
// A patient-facing app displays a list of upcoming appointments.
// Implement the state logic for its view model. The API client is injected,
// and the UI reads state. You don't need to build a UI or make a real HTTP call.
//
// Requirements
// - The initial state is idle.
// - When load() starts a request, move to loading before awaiting the client.
// - On success, show the returned appointments in their original order.
//   An empty array is a successful result.
// - On failure, move to failed. A later call to load() must allow a retry.
// - If load() is called while a request is in flight, ignore the second call.
//
// After coding, explain how you would test failure followed by retry and how
// you would prove that two overlapping calls only start one request.

// MARK: - Starter template

/*
// Copy the contents of this comment into a separate Mock.swift file.
// Run it with: swift Mock.swift

struct Appointment: Equatable, Sendable {
    let id: String
    let title: String
}

enum AppointmentListState: Equatable {
    case idle
    case loading
    case loaded([Appointment])
    case failed
}

@MainActor
final class AppointmentListViewModel {
    private(set) var state: AppointmentListState = .idle
    private let fetchAppointments: @Sendable () async throws -> [Appointment]

    init(fetchAppointments: @escaping @Sendable () async throws -> [Appointment]) {
        self.fetchAppointments = fetchAppointments
    }

    func load() async {
        // TODO: Implement this method using the requirements above.
    }
}

let viewModel = await MainActor.run {
    AppointmentListViewModel {
        [Appointment(id: "a1", title: "Annual checkup")]
    }
}

await viewModel.load()
let finalState = await MainActor.run { viewModel.state }
print(finalState)
*/

// MARK: - Solution and preview

import SwiftUI
import Observation

struct Appointment: Equatable, Sendable, Identifiable {
    let id: String
    let title: String
}

enum AppointmentListState: Equatable {
    case idle
    case loading
    case loaded([Appointment])
    case failed
}

@MainActor
@Observable
final class AppointmentListViewModel {
    private(set) var state: AppointmentListState = .idle

    private let fetchAppointments:
        @Sendable () async throws -> [Appointment]

//    private var pendingTask: Task<Void, Never>?

    init(
        fetchAppointments: @escaping @Sendable () async throws -> [Appointment]
    ) {
        self.fetchAppointments = fetchAppointments
    }
    
    func load() async {
        guard state != .loading else {
            return
        }

        state = .loading
        
        do {
            self.state = .loaded(
                try await self.fetchAppointments()
            )
        } catch {
            self.state = .failed
        }
    }
    
    /*
    // use task to dedup, not necessary for this exercise
    func load() async {
        if let pendingTask {
            await pendingTask.value
            return
        }

        state = .loading

        let task = Task {
            defer {
                self.pendingTask = nil
            }

            do {
                self.state = .loaded(
                    try await self.fetchAppointments()
                )
            } catch {
                self.state = .failed
            }
        }

        pendingTask = task
        await task.value
    }
     */
}

struct AppointmentListView: View {
    @State var viewModel: AppointmentListViewModel

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                ProgressView("Loading appointments…")
            case .loaded(let appointments):
                if appointments.isEmpty {
                    Text("No upcoming appointments")
                } else {
                    List(appointments) { appointment in
                        Text(appointment.title)
                    }
                }
            case .failed:
                VStack {
                    Text("Couldn’t load appointments")
                    Button("Retry") {
                        Task { await viewModel.load() }
                    }
                }
            }
        }
        .task { await viewModel.load() }
    }
}

#Preview("Appointment List") {
    AppointmentListView(viewModel: AppointmentListViewModel {
        [Appointment(id: "a1", title: "Annual checkup")]
    })
}

// Try changing the fake client to return an empty array or throw an error.
/*
let viewModel = await MainActor.run {
    AppointmentListViewModel {
        [Appointment(id: "a1", title: "Annual checkup")]
    }
}

await viewModel.load()
let finalState = await MainActor.run { viewModel.state }
print(finalState)
*/

/*
 PlaygroundPage.current.needsIndefiniteExecution = true

 Task { @MainActor in
     let viewModel = AppointmentListViewModel {
         [Appointment(id: "a1", title: "Annual checkup")]
     }

     await viewModel.load()

     print(viewModel.state)

     PlaygroundPage.current.finishExecution()
 }
 */
