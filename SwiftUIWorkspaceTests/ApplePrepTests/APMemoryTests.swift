//
//  APMemoryTests.swift
//  SwiftUIWorkspaceTests / ApplePrepTests
//
//  Covers 02-MemoryARC. A weak reference that is nil after the scope is the
//  only honest test for "this no longer leaks".
//

import XCTest
@testable import SwiftUIWorkspace

final class APMemoryTests: XCTestCase {

    func testClosureDoesNotRetainOwner() {
        weak var weakOwner: AP05OwnerSolution?

        autoreleasepool {
            let owner = AP05OwnerSolution()
            owner.start()
            owner.fire()
            XCTAssertEqual(owner.events, ["tick"])
            weakOwner = owner
        }

        XCTAssertNil(weakOwner, "Closure is still retaining the owner.")
    }

    private final class DelegateSpy: AP06Updating {
        private(set) var updates = 0
        func didUpdate() { updates += 1 }
    }

    func testDelegateIsNotRetainedByService() {
        let service = AP06ServiceSolution()
        weak var weakDelegate: DelegateSpy?

        autoreleasepool {
            let delegate = DelegateSpy()
            weakDelegate = delegate
            service.delegate = delegate
            service.notify()
            XCTAssertEqual(delegate.updates, 1)
        }

        XCTAssertNil(weakDelegate, "Service is still retaining its delegate.")
    }

    func testTickerOwnerDeallocates() {
        weak var weakOwner: AP07TickerSolution?

        autoreleasepool {
            let owner = AP07TickerSolution()
            owner.start()
            owner.tickNow()
            XCTAssertEqual(owner.ticks, 1)
            weakOwner = owner
        }

        XCTAssertNil(weakOwner, "Ticker handler is retaining its owner.")
    }

    func testRestartDoesNotStackHandlers() {
        let owner = AP07TickerSolution()
        owner.start()
        owner.start()
        owner.tickNow()
        XCTAssertEqual(owner.ticks, 1)
        owner.stop()
        owner.tickNow()
        XCTAssertEqual(owner.ticks, 1)
    }

    func testReleasedParentIsNilRatherThanCrash() {
        var child: AP08ChildSolution!

        autoreleasepool {
            let parent = AP08ParentSolution(name: "wallet")
            child = AP08ChildSolution(parent: parent)
            XCTAssertEqual(child.parentName(), "wallet")
        }

        XCTAssertNil(child.parentName())
    }
}
