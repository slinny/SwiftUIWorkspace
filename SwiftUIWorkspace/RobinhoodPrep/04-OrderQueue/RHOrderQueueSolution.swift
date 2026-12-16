import SwiftUI

actor RHOrderQueue {
    struct Order: Identifiable, Sendable {
        let id: Int
        let symbol: String
        var status = "Waiting"
        var attempts = 0
    }

    private var orders: [Order] = []
    private var next = 0
    private var draining = false
    private let submit: @Sendable (String, Int) async throws -> Void
    nonisolated let updates: AsyncStream<[Order]>
    private let output: AsyncStream<[Order]>.Continuation

    init(submit: @escaping @Sendable (String, Int) async throws -> Void = { symbol, attempt in
        try await RHMockOrderService().submit(symbol, attempt: attempt)
    }) {
        self.submit = submit
        (updates, output) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1))
    }

    private var stopped = false

    func stop() {
        stopped = true
        output.finish()
    }

    func enqueue(_ symbol: String) async {
        guard !stopped else { return }
        orders.append(Order(id: orders.count, symbol: symbol))
        output.yield(orders)
        // The actor can accept more orders during await. Only one caller drains.
        guard !draining else { return }
        draining = true
        defer { draining = false }
        while next < orders.count {
            for attempt in 1...3 {
                orders[next].attempts = attempt
                orders[next].status = "Processing"
                output.yield(orders)
                do {
                    try await submit(orders[next].symbol, attempt)
                    guard !stopped else { return }
                    orders[next].status = "Completed"
                    break
                } catch {
                    guard !stopped else { return }
                    if attempt == 3 { orders[next].status = "Failed" }
                }
            }
            next += 1
            output.yield(orders)
        }
    }
}

struct RHOrderQueueSolution: View {
    @State private var queue = RHOrderQueue()
    @State private var orders: [RHOrderQueue.Order] = []
    @State private var count = 0

    var body: some View {
        List {
            Section("Simulated orders") {
                Button("Add order") {
                    let symbol = ["AAPL", "TSLA", "NVDA"][count % 3]
                    count += 1
                    Task { [queue] in await queue.enqueue(symbol) }
                }
                Button("Reset") {
                    Task { [queue] in await queue.stop() }
                    queue = RHOrderQueue()
                    orders = []
                    count = 0
                }
            }
            Section("AAPL succeeds · TSLA retries · NVDA fails") {
                ForEach(orders) { order in
                    LabeledContent("#\(order.id + 1)  \(order.symbol)", value: order.attempts == 0 ? order.status : "\(order.status) · \(order.attempts) of 3")
                }
            }
        }
        .task(id: ObjectIdentifier(queue)) { [source = queue] in
            for await snapshot in source.updates {
                guard source === queue, !Task.isCancelled else { return }
                orders = snapshot
            }
        }
    }
}

#Preview("Add four orders") { RHOrderQueueSolution() }
