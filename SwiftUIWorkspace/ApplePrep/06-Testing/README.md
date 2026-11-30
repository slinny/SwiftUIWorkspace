# 06 — Testing

| File | What it teaches |
|---|---|
| `17_AsyncTestPractice` | Asserting before the work finishes. No sleeps; await the task. |
| `18_FlakyTestPractice` | Shared mutable state makes tests order-dependent. |

Testing comes up two ways in iOS loops: as its own round ("write the test for
this change") and as a follow-up in every practical round ("how would you test
this?"). Both reward the same answer: the test owns its state, and it asserts
on something it can see.

XCTest and Swift Testing both run tests in parallel by default now, so a suite
that passes alone and fails together is a design bug, not a runner bug.
