//
//  08_UnownedCrashSolution.swift
//  ApplePrep / 02-MemoryARC / Solutions
//
//  `weak var parent: AP08ParentSolution?` plus optional chaining. The accessor
//  becomes `String?`, which forces every caller to think about the parent
//  being gone — that is the point, not a nuisance.
//
//  Keep `unowned` when the child's lifetime is strictly inside the parent's
//  (a node inside a tree, an index inside a collection). Use `weak` when the
//  relationship is a back-reference that can outlive the target.
//

import Foundation

final class AP08ParentSolution {
    let name: String
    init(name: String) { self.name = name }
}

final class AP08ChildSolution {
    weak var parent: AP08ParentSolution?

    init(parent: AP08ParentSolution) {
        self.parent = parent
    }

    func parentName() -> String? {
        parent?.name
    }
}
