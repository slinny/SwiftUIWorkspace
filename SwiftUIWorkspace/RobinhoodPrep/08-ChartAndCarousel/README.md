# Bar chart with carousel

[Study plan](../README.md) · 45–60 minutes · [Open starter](RHChartPractice.swift)

Build one chart screen: a dynamic bar chart that turns into a scrolling, snapping chart when it has too many columns to fit the screen. The complete reference is in one file, [RHChartSolution.swift](RHChartSolution.swift).

## Requirements

- [ ] Reusable `RHBarChart` with `spacing` and desired `columnWidth` parameters and `RHBarData` (`id`, `name`, `value`, `color`)
- [ ] Chart fills the height its parent offers; tallest bar is full height, others scale proportionally
- [ ] Equal column widths; a horizontal baseline runs across the full chart at the bottom of the bars
- [ ] Display each bar's `name` under its column
- [ ] Handle empty data and zero values
- [ ] Chart A, B and C buttons animate height and color changes; datasets have different bar counts
- [ ] Columns start at the left padding inside a horizontal scroll view, snapping column to column; charts that fit screen width simply don't scroll (Chart B scrolls)

## Check your preview

Switch A → B → C and watch bars animate; Chart C has a zero value. On Chart B, scroll right and watch it snap column to column.

<details>
<summary>Optional hint and APIs</summary>

Chart: `HStack`, `Rectangle`, `scaleEffect(y:anchor:)`, `withAnimation`. Give bars stable ids across datasets so height and color animate.

Scrolling chart: `ScrollView(.horizontal)`, `.scrollTargetLayout()`, `.scrollTargetBehavior(.viewAligned)`.

</details>

## Run it

Open the solution file and use the preview, or run the app with the `--robinhood-prep-demo` launch argument (Product › Scheme › Edit Scheme › Run › Arguments).
