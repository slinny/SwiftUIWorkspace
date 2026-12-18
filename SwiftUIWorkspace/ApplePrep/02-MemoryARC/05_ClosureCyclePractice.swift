//
//  05_ClosureCyclePractice.swift
//  ApplePrep / 02-MemoryARC
//
//  WHY THIS DRILL
//  ARC and retain cycles are named in Apple's iOS postings and in every
//  reported iOS loop. The closure case is the one that still gets shipped:
//  an object stores a closure that touches `self`.
//
//  PROMPT
//  `start()` installs a handler that mutates the owner. The owner never
//  deallocates. Fix it, and say when you would keep the strong capture.
//

import Foundation

final class AP05OwnerPractice {
    private(set) var events: [String] = []
    var onEvent: (() -> Void)?

    /* starter code with error

    func start() {
        // self -> onEvent -> self
        onEvent = {
            self.events.append("tick")
        }
    }

    */

    func start() {
        // TODO: install a handler that does not retain the owner.
        onEvent = { [weak self] in
            self?.events.append("tick")
        }
    }

    func fire() {
        onEvent?()
    }
}
