//
//  01_DispatchQueueExercise.swift
//  VerilyPrep3
//
//  DRILLS
//  1. Prove serial ordering: submit N blocks to a serial queue and return the
//     values in the order they ran.
//  2. Show that a concurrent queue does not preserve completion order.
//  3. Fan out a sum across a concurrent queue with a DispatchGroup, bounded by
//     `chunkSize`, and fold the partials.
//  4. The same fan-out without blocking, delivering the result on the main
//     queue.
//
//  TARGET
//  No data races. Every `group.enter()` has a matching `leave()` on every path.
//  Do not assert on concurrent completion order.
//
//  Reference: ../01_DispatchQueueDrills.swift
//

import Foundation

enum VP3DispatchDrillExercise {

    static func serialOrdering(count: Int = 6) -> [Int] {
        // TODO: serial queue + a thread-safe accumulator + a barrier to wait.
        fatalError("Implement, then compare with ../01_DispatchQueueDrills.swift")
    }

    static func concurrentCompletionOrder(count: Int = 6) -> [Int] {
        // TODO: concurrent queue; the order here is deliberately not stable.
        fatalError("Not implemented")
    }

    static func parallelSum(_ values: [Int], chunkSize: Int = 256) -> Int {
        // TODO: chunk, fan out, group.wait(), fold.
        fatalError("Not implemented")
    }

    static func parallelSumAsync(
        _ values: [Int],
        chunkSize: Int = 256,
        completion: @escaping @Sendable (Int) -> Void
    ) {
        // TODO: group.notify(queue: .main) instead of blocking.
        fatalError("Not implemented")
    }
}
