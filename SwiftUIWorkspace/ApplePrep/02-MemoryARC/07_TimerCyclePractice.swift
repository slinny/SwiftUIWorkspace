//
//  07_TimerCyclePractice.swift
//  ApplePrep / 02-MemoryARC
//
//  WHY THIS DRILL
//  The timer variant is the one people miss, because the cycle is not in
//  their code: a repeating timer retains its target, the target owns the
//  timer, and `deinit` never runs — so even the `invalidate()` in `deinit`
//  is useless. The token here stands in for a Timer or CADisplayLink.
//
//  PROMPT
//  `start()` installs a repeating tick. The owner never deallocates. Fix it,
//  and make sure the ticker is actually invalidated when the owner goes away.
//

import Foundation

final class AP07TickerPractice {
    /// Stands in for Timer/CADisplayLink: a source that retains its handler.
    final class Token {
        var handler: (() -> Void)?
        func invalidate() { handler = nil }
    }

    private var token: Token?
    private(set) var ticks = 0

    /* starter code with error

    func start() {
        let token = Token()
        token.handler = {
            self.ticks += 1
        }
        self.token = token
    }

    */

    func start() {
        // TODO: install the handler without retaining the owner.
        self.token = Token()
        self.token?.handler = { [weak self] in
            self?.ticks += 1
        }
    }

    func tickNow() {
        token?.handler?()
    }
}
