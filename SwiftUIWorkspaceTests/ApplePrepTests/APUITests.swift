//
//  APUITests.swift
//  SwiftUIWorkspaceTests / ApplePrepTests
//
//  Covers 03-SwiftUIUIKit. SwiftUI view identity is not directly assertable,
//  so each drill exposes the ownership decision as a function and the view
//  stays preview-verified.
//

import XCTest
@testable import SwiftUIWorkspace

final class APUITests: XCTestCase {

    @MainActor
    func testOwnedModelIsStablePerScreen() {
        let first = AP09StateOwnershipSolution.model(for: "jobs")
        let second = AP09StateOwnershipSolution.model(for: "jobs")
        let other = AP09StateOwnershipSolution.model(for: "detail")

        XCTAssertTrue(first === second)
        XCTAssertFalse(first === other)
    }

    func testRowIdentitySurvivesARefresh() {
        let names = ["Wallet", "Health", "Games"]
        let first = AP10ListIdentitySolution.rows(from: names)
        let second = AP10ListIdentitySolution.rows(from: names)

        XCTAssertEqual(first.map(\.id), second.map(\.id))
        XCTAssertEqual(Set(first.map(\.id)).count, names.count)
    }

    func testUpdateHopsToTheMainThread() async {
        let label = AP11Label()

        await Task.detached {
            await AP11MainActorSolution.update(label, to: "ready")
        }.value

        XCTAssertEqual(label.text, "ready")
        XCTAssertTrue(label.updatedOnMainThread)
    }

    @MainActor
    func testMainActorStoreIsReadable() {
        let store = AP11LabelStore()
        store.setText("wallet")
        XCTAssertEqual(store.text, "wallet")
    }
}
