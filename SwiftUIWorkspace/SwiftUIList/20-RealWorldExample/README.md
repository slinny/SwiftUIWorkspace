# 20 · Product catalog

Final project · [Workbook](../README.md)

Open [SLRealWorldExamplePractice.swift](SLRealWorldExamplePractice.swift) in the canvas. Work through the numbered TODOs.

1. Search, filter and sort the full catalog before paging.
2. Group results, load images and open product details.
3. Persist favorites and handle retry, refresh and cancellation.

## Hint

Use one source of truth for favorites. Include every filter in the request identity so old pages cannot mix with new results.

## Check your work

Star a product, filter to favorites and relaunch. Is it still there?

Compare with [SLRealWorldExampleSolution.swift](SLRealWorldExampleSolution.swift). Cache image responses for offline use.

## Walkthrough

Reuse [SLService and SLPager](../Shared/SLService.swift). Search for Lamp and check that results include ID 26, beyond the first unfiltered page. Swipe to star it. Clear search and turn on Favorites only. Tap the Wi-Fi button to simulate an error, then retry. The star should survive both retry and relaunch.

The app stores only favorite IDs locally. The thumbnails use seeded placeholder photos from Picsum and can differ from the product descriptions. With no network, product symbols replace the photos.
