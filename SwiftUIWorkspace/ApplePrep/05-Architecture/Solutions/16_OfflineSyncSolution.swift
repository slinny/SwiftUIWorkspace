//
//  16_OfflineSyncSolution.swift
//  ApplePrep / 05-Architecture / Solutions
//
//  Last write wins per mutation id, so replaying the same id is a no-op rather
//  than an increment. That is the client half. The server half is an
//  idempotency key on the request, because two devices can both replay.
//
//  The follow-up you should expect: "what if two devices edit the same field
//  offline?" Either last-write-wins with a server timestamp, or a field-level
//  merge with a vector clock. Say which one your app can tolerate.
//

import Foundation

enum AP16OfflineSyncSolution {
    static func apply(
        _ mutations: [AP16Mutation],
        to existing: [String: Int]
    ) -> [String: Int] {
        var state = existing
        for mutation in mutations {
            state[mutation.id] = mutation.value
        }
        return state
    }

    /// Order-preserving dedupe, for a queue where the newest id must win.
    static func dedupe(_ mutations: [AP16Mutation]) -> [AP16Mutation] {
        var seen: [String: Int] = [:]
        var order: [String] = []

        for mutation in mutations {
            if seen[mutation.id] == nil { order.append(mutation.id) }
            seen[mutation.id] = mutation.value
        }

        return order.compactMap { id in
            seen[id].map { AP16Mutation(id: id, value: $0) }
        }
    }
}
