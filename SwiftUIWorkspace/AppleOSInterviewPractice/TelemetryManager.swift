//import Foundation
//
//public final class TelemetryManager {
//    public typealias Upload = (Data) throws -> Void
//
//    private struct Event: Encodable {
//        let name: String
//        let timestamp: TimeInterval
//        let attributes: [String: String]
//    }
//
//    private let batchSize: Int
//    private let flushInterval: TimeInterval
//    private let upload: Upload
//    private var pending: [Event] = []
//    private var lastFlush = Date()
//    private var launchStartedAt: Date?
//
//    public init(
//        batchSize: Int = 20,
//        flushInterval: TimeInterval = 30,
//        upload: @escaping Upload
//    ) {
//        self.batchSize = batchSize
//        self.flushInterval = flushInterval
//        self.upload = upload
//    }
//
//    public func beginLaunch() {
//        launchStartedAt = Date()
//    }
//
//    public func endLaunch() {
//        guard let launchStartedAt else { return }
//        let milliseconds = Int(Date().timeIntervalSince(launchStartedAt) * 1_000)
//        record("app_launch", attributes: ["duration_ms": String(milliseconds)])
//    }
//
//    public func record(_ name: String, attributes: [String: String] = [:]) {
//        let now = Date()
//        pending.append(Event(
//            name: name,
//            timestamp: now.timeIntervalSince1970,
//            attributes: attributes
//        ))
//
//        if pending.count >= batchSize || now.timeIntervalSince(lastFlush) >= flushInterval {
//            flush()
//        }
//    }
//
//    public func flush() {
//        guard !pending.isEmpty else { return }
//
//        let batch = pending
//        pending.removeAll(keepingCapacity: true)
//        lastFlush = Date()
//
//        do {
//            let payload = try JSONEncoder().encode(batch)
//            try upload(payload)
//        } catch {
//            print("Telemetry upload failed: \(error)")
//        }
//    }
//}
