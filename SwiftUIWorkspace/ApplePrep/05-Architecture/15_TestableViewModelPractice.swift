//
//  15_TestableViewModelPractice.swift
//  ApplePrep / 05-Architecture
//
//  WHY THIS DRILL
//  "How would you make this testable?" is a standard follow-up in iOS loops,
//  and Apple's own postings ask for public API design and testing. The usual
//  answer is a protocol at the boundary and an injected dependency.
//
//  PROMPT
//  The view model constructs its own network client, so it cannot be tested
//  without a network. Invert the dependency without changing the view's call
//  site, then write the test that becomes possible.
//

import Combine
import Foundation

struct AP15FeedClient {
    func load() async throws -> [String] {
        // Real implementation would use URLSession.
        ["Wallet", "Health"]
    }
}

@MainActor
final class AP15FeedViewModelPractice: ObservableObject {
    @Published private(set) var items: [String] = []
    @Published private(set) var errorText: String?

    /* starter code with error

    private let client = AP15FeedClient()

    func load() async {
        do {
            items = try await client.load()
        } catch {
            errorText = "Something went wrong."
        }
    }

    */

    func load() async {
        // TODO: depend on an abstraction so a mock can be injected.
    }
}
