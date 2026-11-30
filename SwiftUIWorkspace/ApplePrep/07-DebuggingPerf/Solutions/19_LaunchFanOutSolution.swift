//
//  19_LaunchFanOutSolution.swift
//  ApplePrep / 07-DebuggingPerf / Solutions
//
//  Run independent calls concurrently: launch costs the slowest, not the sum.
//
//  The rest of the answer, in the order an interviewer wants it:
//  1. Render from cache immediately; refresh in the background.
//  2. Fan out independent calls with a task group; keep dependencies serial.
//  3. Defer anything not needed for first paint.
//  4. Batch endpoints that the backend can combine.
//  5. Bound concurrency so ten calls do not become ten radio wake-ups.
//
//  Measurement first: a launch trace in Instruments, not a guess.
//

import Foundation

enum AP19LaunchSolution {
    static func totalLatency(_ durations: [Double]) -> Double {
        durations.max() ?? 0
    }

    /// Bounded concurrency: at most `limit` calls in flight.
    static func batches(_ durations: [Double], limit: Int) -> [[Double]] {
        guard limit > 0 else { return [] }
        return stride(from: 0, to: durations.count, by: limit).map { start in
            Array(durations[start..<min(start + limit, durations.count)])
        }
    }
}
