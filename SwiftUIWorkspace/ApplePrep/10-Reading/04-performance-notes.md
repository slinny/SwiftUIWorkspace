# Performance — spoken answers

## "A list stutters when scrolling. Find and fix it."

Measure first. Instruments, Time Profiler plus the hitches instrument, on the
oldest supported device.

The usual causes, in order of frequency:

1. Main-thread work in row configuration — date formatting, image decode,
   string building.
2. Full-size images decoded at render time. Downsample to the display size,
   off the main thread, and cache by size.
3. Layout that depends on the whole list — self-sizing cells with unbounded
   text, or a stack view doing O(n) work.
4. Unstable identity causing full-list re-renders.
5. Shadow or mask without a `shadowPath` / `drawingGroup` where appropriate.

Fix the biggest measured cost, then measure again. Listing optimisations from
memory is the common miss.

## "The app makes ten API calls at launch and they are slow. Reduce the time."

Launch should cost the slowest call, not the sum.

1. Render from cache immediately; refresh in the background.
2. Fan out independent calls; keep real dependencies serial.
3. Defer anything first paint does not need.
4. Batch endpoints the backend can combine.
5. Bound concurrency — ten simultaneous calls are ten radio wake-ups.
6. Make the data cheap to refresh: ETags, conditional requests, shorter
   payloads.

## "Memory grows until the app is killed."

Distinguish growth from a leak. Growth that plateaus is a cache; growth that
does not is a leak or unbounded accumulation.

- Allocations: look for a class whose count only rises.
- Memory Graph: find the retaining path.
- Memory warning / `didReceiveMemoryWarning`: what do you actually release?
- Image caches: cost should be in bytes, not count, and should respond to
  pressure.

## "How do you measure launch time?"

Instruments App Launch, plus signposts around the phases you control. Separate
process start, `main`, first frame, and first useful content. The number that
matters is the one users feel, on the device they own.
