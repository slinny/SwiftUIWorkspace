# Mock project

[Study plan](../README.md) · 60 minutes · [Open starter](RHProjectPractice.swift)

Build a cancellable batch quote loader for AAPL, TSLA, MSFT and NVDA in that order.

## Requirements

- [ ] Run at most two simulated requests at once
- [ ] Make AAPL slow and TSLA fail while other symbols succeed
- [ ] Publish the completed batch in input order with per-symbol errors
- [ ] Support cancellation and restart without stale updates

## Check your preview

Start, cancel and wait two seconds. No rows should appear. Restart twice quickly. Expect four rows in input order with only TSLA unavailable.

<details>
<summary>Optional hint and APIs</summary>

withThrowingTaskGroup, Task.checkCancellation, .task(id:)

Start two children and add one each time a child finishes.

</details>

## After the timer

Compare with the [example solution](RHProjectSolution.swift). How would you preserve duplicate symbols? What happens if a child ignores cancellation?
