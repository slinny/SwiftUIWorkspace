//
//  06_NetworkingDemoView.swift
//  VerilyPrep3
//
//  Runs the real client against the stub transport, so the decode path and the
//  error taxonomy are visible without a server.
//

import SwiftUI

struct VP3NetworkingDemoView: View {
    @State private var lines: [String] = []
    @State private var isRunning = false

    private let fixture = """
    {
      "results": [
        {
          "id": "cbc-hemoglobin",
          "name": "Hemoglobin",
          "value": 13.8,
          "unit": "g/dL",
          "reference_range": "13.5-17.5",
          "is_abnormal": false
        }
      ],
      "next_cursor": "page-2"
    }
    """

    var body: some View {
        List {
            Section("What this proves") {
                ForEach(VP3NetworkingTestRecipe.steps, id: \.self) { step in
                    Text(step)
                        .font(.caption)
                }
            }

            Section("Backend responsibilities") {
                ForEach(VP3BackendResponsibilities.points, id: \.0) { point in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(point.0)
                            .font(.subheadline.weight(.semibold))
                        Text(point.1)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Run") {
                Button(isRunning ? "Running…" : "Decode a fixture") {
                    Task { await run() }
                }
                .disabled(isRunning)

                ForEach(lines, id: \.self) { line in
                    Text(line)
                        .font(.caption.monospaced())
                }
            }
        }
        .navigationTitle("Networking")
    }

    private func run() async {
        isRunning = true
        lines = []
        defer { isRunning = false }

        let transport = VP3StubTransport()
        transport.enqueue(json: fixture)

        let client = VP3APIClient(
            baseURL: URL(string: "https://api.example.test")!,
            transport: transport
        )

        do {
            let page = try await client.labResults(cursor: nil)
            lines.append("decoded \(page.results.count) result(s)")
            lines.append("next cursor: \(page.nextCursor ?? "nil")")
            if let first = page.results.first {
                lines.append("first: \(first.name) \(first.value) \(first.unit)")
            }
        } catch {
            lines.append("unexpected error: \(error)")
        }

        let failing = VP3StubTransport()
        failing.enqueue(json: "{}", statusCode: 500)
        let failingClient = VP3APIClient(
            baseURL: URL(string: "https://api.example.test")!,
            transport: failing
        )

        do {
            _ = try await failingClient.labResults(cursor: nil)
        } catch let error as VP3APIError {
            lines.append("500 mapped to: \(error)")
            lines.append("retryable: \(error.isRetryable)")
            lines.append("user copy: \(error.userMessage)")
        } catch {
            lines.append("unexpected error: \(error)")
        }
    }
}

#Preview("Networking") {
    NavigationStack {
        VP3NetworkingDemoView()
    }
}
