//
//  03_ActorReentrancySolution.swift
//  ApplePrep / 01-Concurrency / Solutions
//
//  Two valid fixes. Know both; the trade-off is what gets graded.
//
//  A. Reserve before suspending. Deduct before the `await`. State stays
//     consistent across reentrancy, and rollback on failure is explicit.
//  B. Re-validate after every suspension point. Keep the check, but repeat it
//     after the await. Cheaper when the awaited work may fail and you do not
//     want to hold the funds.
//
//  The wrong answer is "an actor makes it thread-safe", full stop. It makes
//  each step atomic; it does not make a multi-step operation atomic.
//

import Foundation

actor AP03AccountSolution {
    private(set) var balance: Int

    init(balance: Int) {
        self.balance = balance
    }

    /// A: reserve first, then do the slow part.
    func withdraw(_ amount: Int) async -> Bool {
        guard balance >= amount else { return false }

        balance -= amount          // reservation, before the suspension point
        await Task.yield()         // the real code awaits authorisation here
        return true
    }

    /// B: check again after the suspension point, with an explicit rollback.
    func withdrawRevalidating(_ amount: Int) async -> Bool {
        guard balance >= amount else { return false }

        let before = balance
        await Task.yield()

        guard balance == before, balance >= amount else { return false }
        balance -= amount
        return true
    }
}
