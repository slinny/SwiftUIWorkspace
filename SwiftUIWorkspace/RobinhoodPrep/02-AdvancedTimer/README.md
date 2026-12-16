# Advanced timer

[Study plan](../README.md) · 60 minutes · [Open starter](RHAdvancedTimerPractice.swift)

Rebuild the 100-row timer with manual controls and lifecycle handling.

## Requirements

- [ ] Apply the same half-visible rule as day 1
- [ ] Tap to pause or resume one row and blink only while running
- [ ] Stop all clocks when inactive and preserve manual pauses on return
- [ ] Avoid duplicate starts and drift

## Check your preview

Pause row 1, scroll it away and back, then resume it. Verify row 2 was unaffected. Test inactive transitions with the clock model or a simulator, since Canvas may stay active.

<details>
<summary>Optional hint and APIs</summary>

@Observable, @State, scenePhase, animation

Treat manual pause and visibility as separate inputs. Use a monotonic clock for elapsed time.

</details>

## After the timer

Compare with the [example solution](RHAdvancedTimerSolution.swift). Which events can arrive twice? How can you test elapsed time without sleeping?
