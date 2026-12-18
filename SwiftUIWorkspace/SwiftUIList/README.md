# SwiftUI List workbook

Preview **ListShowcaseView** or add `--list-demo` under Run → Arguments in the SwiftUIWorkspace scheme. The normal launch screen stays unchanged. Each file also has a standalone preview with its own navigation stack.

Start in Practice. Replace the starter sections as you complete each TODO. Use the book button for a hint. Switching modes resets local view state, so keep your edits in the practice source. Compare against Solution, then try the bonus. Lessons use iOS 17.5 APIs and deterministic sample products. Only the optional catalog thumbnails need internet access.

1. [List basics](01-Basics/README.md)
2. [Custom rows](02-CustomRows/README.md)
3. [Sections](03-Sections/README.md)
4. [Navigation](04-Navigation/README.md)
5. [Selection](05-Selection/README.md)
6. [Editing and swipe actions](06-Editing/README.md)
7. [Search and filter](07-SearchAndFilter/README.md)
8. [Sorting](08-Sorting/README.md)
9. [Expandable groups](09-ExpandableList/README.md)
10. [Inline editing](10-EditableRows/README.md)
11. [Loading and retry](11-AsyncLoading/README.md)
12. [Pagination](12-Pagination/README.md)
13. [Scroll and restore](13-ScrollBehavior/README.md)
14. [Animated changes](14-Animations/README.md)
15. [Row identity](15-IdentityAndState/README.md)
16. [Large lists](16-Performance/README.md)
17. [Accessible rows](17-Accessibility/README.md)
18. [List vs LazyVStack](18-ListVsLazyVStack/README.md)
19. [Testing a list](19-Testing/README.md)
20. [Product catalog](20-RealWorldExample/README.md)

## Verification

Run SwiftUIListTests in the test navigator. For an interaction check, open lesson 19 → Solution, search for Lamp, delete it and clear search. The first product should remain. Switch the fixture to Failure, then tap Retry. The original data should return. For lesson 20, favorite a row, quit, relaunch and select Favorites. Swipe again to remove it. Test offline to see fallback symbols.
