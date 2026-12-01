//
//  03_ActorReentrancyPractice.swift
//  ApplePrep / 01-Concurrency
//
//  WHY THIS DRILL
//  An actor makes each method atomic *up to a suspension point*. Everything
//  after an `await` runs in a world where another task may have changed your
//  state. This is the follow-up a senior candidate gets after "explain actors":
//  "an actor method awaits halfway through — what can go wrong?"
//
//  PROMPT
//  `withdraw` checks the balance, yields, then deducts. Five concurrent
//  withdrawals of 30 from a balance of 100 should allow three. They do not.
//  Fix it without removing the `await` (the real code awaits a network call).
//

import Foundation

actor AP03AccountPractice {
    private(set) var balance: Int

    init(balance: Int) {
        self.balance = balance
    }

    /* starter code with error

    func withdraw(_ amount: Int) async -> Bool {
        guard balance >= amount else { return false }

        // In the real code this is a ledger write or an authorisation call.
        await Task.yield()

        balance -= amount
        return true
    }

    */

    func withdraw(_ amount: Int) async -> Bool {
        // TODO: keep the balance correct across the suspension point.
        false
    }
}
