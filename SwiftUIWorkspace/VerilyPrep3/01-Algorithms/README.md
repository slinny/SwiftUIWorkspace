# 01 — Algorithms

The highest-probability round. Every attributable Verily screen from 2025–2026
was a plain LeetCode-style medium with a deliberately vague prompt, not a
SwiftUI exercise.

Each file is a worked drill: problem statement, reference solution, complexity
notes, and the follow-up the interviewer is likely to add.

| File | Reported | Shape |
|---|---|---|
| `01_KSortedLists.swift` | May 2023 tech screen | M sorted lists, K smallest, **must not fit in memory** |
| `02_GrepWithContext.swift` | Aug 2024 tech screen | streaming `grep -C`, online algorithm |
| `03_SimplifyExpression.swift` | Jan 2026 phone | `a-(b+c)` → `a-b-c`, follow-up combine like terms |
| `04_RelatedIDs.swift` | Sep 2026 screening | elements related by shared property |
| `05_FunWithDoubles.swift` | Jan 2026 onsite | double-and-concatenate, then invert |
| `06_MapReduceFileSum.swift` | Jun 2020 phone | `total(fileId:machineId:)` across N files |
| `07_ImplementHeap.swift` | Google Life Sciences phone | implement a heap from scratch, 20 min |
| `08_Warmups.swift` | bank | flatten N-D, first unique char, intervals, water, happy, jump, weighted key |

## How to run the drill

1. Set a 35-minute timer. Read **only** the `PROMPT` block at the top of a file.
2. Ask the clarifying questions out loud before writing code. Every one of these
   problems is underspecified on purpose. For `05_FunWithDoubles` the reported
   second example does not actually satisfy the stated rule — that is the point.
   Say so, and ask.
3. Code it in a scratch file.
4. Compare with the reference. Note the difference in state shape, not just the
   final answer.
5. State the complexity and one alternative approach.

## The clarifying questions that score points

- What are the input bounds, and does the data fit in memory?
- Can the input contain duplicates? Negative numbers? Empty lists?
- Is the input sorted? Are the M lists sorted individually or as a matrix?
- What should I return when there is no answer — `nil`, empty, or throw?
- For streaming problems: may I buffer, and how much?
- For the "related" problem: are results pairs or connected components?

## The one thing candidates keep getting wrong

They start typing. Verily interviewers give a partial prompt and watch whether
you surface the missing constraints first. Two minutes of questions is not
wasted time; it is the evaluation.
