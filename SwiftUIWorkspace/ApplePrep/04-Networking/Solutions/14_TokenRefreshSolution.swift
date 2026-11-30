//
//  14_TokenRefreshSolution.swift
//  ApplePrep / 04-Networking / Solutions
//
//  Single-flight: the first caller starts the refresh and stores the Task;
//  every caller that arrives while it is in flight awaits the same Task. When
//  it completes, the token is cached and later callers never start a refresh.
//
//  This is the actor version. In a pre-async codebase the same shape is a
//  serial queue plus a captured completion array.
//
//  The subtle part: `Task { }` inside an actor inherits the actor's isolation,
//  so the mutation of `refreshes` and `token` is safe without another lock.
//

import Foundation

actor AP14TokenStoreSolution {
    private var token: String?
    private var refreshTask: Task<String, Never>?
    private(set) var refreshes = 0

    func validToken() async -> String {
        if let token { return token }
        if let refreshTask { return await refreshTask.value }

        let task = Task { () -> String in
            self.refreshes += 1
            await Task.yield()          // stands in for the network call
            let value = "token-\(self.refreshes)"
            self.token = value
            self.refreshTask = nil
            return value
        }

        refreshTask = task
        return await task.value
    }

    /// For the "token expired" path: clear it, then refresh once.
    func invalidate() {
        token = nil
        refreshTask?.cancel()
        refreshTask = nil
    }
}
