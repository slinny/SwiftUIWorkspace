import SwiftUI
import XCTest

@testable import SwiftUIWorkspace

@MainActor
final class SwiftUIListTests: XCTestCase {
    func testEveryLessonCanLayOutInBothModes() async {
        XCTAssertEqual(ListLesson.all.map(\.id), Array(1...20))
        for lesson in ListLesson.all {
            for solution in [false, true] {
                print("Measuring \(lesson.title), solution = \(solution)")
                autoreleasepool {
                    let screen = NavigationStack {
                        ListLessonScreen(lesson: lesson, solution: solution)
                    }
                    let host = UIHostingController(rootView: screen)
                    // SwiftUI may draw without exposing UIKit child views.
                    // Measure the public layout result for an iPhone-sized proposal.
                    let proposal = CGSize(width: 390, height: 844)
                    let size = host.sizeThatFits(in: proposal)
                    XCTAssertGreaterThan(size.width, 0, lesson.title)
                    XCTAssertGreaterThan(size.height, 0, lesson.title)
                    XCTAssertTrue(size.width.isFinite && size.height.isFinite, lesson.title)
                    host.view.frame = CGRect(origin: .zero, size: proposal)
                    host.view.layoutIfNeeded()
                }
                await Task.yield()
            }
        }
    }

    func testCancelledRequestLeavesPagerReadyToRetry() async {
        let pager = SLPager(service: SLService(delay: .milliseconds(10)))
        let task = Task { await pager.next() }
        task.cancel()
        await task.value
        XCTAssertTrue(pager.products.isEmpty)
        XCTAssertFalse(pager.failed)
        XCTAssertFalse(pager.loading)
        await pager.next()
        XCTAssertEqual(pager.products.count, 20)
    }

    func testFilteredDeletionPreservesFirstProduct() async {
        let model = SLTestModel()
        await model.reload { SLProduct.sample }
        model.query = "lamp"
        model.delete(IndexSet(integer: 0))
        XCTAssertEqual(model.products.first?.id, 1)
        XCTAssertFalse(model.products.contains { $0.id == 2 })
        XCTAssertEqual(model.visible.map(\.id), [8])
    }

    func testFailureAndEmptyRetry() async {
        let model = SLTestModel()
        await model.reload { throw URLError(.timedOut) }
        XCTAssertTrue(model.failed)
        await model.reload { [] }
        XCTAssertFalse(model.failed)
        XCTAssertTrue(model.products.isEmpty)
    }

    func testPageFailureRetryAndEnd() async {
        let pager = SLPager(service: SLService(products: SLProduct.make(23), delay: .zero))
        await pager.next()
        XCTAssertEqual(pager.products.count, 20)
        pager.failNext = true
        await pager.next()
        XCTAssertTrue(pager.failed)
        XCTAssertEqual(pager.products.count, 20)
        await pager.next()
        await pager.next()
        XCTAssertFalse(pager.hasMore)
        XCTAssertFalse(pager.failed)
        XCTAssertEqual(pager.products.map(\.id), Array(1...23))
    }

    func testCatalogFiltersBeforePaging() async {
        let pager = SLPager(service: SLService(delay: .zero))
        await pager.reset(SLRequest(query: "LAMP", favorites: [1, 26, 32], byPrice: true))
        XCTAssertEqual(pager.products.map(\.id), [26, 32])
        XCTAssertFalse(pager.hasMore)
    }

    func testOverlappingPagesAndDuplicateTriggers() async {
        let rows = SLProduct.make(21)
        let pager = SLPager(
            service: SLService(
                products: Array(rows.prefix(20)) + [rows[19], rows[20]], delay: .milliseconds(10)))
        let first = Task { await pager.next() }
        while !pager.loading && pager.products.isEmpty { await Task.yield() }
        await pager.next()
        await first.value
        XCTAssertEqual(pager.products.count, 20)
        await pager.next()
        XCTAssertEqual(pager.products, rows)
    }

    func testRefreshSupersedesAnOldPage() async {
        let pager = SLPager(service: SLService(delay: .milliseconds(10)))
        let old = Task { await pager.next() }
        while !pager.loading && pager.products.isEmpty { await Task.yield() }
        await pager.reset(SLRequest(favorites: [47]))
        await old.value
        XCTAssertEqual(pager.products.map(\.id), [47])
    }
}
