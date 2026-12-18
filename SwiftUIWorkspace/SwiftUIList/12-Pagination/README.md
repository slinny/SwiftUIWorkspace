# 12 · Pagination

Advanced · [Workbook](../README.md)

Open [SLPaginationPractice.swift](SLPaginationPractice.swift) in the canvas. Work through the numbered TODOs.

1. Fetch 20 items and prefetch near the end.
2. Guard duplicate requests and stop at the last page.
3. Refresh safely and retry a failed page.

## Hint

Treat a page as committed only after success. A newer refresh must win over old work.

## Check your work

Refresh mid-request and retry a failure. Are IDs still unique?

Compare with [SLPaginationSolution.swift](SLPaginationSolution.swift). Try a data source returning overlapping pages.

## Mock API

Call `try await service.page(SLRequest(), offset: offset)` in a task. The service returns a page of up to 20 products and a `hasMore` flag. Try `SLRequest(response: .failure)` for an offline error. The default 87 products should arrive in five pages, with seven on the last one.

In Solution, enable **Fail next request** before scrolling down. Retry should keep the first 20 rows and append IDs 21–40. See [SLPager](../Shared/SLService.swift) for the offset and refresh logic.
