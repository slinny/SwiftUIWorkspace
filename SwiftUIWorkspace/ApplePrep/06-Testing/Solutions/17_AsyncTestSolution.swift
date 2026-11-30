//
//  17_AsyncTestSolution.swift
//  ApplePrep / 06-Testing / Solutions
//
//  Await the work you started. `Task { }.value` is the shortest correct form;
//  a structured `async let` or a task group is the form that scales to more
//  than one child.
//
//  The test, in ApplePrepTests:
//
//      func testObservedValue() async {
//          let value = await AP17AsyncTestSolution.observedValue()
//          XCTAssertEqual(value, 1)
//      }
//
//  If you must test callback code, use an expectation with
//  `wait(for:timeout:)`, never `Thread.sleep`. And assert inside the
//  expectation handler only when you also capture the failure.
//

import Foundation

enum AP17AsyncTestSolution {
    static func observedValue() async -> Int {
        let task = Task { 1 }
        return await task.value
    }

    /// The structured form, for several pieces of work.
    static func combinedValue() async -> Int {
        async let first = Task { 1 }.value
        async let second = Task { 2 }.value
        return await first + second
    }
}
