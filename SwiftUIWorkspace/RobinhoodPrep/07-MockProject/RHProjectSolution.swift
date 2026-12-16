import SwiftUI

enum RHBatch {
    static func run(_ symbols: [String], fetch: @escaping @Sendable (String) async throws -> Int) async throws -> [String] {
        // Keep the original indices even when the second request finishes first.
        try await withThrowingTaskGroup(of: (Int, String).self) { group in
            var results = Array(repeating: "", count: symbols.count)
            var next = 0
            func submit(_ index: Int) {
                let symbol = symbols[index]
                group.addTask {
                    try Task.checkCancellation()
                    do {
                        let price = try await fetch(symbol)
                        return (index, "\(symbol) · $\(price)")
                    } catch {
                        try Task.checkCancellation()
                        return (index, "\(symbol) · Unavailable")
                    }
                }
            }
            while next < min(2, symbols.count) {
                submit(next)
                next += 1
            }
            for try await (index, value) in group {
                try Task.checkCancellation()
                results[index] = value
                if next < symbols.count {
                    submit(next)
                    next += 1
                }
            }
            return results
        }
    }
}

struct RHProjectSolution: View {
    @State private var request: UUID?
    @State private var rows: [String] = []
    @State private var status = "Ready"

    var body: some View {
        List {
            Section(status) {
                Button(request == nil ? "Load quotes" : "Restart") {
                    rows = []
                    status = "Loading"
                    request = UUID()
                }
                Button("Cancel") {
                    request = nil
                    status = "Cancelled"
                }.disabled(request == nil)
            }
            ForEach(rows.indices, id: \.self) { Text(rows[$0]) }
        }
        .task(id: request) {
            guard let token = request else { return }
            do {
                let batch = try await RHBatch.run(["AAPL", "TSLA", "MSFT", "NVDA"]) { symbol in
                    try await Task.sleep(for: .milliseconds(symbol == "AAPL" ? 1800 : 700))
                    if symbol == "TSLA" { throw URLError(.timedOut) }
                    return ["AAPL": 210, "MSFT": 402, "NVDA": 145][symbol, default: 0]
                }
                guard token == request, !Task.isCancelled else { return }
                rows = batch
                status = "Finished"
                request = nil
            } catch { /* Cancellation leaves the newer request in control. */ }
        }
    }
}

#Preview("Batch quotes") { RHProjectSolution() }
