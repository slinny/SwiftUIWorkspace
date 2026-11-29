import SwiftUI

struct TelemetryPracticeView: View {
    @StateObject private var demo = TelemetryDemo()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Begin Launch") { demo.manager.beginLaunch() }
                    Button("End Launch") { demo.manager.endLaunch() }
                    Button("Record Sample Event") {
                        demo.manager.record("sample_event", attributes: ["source": "demo"])
                    }
                    Button("Flush Now") { demo.manager.flush() }
                } header: {
                    Text("Actions")
                } footer: {
                    Text("The demo flushes when it has three events. Flush Now sends any pending events.")
                }

                Section("Uploaded Batches (\(demo.batchCount))") {
                    if let payload = demo.latestPayload {
                        Text(payload)
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                    } else {
                        Text("No batches yet.")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Telemetry Practice")
        }
    }
}

private final class TelemetryDemo: ObservableObject {
    @Published private(set) var batchCount = 0
    @Published private(set) var latestPayload: String?

    lazy var manager = TelemetryManager(batchSize: 3, flushInterval: .infinity) { [weak self] data in
        let json = try JSONSerialization.jsonObject(with: data)
        let formatted = try JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
        self?.latestPayload = String(decoding: formatted, as: UTF8.self)
        self?.batchCount += 1
    }
}

#Preview("Telemetry Practice") {
    TelemetryPracticeView()
}

public final class TelemetryManager {
    public typealias Upload = (Data) throws -> Void

    private struct Event: Encodable {
        let name: String
        let timestamp: TimeInterval
        let attributes: [String: String]
    }

    private let batchSize: Int
    private let flushInterval: TimeInterval
    private let upload: Upload
    private var pending: [Event] = []
    private var lastFlush = Date()
    private var launchStartedAt: Date?

    public init(
        batchSize: Int = 20,
        flushInterval: TimeInterval = 30,
        upload: @escaping Upload
    ) {
        self.batchSize = batchSize
        self.flushInterval = flushInterval
        self.upload = upload
    }

    public func beginLaunch() {
        launchStartedAt = Date()
    }

    public func endLaunch() {
        guard let launchStartedAt else { return }
        let milliseconds = Int(Date().timeIntervalSince(launchStartedAt) * 1_000)
        record("app_launch", attributes: ["duration_ms": String(milliseconds)])
    }

    public func record(_ name: String, attributes: [String: String] = [:]) {
        let now = Date()
        pending.append(Event(
            name: name,
            timestamp: now.timeIntervalSince1970,
            attributes: attributes
        ))

        if pending.count >= batchSize || now.timeIntervalSince(lastFlush) >= flushInterval {
            flush()
        }
    }

    public func flush() {
        guard !pending.isEmpty else { return }

        let batch = pending
        pending.removeAll(keepingCapacity: true)
        lastFlush = Date()

        do {
            let payload = try JSONEncoder().encode(batch)
            try upload(payload)
        } catch {
            print("Telemetry upload failed: \(error)")
        }
    }
}
