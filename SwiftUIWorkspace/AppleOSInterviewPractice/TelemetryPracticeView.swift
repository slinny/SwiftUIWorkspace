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
