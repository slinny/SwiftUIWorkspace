//
//  08_UnownedCrashPractice.swift
//  ApplePrep / 02-MemoryARC
//
//  WHY THIS DRILL
//  `unowned` is a promise that the referenced object outlives this one.
//  Break the promise and you get a use-after-free crash, not a nil. This is
//  the follow-up to "weak vs unowned" that separates memorisation from
//  understanding.
//
//  PROMPT
//  `parentName()` crashes if the parent was released first. Make the accessor
//  return nil instead, and explain why `unowned` was legal in the first place
//  (or was it?).
//

import Foundation

final class AP08ParentPractice {
    let name: String
    init(name: String) { self.name = name }
}

final class AP08ChildPractice {
    /* starter code with error

    unowned let parent: AP08ParentPractice

    */

    init(parent: AP08ParentPractice) {
        // TODO: store the parent without trapping when it is released.
    }

    func parentName() -> String {
        // TODO: return nil when the parent is gone (change the return type if needed).
        ""
    }
}
