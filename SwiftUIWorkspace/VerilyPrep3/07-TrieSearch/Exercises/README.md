# Trie exercises

The reported 2022 mobile screen: insert, search, prefix, wildcard, anagrams.
The reference is `07-TrieSearch/TrieSearchPractice.swift`.

## Protocol

1. **25 minutes.** Prompt first, code second.
2. Implement in `TrieSearchExercise.swift`.
3. Compare with the reference only after the timer.
4. Say the complexity for each operation out loud.

## Self-check rubric

- [ ] `insert` and `contains` are O(length of word).
- [ ] `words(withPrefix:)` returns every stored word, sorted.
- [ ] `.` matches exactly one character, not zero and not many.
- [ ] Anagram grouping is O(n · k log k), not O(n²).
- [ ] A 10k-character word does not crash the recursion.
- [ ] I can say how I would shrink the per-node dictionary.

## Files

| Exercise | Reference |
|---|---|
| `TrieSearchExercise.swift` | `../TrieSearchPractice.swift` |

The stubs `fatalError` on purpose. Nothing in the app or the tests calls them.
