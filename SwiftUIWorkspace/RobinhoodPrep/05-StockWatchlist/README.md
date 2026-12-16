# Stock watchlist

[Study plan](../README.md) · 60 minutes · [Open starter](RHWatchlistPractice.swift)

Decode a JSON array of symbol and price pairs into a searchable watchlist.

## Requirements

- [ ] Show loading, loaded, empty and error states with retry
- [ ] Format prices in USD and filter symbols case-insensitively
- [ ] Support pull-to-refresh and ignore stale or cancelled results
- [ ] Provide a URLSession path and use local data in previews

## Check your preview

Try the four preview states. Search for aa and then xyz. Clear the query and refresh. Offline retry should fail again with the same mock.

<details>
<summary>Optional hint and APIs</summary>

Codable, Decimal, URLSession, searchable, refreshable

Inject RHMockStockService.data as the fetch operation. Give each load a sequence number.

</details>

## After the timer

Compare with the [example solution](RHWatchlistSolution.swift). How would you handle a malformed quote or a slow first response?
