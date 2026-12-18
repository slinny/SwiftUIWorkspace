# 16 · Large lists

Engineering · [Workbook](../README.md)

Open [SLPerformancePractice.swift](SLPerformancePractice.swift) in the canvas. Work through the numbered TODOs.

1. Prepare 10,000 products off the main actor.
2. Compare repeated sorting with a prepared snapshot.
3. Trigger unrelated updates and measure them.

## Hint

Cache expensive derived data when inputs change. Keep row construction cheap.

## Check your work

Profile both modes with Time Profiler. Where is the sort called?

Compare with [SLPerformanceSolution.swift](SLPerformanceSolution.swift). Invalidate the snapshot when the sort changes.
