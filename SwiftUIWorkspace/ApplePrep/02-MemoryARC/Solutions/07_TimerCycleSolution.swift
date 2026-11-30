//
//  07_TimerCycleSolution.swift
//  ApplePrep / 02-MemoryARC / Solutions
//
//  Two changes, and both matter:
//  • `[weak self]` in the handler breaks the cycle.
//  • An explicit `stop()` invalidates the token, because a repeating timer
//    keeps firing after its owner is gone if somebody else owns the run loop.
//
//  `deinit` cannot save you here when the timer retains the owner: deinit is
//  what never runs. The fix has to come from the owner's lifecycle (view
//  disappearing, scene phase change), not from deinit.
//

import Foundation

final class AP07TickerSolution {
    final class Token {
        var handler: (() -> Void)?
        func invalidate() { handler = nil }
    }

    private var token: Token?
    private(set) var ticks = 0

    func start() {
        stop()
        let token = Token()
        token.handler = { [weak self] in
            self?.ticks += 1
        }
        self.token = token
    }

    func stop() {
        token?.invalidate()
        token = nil
    }

    func tickNow() {
        token?.handler?()
    }

    deinit {
        token?.invalidate()
    }
}
