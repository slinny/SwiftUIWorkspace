import Foundation
import Observation

enum SLResponse: String, CaseIterable, Sendable {
    case success, empty, failure
}

struct SLRequest: Equatable, Sendable {
    var query = ""
    var favorites: Set<Int>?
    var byPrice = false
    var response = SLResponse.success
}

struct SLPage: Sendable {
    let products: [SLProduct]
    let hasMore: Bool
}

struct SLService: Sendable {
    var products = SLProduct.make(87)
    var delay: Duration = .milliseconds(550)

    func page(_ request: SLRequest, offset: Int) async throws -> SLPage {
        try await Task.sleep(for: delay)
        try Task.checkCancellation()
        switch request.response {
        case .failure: throw URLError(.notConnectedToInternet)
        case .empty: return SLPage(products: [], hasMore: false)
        case .success: break
        }
        // Filtering after slicing could hide matches on later pages.
        var matches = products.filter { item in
            (request.favorites?.contains(item.id) ?? true)
                && (request.query.isEmpty
                    || item.name.localizedCaseInsensitiveContains(request.query))
        }
        if request.byPrice {
            matches.sort { ($0.price, $0.id) < ($1.price, $1.id) }
        }
        let rows = Array(matches.dropFirst(offset).prefix(20))
        return SLPage(products: rows, hasMore: offset + rows.count < matches.count)
    }
}

@MainActor @Observable
final class SLPager {
    private(set) var products: [SLProduct] = []
    private(set) var loading = false
    private(set) var failed = false
    private(set) var hasMore = true
    private(set) var request = SLRequest()
    private var generation = 0
    private var offset = 0
    private let service: SLService
    var failNext = false

    init(service: SLService = SLService()) { self.service = service }

    func reset(_ newRequest: SLRequest) async {
        // Invalidate even a response that ignores cancellation.
        generation += 1
        request = newRequest
        products = []
        offset = 0
        hasMore = true
        loading = false
        await next()
    }

    func next() async {
        guard hasMore, !loading else { return }
        let ticket = generation
        loading = true
        failed = false
        defer { if ticket == generation { loading = false } }
        var input = request
        if failNext {
            input.response = .failure
            failNext = false
        }
        do {
            let page = try await service.page(input, offset: offset)
            try Task.checkCancellation()
            guard ticket == generation else { return }
            var seen = Set(products.map(\.id))
            products.append(contentsOf: page.products.filter { seen.insert($0.id).inserted })
            // Advance by the raw server count even if a page overlapped.
            offset += page.products.count
            hasMore = page.hasMore && !page.products.isEmpty
        } catch {
            if ticket == generation && !Task.isCancelled { failed = true }
        }
    }
}
