//
//  06_StrongDelegatePractice.swift
//  ApplePrep / 02-MemoryARC
//
//  WHY THIS DRILL
//  Delegates are `weak` by convention, and the reason is a cycle: the owner
//  retains the service, the service retains the delegate, the delegate is
//  usually the owner. Candidates who declare `var delegate` strongly fail on
//  the follow-up rather than the first answer.
//
//  PROMPT
//  Make it impossible for the delegate to be kept alive by the service,
//  without changing the protocol's call sites.
//

import Foundation

protocol AP06Updating: AnyObject {
    func didUpdate()
}

final class AP06ServicePractice {
    /* starter code with error

    var delegate: AP06Updating?

    */

    // TODO: declare the delegate so it cannot retain its owner.
    func notify() {
        // TODO: forward to the delegate once it exists.
    }
}
