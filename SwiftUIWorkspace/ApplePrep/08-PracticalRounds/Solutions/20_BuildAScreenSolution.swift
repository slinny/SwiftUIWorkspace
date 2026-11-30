//
//  20_BuildAScreenSolution.swift
//  ApplePrep / 08-PracticalRounds / Solutions
//
//  A reference answer at the level a 30-minute round rewards: one screen, a
//  detail push, explicit states, stable identity, and refresh that keeps rows.
//
//  What is deliberately not here: a view model, dependency injection, or a
//  custom design system. Those are the things to say you *would* add, not
//  things to build while the clock runs.
//

import SwiftUI

struct AP20JobsSolutionView: View {
    @State private var jobs: [AP20Job] = []
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Loading jobs…")
            } else if jobs.isEmpty {
                ContentUnavailableView(
                    "No jobs",
                    systemImage: "briefcase",
                    description: Text("Pull to refresh.")
                )
            } else {
                List(jobs) { job in
                    NavigationLink(value: job) {
                        AP20JobRow(job: job)
                    }
                }
                .refreshable { await load() }
            }
        }
        .navigationTitle("Jobs")
        .navigationDestination(for: AP20Job.self) { job in
            AP20JobDetail(job: job)
        }
        .task {
            if jobs.isEmpty { await load() }
        }
    }

    private func load() async {
        isLoading = jobs.isEmpty
        // Stands in for the network call.
        try? await Task.sleep(for: .milliseconds(300))
        jobs = AP20SampleData.jobs
        isLoading = false
    }
}

struct AP20JobRow: View {
    let job: AP20Job

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(job.title).font(.headline)
                if job.postedToday {
                    Text("NEW")
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.tint.opacity(0.15), in: Capsule())
                }
            }
            Text(job.company).font(.subheadline)
            Text(job.location).font(.caption).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct AP20JobDetail: View {
    let job: AP20Job

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(job.title).font(.title2.bold())
                Text("\(job.company) — \(job.location)")
                    .foregroundStyle(.secondary)
                Text(job.description)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Job")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("20 Build a screen — solution") {
    NavigationStack { AP20JobsSolutionView() }
}
