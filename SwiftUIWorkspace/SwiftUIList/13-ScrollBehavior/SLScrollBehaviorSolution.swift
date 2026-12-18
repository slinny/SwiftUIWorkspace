import SwiftUI

// ScrollViewReader can address a row by ID. A saved offset goes stale after reordering.
struct SLScrollBehaviorSolution: View {
    private static let products = SLProduct.make(80)
    @SceneStorage("list.lesson.bookmark") private var bookmark = 1
    var body: some View {
        ScrollViewReader { proxy in
            VStack {
                HStack {
                    // 1. Target the IDs supplied by List.
                    Button("First") { proxy.scrollTo(1, anchor: .top) }
                    Spacer()
                    Button("Restore #\(bookmark)") { proxy.scrollTo(bookmark, anchor: .center) }
                    Spacer()
                    Button("Last") { proxy.scrollTo(80, anchor: .bottom) }
                }.padding(.horizontal)
                List(Self.products) { item in
                    // 2. A bookmark belongs to this scene.
                    Button {
                        bookmark = item.id
                    } label: {
                        Label(
                            "\(item.id) · \(item.name)",
                            systemImage: item.id == bookmark ? "bookmark.fill" : "bookmark")
                    }
                }
                // 3. Wait until the list has entered the hierarchy.
                .onAppear { proxy.scrollTo(bookmark, anchor: .center) }
            }
        }
    }
}

#Preview { NavigationStack { SLScrollBehaviorSolution() } }
