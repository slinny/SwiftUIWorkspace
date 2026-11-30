# Sources and what actually loaded

Collected 2026-11-29. This file records the probe results, not just the successes,
because the failures are the reason the dataset looks the way it does.

## Reachability, tested rather than assumed

| Target | Plain HTTP | In-app browser | Outcome |
|---|---|---|---|
| `glassdoor.com` Apple iOS pages | 403 "Security" | 403 "Humans only", Cloudflare Ray ID logged | **Not fetched.** Question text only via the search integration's excerpts. |
| `leetcode.com/discuss` Apple posts | 403 challenge | 200, full article text | Fetched. Mostly DSA, so filtered to round structure and iOS-domain questions. |
| `teamblind.com` Apple threads | 200 but JS shell | 200, readable thread text | Fetched. Best direct reports. |
| `reddit.com` (www, old, `.rss`) | 403 network security | 403 | **Not fetched.** No workaround attempted. |
| `hn.algolia.com` | 200 JSON | — | Available; no Apple-iOS-specific thread worth quoting. |
| `getorava.com` Apple iOS guide | 200 | — | Fetched. Cites Blind and Taro; used as `secondary`. |
| `prepfully.com` Apple iOS guide | 200 | — | Fetched. Used as `secondary`. |
| `interviewing.io` Apple guide | 200 | — | Read for round structure. No question text attributable enough to quote, so no entries. |
| `jointaro.com` report pages | 429 | — | Summaries visible in search results only. Cited, not quoted. |
| `jobs.apple.com` postings | 200 | — | Used for skill attribution in the README, not for questions. |

No Cloudflare challenge was solved, no proxy renderer was used, and nothing was
fetched from behind a login. If a page was blocked, the dataset says so.

## Tier meanings

- **direct_report** — a candidate described the round or question themselves.
- **snippet_only** — surfaced through a search excerpt; the page was not fetched.
- **secondary** — a guide reports it, citing candidates.
- **non_attributed** — a common iOS topic with no Apple link. Drilled, not cited.

## What the direct reports agree on

Two independent reports (Blind, fall 2023, Wallet/NYC senior; and a 2025
recruiter statement relayed in the Orava guide) describe the same shift:
**no LeetCode in the screen or onsite, and technical rounds built around
finding and fixing a bug — usually a data race or deadlock — or extending an
existing app.** A separate 2023 report still had two CoderPad rounds out of
five, so both formats exist depending on team.

The one thing every source repeats is that Apple hires per team and the loop is
set by the hiring manager. That is why this set weights concurrency, memory, and
working-in-an-unfamiliar-codebase drills over algorithm puzzles.

## Sources excluded on purpose

- **LockedIn AI "interview reports"** — the site labels at least one as an
  AI-generated practice snapshot. Not evidence; excluded.
- **DEV Community 4,528-session dataset** — vendor telemetry, not
  reproducible. Two behavioral questions are included as `secondary` with the
  caveat inline.
- **Glassdoor answer threads** — candidate-authored answers are not questions
  and carry the same copyright problem as the questions; not reproduced.
- **Anything behind a paywall** — no LeetCode Premium company tag, no Blind
  credits, no Taro subscription.

## Reproducing

Bare Apple-tagged problem frequencies, if you want the DSA view this set
deliberately omits:

```sh
curl -sL "https://raw.githubusercontent.com/liquidslr/leetcode-company-wise-problems/main/Apple/3.%20Six%20Months.csv"
```

That file returned 200 and 64 rows on 2026-11-29. It is a popularity proxy, and
the repository does not name its own source, so treat the frequencies as a
proxy rather than ground truth.
