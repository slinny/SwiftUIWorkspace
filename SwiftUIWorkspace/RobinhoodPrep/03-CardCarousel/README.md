# Card carousel

[Study plan](../README.md) · 60 minutes · [Open starter](RHCarouselPractice.swift)

Build a horizontal carousel with two collections and an empty selection.

## Requirements

- [ ] Display a title, subtitle, color and page count
- [ ] Swipe to page and advance every three seconds, wrapping at the end
- [ ] Pause during touch and deceleration, then restart the delay
- [ ] Reset to page one when switching collections

## Check your preview

Hold a drag for four seconds. Release, swipe to the last card and switch to a shorter collection. Try empty and return.

<details>
<summary>Optional hint and APIs</summary>

ScrollView, scrollPosition, onScrollPhaseChange, .task(id:)

Cancel the pending sleep whenever the interaction state changes.

</details>

## After the timer

Compare with the [example solution](RHCarouselSolution.swift). How would you handle one card? What happens when a task is cancelled during sleep?
