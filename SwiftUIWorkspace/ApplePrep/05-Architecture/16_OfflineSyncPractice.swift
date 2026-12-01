//
//  16_OfflineSyncPractice.swift
//  ApplePrep / 05-Architecture
//
//  WHY THIS DRILL
//  Mobile system design at Apple stays on-device: cache, queue, replay,
//  reconcile. The failure that gets caught in the interview is replaying a
//  queued mutation twice and double-counting it.
//
//  PROMPT
//  `apply` replays a queue of mutations collected while offline. The same
//  mutation can be replayed after a crash. Make replay idempotent and say what
//  you would send to the server to make it idempotent there too.
//

import Foundation

struct AP16Mutation: Equatable {
    let id: String
    let value: Int
}

enum AP16OfflineSyncPractice {
    /* starter code with error

    static func apply(
        _ mutations: [AP16Mutation],
        to existing: [String: Int]
    ) -> [String: Int] {
        var state = existing
        for mutation in mutations {
            state[mutation.id, default: 0] += mutation.value
        }
        return state
    }

    */

    static func apply(
        _ mutations: [AP16Mutation],
        to existing: [String: Int]
    ) -> [String: Int] {
        // TODO: replay idempotently.
        existing
    }
}
