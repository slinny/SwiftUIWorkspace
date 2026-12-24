import SwiftUI

struct ListLesson: Identifiable {
    let id: Int
    let title, group, icon: String
    let steps: [String]
    let hint: String
    static let all = [
        ListLesson(
            id: 1, title: "List basics", group: "Fundamentals", icon: "list.bullet",
            steps: [
                "Show a fixed summary above six products.", "Render each name using a stable ID.",
                "Switch between plain and grouped styles.",
            ],
            hint:
                "ForEach can share a List with a fixed row. Keep identity independent of display text."
        ),
        ListLesson(
            id: 2, title: "Custom rows", group: "Fundamentals", icon: "rectangle.grid.1x2",
            steps: [
                "Extract a reusable product row.", "Lay out a symbol, name, category and price.",
                "Customize spacing, background and separators.",
            ], hint: "A row accepts one value. Let the parent decide list-specific decoration."),
        ListLesson(
            id: 3, title: "Sections", group: "Fundamentals", icon: "rectangle.split.3x1",
            steps: [
                "Group products by category.", "Sort section keys alphabetically.",
                "Show counts in section footers.",
            ],
            hint: "Dictionary iteration has no display order guarantee. Sort the keys explicitly."),
        ListLesson(
            id: 4, title: "Navigation", group: "Fundamentals", icon: "arrow.right.circle",
            steps: [
                "Link each row to its product ID.", "Resolve the ID in a destination.",
                "Handle a missing item gracefully.",
            ],
            hint:
                "The preview and showcase already supply a NavigationStack. Register destinations outside lazy rows."
        ),
        ListLesson(
            id: 5, title: "Selection", group: "Fundamentals", icon: "checkmark.circle",
            steps: [
                "Allow one selection in normal mode.", "Allow multiple IDs while editing.",
                "Display the count and clear selection.",
            ],
            hint:
                "Use the same ID type as the row tag. Keep the edit mode and selection consistent."),
        ListLesson(
            id: 6, title: "Editing and swipe actions", group: "Interactions", icon: "pencil",
            steps: [
                "Insert a new product with a unique ID.",
                "Support dragging and confirmed deletion.", "Add a leading favorite action.",
            ],
            hint:
                "Capture IDs before asking for confirmation. Offsets describe only the current order."
        ),
        ListLesson(
            id: 7, title: "Search and filter", group: "Interactions", icon: "magnifyingglass",
            steps: [
                "Debounce text input by 300 ms.", "Combine category scope with a name match.",
                "Offer completions and an empty state.",
            ],
            hint:
                "A task keyed by the query cancels stale work. Avoid swallowing cancellation and applying old text."
        ),
        ListLesson(
            id: 8, title: "Sorting", group: "Interactions", icon: "arrow.up.arrow.down",
            steps: [
                "Sort by price, name or date.", "Reverse direction without mutating the source.",
                "Break ties consistently by ID.",
            ], hint: "Use a strict comparison. Equal values must never compare before themselves."),
        ListLesson(
            id: 9, title: "Expandable groups", group: "Interactions", icon: "chevron.down.circle",
            steps: [
                "Build a category and product hierarchy.", "Expand each group independently.",
                "Add Expand All and Collapse All.",
            ], hint: "Store expansion by category so changing one group leaves the others alone."),
        ListLesson(
            id: 10, title: "Inline editing", group: "Interactions", icon: "keyboard",
            steps: [
                "Bind a name and favorite toggle to each row.", "Move keyboard focus by ID.",
                "Dismiss the keyboard and flag blank names.",
            ],
            hint:
                "Bindings write through to the collection. A copied value can drift away from its source."
        ),
        ListLesson(
            id: 11, title: "Loading and retry", group: "Advanced", icon: "arrow.clockwise",
            steps: [
                "Load products asynchronously.", "Show progress, empty, failure and retry states.",
                "Support refresh and cancellation.",
            ],
            hint:
                "Model mutually exclusive states together. Cancellation should never show an error alert."
        ),
        ListLesson(
            id: 12, title: "Pagination", group: "Advanced", icon: "ellipsis.circle",
            steps: [
                "Fetch 20 items and prefetch near the end.",
                "Guard duplicate requests and stop at the last page.",
                "Refresh safely and retry a failed page.",
            ],
            hint:
                "Treat a page as committed only after success. A newer refresh must win over old work."
        ),
        ListLesson(
            id: 13, title: "Scroll and restore", group: "Advanced", icon: "arrow.up.and.down",
            steps: [
                "Jump to the first and last rows.", "Bookmark any visible product.",
                "Restore the saved ID on demand and on return.",
            ],
            hint:
                "ScrollViewReader can address a row by ID. A saved offset goes stale after reordering."
        ),
        ListLesson(
            id: 14, title: "Animated changes", group: "Advanced", icon: "sparkles",
            steps: [
                "Animate insertions and deletions.", "Move the last product to the front.",
                "Honor Reduce Motion.",
            ], hint: "Animate the mutation so the list can match old and new IDs."),
        ListLesson(
            id: 15, title: "Row identity", group: "Advanced", icon: "person.text.rectangle",
            steps: [
                "Give each row a local counter.", "Reverse the order using positional identity.",
                "Compare with stable product identity.",
            ],
            hint:
                "State belongs to a view identity. An array position can point to a different product after sorting."
        ),
        ListLesson(
            id: 16, title: "Large lists", group: "Engineering", icon: "speedometer",
            steps: [
                "Prepare 10,000 products off the main actor.",
                "Compare repeated sorting with a prepared snapshot.",
                "Trigger unrelated updates and measure them.",
            ], hint: "Cache expensive derived data when inputs change. Keep row construction cheap."
        ),
        ListLesson(
            id: 17, title: "Accessible rows", group: "Engineering", icon: "ear",
            steps: [
                "Adapt layout to Dynamic Type.",
                "Provide a spoken label, value and favorite action.",
                "Keep the action usable without a swipe.",
            ], hint: "A single button with a clear value can replace several ambiguous focus stops."
        ),
        ListLesson(
            id: 18, title: "List vs LazyVStack", group: "Engineering", icon: "square.stack",
            steps: [
                "Render the same products with both containers.",
                "Support native swipe deletion in List.",
                "Provide a visible delete control and custom spacing in the stack.",
            ],
            hint:
                "List provides editing conventions. A scroll view gives direct control over layout."
        ),
        ListLesson(
            id: 19, title: "Testing a list", group: "Engineering", icon: "checklist",
            steps: [
                "Inject a mock product loader.", "Delete a filtered result by ID.",
                "Verify success, empty and failure outcomes.",
            ],
            hint:
                "Build deterministic fixtures and assert observable results. An index from filtered rows can target the wrong original product."
        ),
        ListLesson(
            id: 20, title: "Product catalog", group: "Final project", icon: "bag",
            steps: [
                "Search, filter and sort the full catalog before paging.",
                "Group results, load images and open product details.",
                "Persist favorites and handle retry, refresh and cancellation.",
            ],
            hint:
                "Use one source of truth for favorites. Include every filter in the request identity so old pages cannot mix with new results."
        ),
    ]
}

struct ListShowcaseView: View {
    @State private var search = ""
    var body: some View {
        NavigationStack {
            List {
                ForEach(
                    ["Fundamentals", "Interactions", "Advanced", "Engineering", "Final project"],
                    id: \.self
                ) { group in
                    let matches = ListLesson.all.filter {
                        $0.group == group
                            && (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)
                                || String($0.id) == search)
                    }
                    if !matches.isEmpty {
                        Section(group) {
                            ForEach(matches) { lesson in
                                NavigationLink {
                                    ListLessonScreen(lesson: lesson)
                                } label: {
                                    Label("\(lesson.id). \(lesson.title)", systemImage: lesson.icon)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("SwiftUI List")
            .searchable(text: $search, prompt: "Lesson name or number")
        }
    }
}

struct ListLessonScreen: View {
    let lesson: ListLesson
    @State private var solution: Bool

    init(lesson: ListLesson, solution: Bool = false) {
        self.lesson = lesson
        _solution = State(initialValue: solution)
    }

    @State private var guide = false
    var body: some View {
        example
            .safeAreaInset(edge: .top) {
                if #available(iOS 27.0, *) {
                    Picker("Mode", selection: $solution) {
                        Text("Practice").tag(false)
                        Text("Solution").tag(true)
                    }.pickerStyle(.tabs).padding(.horizontal).padding(.vertical, 6).background(
                        .bar)
                } else {
                    Picker("Mode", selection: $solution) {
                        Text("Practice").tag(false)
                        Text("Solution").tag(true)
                    }.pickerStyle(.segmented).padding(.horizontal).padding(.vertical, 6).background(
                        .bar)
                }
            }
            .navigationTitle(lesson.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Lesson guide", systemImage: "book") { guide = true }
                }
            }
            .sheet(isPresented: $guide) {
                NavigationStack {
                    List {
                        Section(lesson.group) { ForEach(lesson.steps, id: \.self) { Text($0) } }
                        DisclosureGroup("Hint") { Text(lesson.hint) }
                    }.navigationTitle(lesson.title).toolbar { Button("Done") { guide = false } }
                }.presentationDetents([.medium, .large])
            }
    }
    @ViewBuilder private var example: some View {
        switch lesson.id {
        case 1: if solution { SLBasicsSolution() } else { SLBasicsPractice() }
        case 2: if solution { SLCustomRowsSolution() } else { SLCustomRowsPractice() }
        case 3: if solution { SLSectionsSolution() } else { SLSectionsPractice() }
        case 4: if solution { SLNavigationSolution() } else { SLNavigationPractice() }
        case 5: if solution { SLSelectionSolution() } else { SLSelectionPractice() }
        case 6: if solution { SLEditingSolution() } else { SLEditingPractice() }
        case 7: if solution { SLSearchAndFilterSolution() } else { SLSearchAndFilterPractice() }
        case 8: if solution { SLSortingSolution() } else { SLSortingPractice() }
        case 9: if solution { SLExpandableListSolution() } else { SLExpandableListPractice() }
        case 10: if solution { SLEditableRowsSolution() } else { SLEditableRowsPractice() }
        case 11: if solution { SLAsyncLoadingSolution() } else { SLAsyncLoadingPractice() }
        case 12: if solution { SLPaginationSolution() } else { SLPaginationPractice() }
        case 13: if solution { SLScrollBehaviorSolution() } else { SLScrollBehaviorPractice() }
        case 14: if solution { SLAnimationsSolution() } else { SLAnimationsPractice() }
        case 15: if solution { SLIdentityAndStateSolution() } else { SLIdentityAndStatePractice() }
        case 16: if solution { SLPerformanceSolution() } else { SLPerformancePractice() }
        case 17: if solution { SLAccessibilitySolution() } else { SLAccessibilityPractice() }
        case 18: if solution { SLListVsLazyVStackSolution() } else { SLListVsLazyVStackPractice() }
        case 19: if solution { SLTestingSolution() } else { SLTestingPractice() }
        case 20: if solution { SLRealWorldExampleSolution() } else { SLRealWorldExamplePractice() }
        default: EmptyView()
        }
    }
}

#Preview { ListShowcaseView() }
