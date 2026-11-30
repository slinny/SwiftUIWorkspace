# 03 — SwiftUI and UIKit behaviour

Three drills on ownership and identity, which is where SwiftUI interviews
actually go.

| File | Bug | What you should say |
|---|---|---|
| `09_StateOwnershipPractice` | Model created in the view's initialiser | `@StateObject` owns; `@ObservedObject` observes |
| `10_ListIdentityPractice` | `UUID()` per render | Stable, data-derived ids; duplicate ids silently drop rows |
| `11_MainActorUIPractice` | Write from a background task | Hop the mutation, or isolate the store |

The views are preview-verified. The ownership decision is also exposed as a
function (`model(for:)`, `rows(from:)`, `update(_:to:)`) so XCTest can assert
it. That split is a fair description of what is testable in SwiftUI.
