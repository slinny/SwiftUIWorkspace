# Order queue

[Study plan](../README.md) · 60 minutes · [Open starter](RHOrderQueuePractice.swift)

Simulate an order processor. Accept new work while an earlier request is suspended.

## Requirements

- [ ] Process one request at a time in actor acceptance order
- [ ] Allow at most three total attempts before moving on
- [ ] Show waiting, attempt number and final status
- [ ] Provide Add and Reset controls

## Check your preview

Add four orders rapidly. Expect AAPL success, TSLA success on attempt three, NVDA failure, then AAPL success. Reset mid-flight and check that old results stay hidden.

<details>
<summary>Optional hint and APIs</summary>

actor, async/await, AsyncStream

Use RHMockOrderService.submit(_:attempt:) with attempts starting at 1. Protect the drain loop across await.

</details>

## After the timer

Compare with the [example solution](RHOrderQueueSolution.swift). Why can two actor calls overlap? What does retaining the entire order history cost?
