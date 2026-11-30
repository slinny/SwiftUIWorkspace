//
//  05_ClosureCycleSolution.swift
//  ApplePrep / 02-MemoryARC / Solutions
//
//  `[weak self]` breaks the cycle. The guard is not optional: the closure
//  outlives the owner in exactly the case you are trying to fix.
//
//  When to keep a strong capture on purpose: when the closure and the object
//  have the same lifetime, for example a stored transform that is only called
//  while the object is alive. Say that out loud — "always weak self" is a tell.
//

import Foundation

final class AP05OwnerSolution {
    private(set) var events: [String] = []
    var onEvent: (() -> Void)?

    func start() {
        onEvent = { [weak self] in
            guard let self else { return }
            self.events.append("tick")
        }
    }

    func fire() {
        onEvent?()
    }

    deinit {
        // If this line runs in your test, the fix worked.
    }
}
