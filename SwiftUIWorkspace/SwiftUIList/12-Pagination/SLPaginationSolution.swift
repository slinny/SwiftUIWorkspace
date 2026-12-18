import SwiftUI

// Treat a page as committed only after success. A newer refresh must win over old work.
struct SLPaginationSolution: View {
    @State private var pager = SLPager()
    @State private var trigger = 0
    var body: some View {
        @Bindable var model = pager
        List {
            Toggle("Fail next request", isOn: $model.failNext)
            ForEach(pager.products) { item in
                Text(item.name).onAppear {
                    // 1. Start five rows early. The task belongs to the screen,
                    // so recycling this row won't cancel the page.
                    if item.id == pager.products.suffix(5).first?.id && !pager.failed
                        && pager.hasMore && !pager.loading
                    {
                        trigger += 1
                    }
                }
            }
            // 2. The pager guards concurrent calls and remembers the offset.
            if pager.failed {
                Button("Retry page") {
                    trigger += 1
                }
            } else if pager.loading {
                ProgressView("Loading page")
            } else if !pager.hasMore {
                Text("All \(pager.products.count) products loaded")
            } else {
                Button("Load more") { trigger += 1 }
            }
        }
        .task(id: trigger) {
            await pager.next()
        }
        // 3. A reset invalidates old page responses.
        .refreshable { await pager.reset(SLRequest()) }
    }
}

#Preview { NavigationStack { SLPaginationSolution() } }
