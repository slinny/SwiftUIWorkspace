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

Use stable IDs and keep elapsed time outside recycled row views. Use a monotonic clock to measure visible intervals and refresh the display every 100 ms. Derive whole tenths from total elapsed time to avoid accumulating floating-point rounding errors.

</details>

Compare with the [recruiter solution](RHRecruiterVisibilitySolution.swift), then continue to [Part 2](../02-AdvancedTimer/README.md). Both examples count a row as visible when at least 1% is onscreen.
