//
//  06_StrongDelegateSolution.swift
//  ApplePrep / 02-MemoryARC / Solutions
//
//  `weak var` requires an optional and a class-bound protocol. `AnyObject`
//  on AP06Updating is what makes the protocol class-bound; without it the
//  compiler will not let you write `weak`.
//
//  The other half of the answer: who is responsible for clearing the delegate?
//  Weak handles deallocation. It does not handle a delegate that is alive but
//  no longer interested, which is a separate bug.
//

import Foundation

final class AP06ServiceSolution {
    weak var delegate: AP06Updating?

    func notify() {
        delegate?.didUpdate()
    }
}
