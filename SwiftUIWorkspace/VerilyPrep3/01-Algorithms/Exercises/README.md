# Algorithm exercises

The blank versions. Each file has the prompt, the exact signature, and a
complexity target — and nothing else. The reference implementation is one
folder up, in `01-Algorithms/`.

## Protocol

1. **Set a 35-minute timer.** Read only the `PROMPT` block in the exercise file.
2. **Ask the clarifying questions first.** Write them down before any code.
   Every problem here is underspecified on purpose. `05_FunWithDoubles` has an
   example that does not type-check — say so.
3. **Implement in the exercise file.** It is in the app target, so you get
   autocomplete and type-checking while you work.
4. **Only then open the reference** in the parent folder. Compare the *state
   shape*, not just the final output.
5. **State the complexity** and one alternative approach out loud.

## Self-check rubric

Before you look at the reference, confirm:

- [ ] Empty input, single element, and K larger than the input all behave.
- [ ] Duplicates and negative numbers behave.
- [ ] The complexity target is met, and I can justify it.
- [ ] I did not materialise more memory than the prompt allows.
- [ ] I can name one alternative approach and why I rejected it.

## Files

| Exercise | Reference |
|---|---|
| `01_KSortedListsExercise.swift` | `../01_KSortedLists.swift` |
| `02_GrepWithContextExercise.swift` | `../02_GrepWithContext.swift` |
| `03_SimplifyExpressionExercise.swift` | `../03_SimplifyExpression.swift` |
| `04_RelatedIDsExercise.swift` | `../04_RelatedIDs.swift` |
| `05_FunWithDoublesExercise.swift` | `../05_FunWithDoubles.swift` |
| `06_MapReduceFileSumExercise.swift` | `../06_MapReduceFileSum.swift` |
| `07_ImplementHeapExercise.swift` | `../07_ImplementHeap.swift` |
| `08_WarmupsExercise.swift` | `../08_Warmups.swift` |

## Why the stubs `fatalError`

They are never called by the app or the tests, so a `fatalError` body is a safe
placeholder that still type-checks. If you accidentally run one, the message
tells you which reference file to compare against.

Do not add these types to a demo view. The demo views call the reference
implementations on purpose, so the answers stay runnable and verified.
