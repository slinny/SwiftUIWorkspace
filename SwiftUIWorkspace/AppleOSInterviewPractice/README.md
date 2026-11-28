# Apple OS Interview Practice

Practice reviewing a Swift telemetry component for an Apple platform app. The exercise needs no telemetry backend.

## Run the exercise

Open `SwiftUIWorkspace.xcodeproj` and look under **SwiftUIWorkspace → AppleOSInterviewPractice**.

1. Open `TelemetryPracticeView.swift` and resume the **Telemetry Practice** preview. To run it in the simulator, add `--telemetry-demo` under **Product → Scheme → Edit Scheme → Run → Arguments Passed On Launch**, then run the app.
2. Tap **Record Sample Event** three times to see a JSON batch, or tap it once and use **Flush Now**. Tap **Begin Launch**, wait a moment, then tap **End Launch** and **Flush Now** to see the launch measurement.

To run the smoke test, select an iOS simulator and click the test diamond next to `testUploadsEventsWhenBatchSizeIsReached()` in `SwiftUIWorkspaceTests/TelemetryManagerTests.swift`.

## Review brief

An app team wants to collect lifecycle events and measure launch duration. The app calls `beginLaunch()` and `endLaunch()` around startup. Event producers call `record(_:attributes:)` from UI and background work. The manager groups events for an uploader, and the host app can request a flush when it moves into the background.

Review `TelemetryManager.swift` as if it were a pull request. For each finding, describe what would trigger it, what the app or its users would experience, and how you would verify a fix. Prioritize your findings before changing the code.

The implementation is deliberately flawed. The test target contains a passing smoke test for the normal batching path.
