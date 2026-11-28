import Foundation
import XCTest
@testable import SwiftUIWorkspace

final class TelemetryManagerTests: XCTestCase {
    func testUploadsEventsWhenBatchSizeIsReached() throws {
        var uploads: [Data] = []
        let manager = TelemetryManager(batchSize: 2, flushInterval: .infinity) {
            uploads.append($0)
        }

        manager.record("app_active")
        XCTAssertTrue(uploads.isEmpty)

        manager.record("app_inactive")
        XCTAssertEqual(uploads.count, 1)

        let payload = try XCTUnwrap(uploads.first)
        let events = try XCTUnwrap(JSONSerialization.jsonObject(with: payload) as? [[String: Any]])
        XCTAssertEqual(events.compactMap { $0["name"] as? String }, ["app_active", "app_inactive"])
    }
}
