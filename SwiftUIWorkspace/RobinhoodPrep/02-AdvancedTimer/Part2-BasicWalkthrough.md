# Build Basic Part 2 from Basic Part 1

Start with [Basic Part 1](../01-VisibilityTimer/RHRecruiterVisibilityBasicSolution.swift). For practice, copy its view and preview into a new Swift file. Rename the view to `PracticeTimer` in both places so it can live alongside the examples. Compare your work with [Basic Part 2](RHRecruiterTimerBasicSolution.swift) when you're done.

Part 1 already has a single loop that wakes up roughly every 100 milliseconds. Each time it runs, it adds one tenth to every row in `visible`. Keep that loop. First teach it to skip paused rows, then use it to blink the dots.

## 1. Remember which rows are paused

Add this beside `visible` in the parent view.

```swift
@State private var paused = Set<Int>()
```

Add this helper inside the view, below `body`.

```swift
private func togglePause(_ id: Int) {
    if paused.contains(id) { paused.remove(id) }
    else { paused.insert(id) }
}
```

Think of two separate questions. Is row 7 on screen? Did the user pause row 7? Scrolling away removes 7 from `visible`. It leaves 7 in `paused` until the user taps again.

## 2. Skip paused rows

Inside the existing `.task`, replace just the `for` loop. Keep the sleep and cancellation logic.

```swift
for id in visible where !paused.contains(id) {
    tenths[id] += 1
}
```

If row 7 was paused at 26.4, its stored value stays at 264. Its first tick after resuming takes it to 26.5.

## 3. Make each row tappable

Replace the contents of the `List` closure with the following. Move the appearance callbacks onto the button so they still track the whole row.

```swift
let isPaused = paused.contains(id)
Button {
    togglePause(id)
} label: {
    Text(String(format: "%.1f", Double(tenths[id]) / 10))
        .monospacedDigit()
        .foregroundStyle(isPaused ? Color.gray : .primary)
}
.accessibilityHint(isPaused ? "Resume counting" : "Pause counting")
.onAppear { visible.insert(id) }
.onDisappear { visible.remove(id) }
```

**Check in Live Preview before adding the bonus.** Tap one row. Its number should turn gray and freeze while its neighbors keep counting. Scroll it away and back. It should still be gray at the same value. Tap again to resume.

## 4. Give all dots one shared clock

Add one more property beside `paused`.

```swift
@State private var tick = 0
```

After the sleep succeeds, increment `tick` once **before** the row loop.

```swift
tick += 1
for id in visible where !paused.contains(id) {
    tenths[id] += 1
}
```

Putting the increment inside the loop would make the blink speed depend on how many rows are running. Using `tenths[id]` would freeze the blink cycle whenever that row left the screen. The shared clock keeps going while the list's task is active, even when every visible row is paused.

## 5. Put the blinking dot beside the number

Replace only the contents of the button's `label` closure. Keep the button action and modifiers from step 3.

```swift
HStack {
    Circle()
        .fill(.red)
        .frame(width: 10, height: 10)
        .opacity(!isPaused && tick % 10 < 5 ? 1 : 0)
        .accessibilityHidden(true)
    Text(String(format: "%.1f", Double(tenths[id]) / 10))
        .monospacedDigit()
        .foregroundStyle(isPaused ? Color.gray : .primary)
}
```

The `%` operator gives the remainder after division. As `tick` increases, `tick % 10` repeats from 0 through 9. Each step lasts about a tenth of a second.

| Tick | Remainder | Running row | Paused row |
| --- | --- | --- | --- |
| 0–4 | 0–4 | Red dot visible | Hidden |
| 5–9 | 5–9 | Hidden | Hidden |
| 10–14 | 0–4 | Red dot visible again | Hidden |

The dot blinks for roughly half a second on and half a second off. A paused row always gets opacity 0 because `!isPaused` is false. The transparent circle still occupies space, so the number stays aligned.

**Check the bonus in Live Preview.** Pause one row while the dots are visible. Its dot should disappear immediately and stay hidden. Scroll away and back. Running rows should blink together because each reads the current shared tick when it appears. No offscreen drawing or per-row timer is needed.

## Explain the trade-off

“I keep the count, visibility, and pause state separate. A row counts only when it has appeared and isn't paused. All dots use the same clock, so scrolling never restarts the blink.”

As in Part 1, SwiftUI can call `onAppear` or `onDisappear` at a different time from when a row crosses the screen edge. See [Part 1 visibility explained](../01-VisibilityTimer/Part1-VisibilityExplained.md) for when more precise tracking helps.
