# Visibility timer

[Study plan](../README.md) · 60 minutes · [Open starter](RHVisibilityTimerPractice.swift)

Build a list of 100 rows that tracks how long each row has been visible.

## Requirements

- [ ] Show independent minutes and seconds
- [ ] Count only while at least half the row is visible
- [ ] Preserve elapsed time when a row leaves and returns

## Check your preview

Wait three seconds, scroll away for five, then return. The row should resume near three seconds. Repeat with fast scrolling.

<details>
<summary>Optional hint and APIs</summary>

List, onScrollVisibilityChange, ContinuousClock, TimelineView

Keep timestamps keyed by stable row IDs outside the row view.

</details>

## After the timer

Compare with the [example solution](RHVisibilityTimerSolution.swift). How does a shared refresh clock compare with a task per row? What storage grows with the list?
