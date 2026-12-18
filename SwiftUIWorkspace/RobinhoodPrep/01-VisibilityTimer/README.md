# Part 1 · Visible-row counter

[Study plan](../README.md) · 20-minute build · [Open starter](RHVisibilityTimerPractice.swift)

Build a scrollable list of independent numbers. Use 100 rows for practice. Ask how much of a row must be visible to count. If unspecified, state your assumption before coding.

- [ ] Show one decimal place, including trailing zeros. Start at 0.0.
- [ ] Advance by 0.1 every tenth of a second while visible.
- [ ] Freeze offscreen. Resume from the saved value without adding the time away.
- [ ] Scroll rapidly several times. No row should reset, inherit another value or speed up.

## Check your preview

Watch a row reach 3.0, scroll it completely away for five seconds and return. It should resume near 3.0. A newly revealed row should start near 0.0.

<details>
<summary>Hint for review</summary>

Keep each row’s count in `tenths` and its onscreen status in `visible`. Every 100 ms, increment only the visible IDs. Divide by 10 for display. Delayed ticks can cause drift.

For Part 2, wrap the text in a button, move the visibility modifier to the button, and add a `paused` set. Change the loop to `for id in visible where !paused.contains(id)`. For the bonus, increment one shared `tick` before the loop so blinking continues independently of visibility.

</details>

Compare with the [recruiter solution](RHRecruiterVisibilitySolution.swift), then continue to [Part 2](../02-AdvancedTimer/README.md). Both examples count a row as visible when at least 1% is onscreen.

## iOS 16 and 17 alternative

Open the [legacy Part 1 preview](RHRecruiterVisibilityLegacySolution.swift) in Xcode 16 or newer. A number counts while its text overlaps the visible list area. Scroll it away for five seconds and check that it resumes from the saved value.

Continue with [legacy Part 2](../02-AdvancedTimer/RHRecruiterTimerLegacySolution.swift). Keep the same visibility check and shared timer, then add tap-to-pause and blinking dots.
