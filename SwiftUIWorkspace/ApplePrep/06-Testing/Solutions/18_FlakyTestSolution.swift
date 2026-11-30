//
//  18_FlakyTestSolution.swift
//  ApplePrep / 06-Testing / Solutions
//
//  Each test owns its instance. No reset, no ordering assumption, and the
//  suite can run in parallel — which XCTest and Swift Testing both do by
//  default now.
//
//  The general rule: a test creates everything it needs and asserts on values
//  it can see. Shared state is the most common cause; real time and the
//  network are next.
//

import Foundation

final class AP18Counter {
    private(set) var count = 0

    @discardableResult
    func increment() -> Int {
        count += 1
        return count
    }
}
