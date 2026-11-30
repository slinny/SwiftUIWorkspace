//
//  15_TestableViewModelSolution.swift
//  ApplePrep / 05-Architecture / Solutions
//
//  The protocol lives at the boundary, the view model depends on the
//  abstraction, and the live client conforms to it. Nothing about the view
//  changes — it still calls `load()`.
//
//  Why not just use a closure? A closure is fine and lighter. A protocol earns
//  its keep when the boundary has several methods, or when you want the mock
//  to be shared and named.
//

import Combine
import Foundation

protocol AP15FeedLoading {
    func load() async throws -> [String]
}

extension AP15FeedClient: AP15FeedLoading {}

@MainActor
final class AP15FeedViewModel: ObservableObject {
    @Published private(set) var items: [String] = []
    @Published private(set) var errorText: String?

    private let loader: AP15FeedLoading

    init(loader: AP15FeedLoading) {
        self.loader = loader
    }

    convenience init() {
        self.init(loader: AP15FeedClient())
    }

    func load() async {
        errorText = nil
        do {
            items = try await loader.load()
        } catch {
            errorText = "Something went wrong."
        }
    }
}
