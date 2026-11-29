//
//  06_MapReduceFileSumExercise.swift
//  VerilyPrep3
//
//  PROMPT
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
//  TARGET
//  At most `machineCount` concurrent jobs. Await every job; never lose a
//  partial sum. Handle an empty file list and a machineCount of zero.
//
//  FOLLOW-UPS
//  What if `total` can fail or time out? What is the shuffle step here?
//
//  Reference: ../06_MapReduceFileSum.swift
//

import Foundation

actor VP3FileSumCoordinatorExercise {
    typealias Total = @Sendable (_ fileID: Int, _ machineID: Int) async -> Int

    private let total: Total

    init(total: @escaping Total) {
        self.total = total
    }

    func grandTotal(fileIDs: [Int], machineCount: Int) async -> Int {
        // TODO: bound the fan-out, then fold the partials.
        fatalError("Implement, then compare with ../06_MapReduceFileSum.swift")
    }
}
