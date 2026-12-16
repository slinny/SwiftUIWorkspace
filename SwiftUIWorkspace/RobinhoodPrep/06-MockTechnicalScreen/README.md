# Mock technical screen

[Study plan](../README.md) · 60 minutes · [Open starter](RHTechnicalPractice.swift)

Build a market movers screen using daily changes of AAPL +1.2%, MSFT −2.5%, TSLA +3.6% and NVDA −0.7%.

## Requirements

- [ ] Start with highest change first and allow reversing the order
- [ ] Filter by All, Gainers or Pinned
- [ ] Toggle stars and preserve them across sort and filter changes
- [ ] Show an empty state and label the star buttons for VoiceOver

## Check your preview

Pin MSFT, reverse the sort and switch to Gainers. MSFT should disappear there but remain in Pinned. Unpin it from Pinned.

<details>
<summary>Optional hint and APIs</summary>

Picker, List, Set, accessibilityLabel

Choose an identity that survives a sort.

</details>

## After the timer

Compare with the [example solution](RHTechnicalSolution.swift). What is the cost of sorting on every render? How would you persist pins?
