//
//  14_TokenRefreshPractice.swift
//  ApplePrep / 04-Networking
//
//  WHY THIS DRILL
//  Five requests get a 401 at once. Each one refreshes the token. You have a
//  refresh storm, and the last refresh invalidates the token the earlier
//  requests already started using.
//
//  PROMPT
//  `validToken()` refreshes on every call. Make concurrent callers share one
//  refresh, and make sure a completed refresh is reused by the next caller.
//

import Foundation

actor AP14TokenStorePractice {
    private(set) var refreshes = 0

    /* starter code with error

    func validToken() async -> String {
        refreshes += 1
        await Task.yield()
        return "token-\(refreshes)"
    }

    */

    func validToken() async -> String {
        // TODO: single-flight the refresh and cache the result.
        ""
    }
}
