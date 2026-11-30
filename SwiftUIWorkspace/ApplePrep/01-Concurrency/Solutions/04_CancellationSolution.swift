//
//  04_CancellationSolution.swift
//  ApplePrep / 01-Concurrency / Solutions
//
//  Check `Task.isCancelled` at the top of each iteration and return the work
//  already done. `try Task.checkCancellation()` is the throwing variant; use it
//  when the function already throws.
//
//  Worth saying: if the work is one long blocking call, checking between items
//  does nothing. Either break the work into cancellable chunks or hand the
//  cancellation to the API you are calling.
//

import Foundation

enum AP04CancellationSolution {
    static func process(count: Int = 1_000) async -> Int {
        var done = 0
        for _ in 0..<count {
            if Task.isCancelled { break }
            await Task.yield()
            done += 1
        }
        return done
    }

    /// The throwing style, for functions that already propagate errors.
    static func processThrowing(count: Int = 1_000) async throws -> Int {
        var done = 0
        for _ in 0..<count {
            try Task.checkCancellation()
            await Task.yield()
            done += 1
        }
        return done
    }
}
