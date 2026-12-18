# 19 · Testing a list

Engineering · [Workbook](../README.md)

Open [SLTestingPractice.swift](SLTestingPractice.swift) in the canvas. Work through the numbered TODOs.

1. Inject a mock product loader.
2. Delete a filtered result by ID.
3. Verify success, empty and failure outcomes.

## Hint

Build deterministic fixtures and assert observable results. An index from filtered rows can target the wrong original product.

## Check your work

Search for the second item and remove it. Does the first survive?

Compare with [SLTestingSolution.swift](SLTestingSolution.swift). Add a UI test for the retry button.

## Test cases

Open [SwiftUIListTests](../../../SwiftUIWorkspaceTests/SwiftUIListTests.swift) in the test target. The fixture has two lamps, IDs 2 and 8. Deleting the first filtered result should preserve ID 1 and leave only ID 8 in the filtered view. For a regression exercise, change the model to delete directly by offset and observe which assertion fails. Restore the ID lookup afterward.
