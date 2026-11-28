//
//  06_MapReduceFileSum.swift
//  VerilyPrep3
//
//  PROMPT (reported, Jun 2020 SE phone screen)
//  You have N files. Each file holds a bunch of numbers. You have as many
//  machines as you want.
//
//      total(fileId: Int, machineId: Int)
//
//  spawns a job on `machineId` that sums one file and returns the result when
//  the job finishes.
//
//  Write a program that uses `total` to compute the grand total of every file.
//
//  REQUIREMENTS
//  1. Use at most `machineCount` concurrent jobs.
//  2. Await every job; never lose a partial sum.
//  3. Handle an empty file list and a machineCount of zero.
//
//  FOLLOW-UPS
//  • What if `total` can fail or time out?
//  • What if there are more files than machines, or more machines than files?
//  • How would you make this resumable after a crash?
//  • This is MapReduce with one key. What is the shuffle step here?
//

import Foundation

/// Coordinates the fan-out, bounds concurrency, and folds the partial sums.
///
/// Modelled as an actor so the public surface is safe to call from anywhere.
actor VP3FileSumCoordinator {
    typealias Total = @Sendable (_ fileID: Int, _ machineID: Int) async -> Int

    private let total: Total

    init(total: @escaping Total) {
        self.total = total
    }

    /// Processes files in batches of `machineCount` so we never oversubscribe
    /// the machines, then sums every batch.
    func grandTotal(fileIDs: [Int], machineCount: Int) async -> Int {
        guard !fileIDs.isEmpty, machineCount > 0 else { return 0 }

        let total = self.total
        var grandTotal = 0
        var start = 0

        while start < fileIDs.count {
            let end = min(start + machineCount, fileIDs.count)
            let batch = Array(fileIDs[start..<end])

            let batchTotal = await withTaskGroup(of: Int.self) { group in
                for (offset, fileID) in batch.enumerated() {
                    let machineID = (start + offset) % machineCount
                    group.addTask {
                        await total(fileID, machineID)
                    }
                }

                var partial = 0
                for await value in group {
                    partial += value
                }
                return partial
            }

            grandTotal += batchTotal
            start = end
        }

        return grandTotal
    }

    /// Follow-up variant: unbounded fan-out, then fold. Correct but ignores the
    /// machine budget — useful to contrast with the bounded version.
    func grandTotalUnbounded(fileIDs: [Int], machineCount: Int) async -> Int {
        guard !fileIDs.isEmpty, machineCount > 0 else { return 0 }
        let total = self.total

        return await withTaskGroup(of: Int.self) { group in
            for (offset, fileID) in fileIDs.enumerated() {
                let machineID = offset % machineCount
                group.addTask { await total(fileID, machineID) }
            }

            var sum = 0
            for await value in group {
                sum += value
            }
            return sum
        }
    }
}
