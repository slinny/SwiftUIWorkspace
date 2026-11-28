//
//  HeartRateMonitorPractice.swift
//  VerilyPrep2
//
//  Practice 1 — Live vitals stream
//  Suggested time: 25–30 minutes
//
//  PROMPT
//  A remote-monitoring app subscribes to a Bluetooth heart-rate sensor. The
//  sensor exposes an AsyncStream of readings. Build the view-model logic that
//  consumes the stream, keeps a short rolling window, and stops cleanly when
//  the user leaves the screen or disconnects.
//
//  REQUIREMENTS
//  1. `startMonitoring()` subscribes and moves the status to `.monitoring`.
//  2. Calling `startMonitoring()` while already monitoring is a no-op.
//  3. Readings are appended in arrival order and capped at `windowSize`.
//  4. `stopMonitoring()` cancels the consuming task and returns to `.idle`.
//  5. If the stream finishes on its own, status becomes `.disconnected`.
//  6. `averageBPM` is the average of the readings currently in the window.
//
//  FOLLOW-UPS
//  • How would you test the transition from `.monitoring` to `.disconnected`?
//  • What happens if the sensor emits on a background thread?
//  • How would you reconnect automatically without creating duplicate tasks?
//  • Where would you persist readings for an offline cache?
//

import SwiftUI
import Observation

// MARK: - Model

struct HeartRateReading: Identifiable, Equatable, Sendable {
    let id: UUID
    let bpm: Int
    let timestamp: Date

    init(id: UUID = UUID(), bpm: Int, timestamp: Date = .now) {
        self.id = id
        self.bpm = bpm
        self.timestamp = timestamp
    }
}

protocol HeartRateStreaming: Sendable {
    func readings() -> AsyncStream<HeartRateReading>
}

// MARK: - View model

@MainActor
@Observable
final class HeartRateMonitorViewModel {
    enum Status: Equatable {
        case idle
        case monitoring
        case disconnected
    }

    private(set) var status: Status = .idle
    private(set) var readings: [HeartRateReading] = []

    private let streamer: HeartRateStreaming
    private let windowSize: Int
    private var consumeTask: Task<Void, Never>?

    init(streamer: HeartRateStreaming, windowSize: Int = 20) {
        self.streamer = streamer
        self.windowSize = windowSize
    }

    var latestBPM: Int? {
        readings.last?.bpm
    }

    var averageBPM: Int? {
        guard !readings.isEmpty else { return nil }
        return readings.reduce(0) { $0 + $1.bpm } / readings.count
    }

    func startMonitoring() {
        guard consumeTask == nil else { return }
        status = .monitoring

        consumeTask = Task { [weak self] in
            guard let self else { return }

            for await reading in self.streamer.readings() {
                if Task.isCancelled { break }
                self.append(reading)
            }

            // Only the natural end of the stream is a disconnect. A cancelled
            // task was stopped on purpose, so `stopMonitoring()` owns the state.
            if !Task.isCancelled {
                self.status = .disconnected
                self.consumeTask = nil
            }
        }
    }

    func stopMonitoring() {
        consumeTask?.cancel()
        consumeTask = nil
        if status == .monitoring {
            status = .idle
        }
    }

    func reset() {
        stopMonitoring()
        readings.removeAll()
        status = .idle
    }

    private func append(_ reading: HeartRateReading) {
        readings.append(reading)
        if readings.count > windowSize {
            readings.removeFirst(readings.count - windowSize)
        }
    }
}

// MARK: - View

struct HeartRateMonitorView: View {
    @State private var viewModel: HeartRateMonitorViewModel

    init(viewModel: HeartRateMonitorViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                currentReading
                metrics
                controls
                recentReadings
            }
            .padding()
        }
        .navigationTitle("Heart Rate")
        .task { viewModel.startMonitoring() }
        .onDisappear { viewModel.stopMonitoring() }
    }

    private var currentReading: some View {
        VStack(spacing: 6) {
            Image(systemName: "heart.fill")
                .font(.system(size: 40))
                .foregroundStyle(.red)
                .symbolEffect(.pulse, isActive: viewModel.status == .monitoring)

            Text(viewModel.latestBPM.map(String.init) ?? "—")
                .font(.system(size: 64, weight: .semibold, design: .rounded))
                .contentTransition(.numericText())
                .monospacedDigit()

            Text("BPM")
                .font(.headline)
                .foregroundStyle(.secondary)

            statusLabel
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    @ViewBuilder
    private var statusLabel: some View {
        switch viewModel.status {
        case .idle:
            Label("Not monitoring", systemImage: "pause.circle")
        case .monitoring:
            Label("Live", systemImage: "dot.radiowaves.left.and.right")
                .foregroundStyle(.green)
        case .disconnected:
            Label("Sensor disconnected", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.orange)
        }
    }

    private var metrics: some View {
        HStack(spacing: 12) {
            metricCard(
                title: "Average",
                value: viewModel.averageBPM.map { "\($0) BPM" } ?? "—",
                systemImage: "chart.line.uptrend.xyaxis"
            )
            metricCard(
                title: "Window",
                value: "\(viewModel.readings.count)",
                systemImage: "waveform.path.ecg"
            )
        }
    }

    private func metricCard(title: String, value: String, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var controls: some View {
        HStack(spacing: 12) {
            if viewModel.status == .monitoring {
                Button("Stop", role: .destructive) {
                    viewModel.stopMonitoring()
                }
                .buttonStyle(.bordered)
            } else {
                Button("Start") {
                    viewModel.startMonitoring()
                }
                .buttonStyle(.borderedProminent)
            }

            Button("Reset") {
                viewModel.reset()
            }
            .buttonStyle(.bordered)
            .disabled(viewModel.readings.isEmpty && viewModel.status == .idle)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var recentReadings: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent readings")
                .font(.headline)

            if viewModel.readings.isEmpty {
                Text("Readings appear here once monitoring starts.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.readings.reversed()) { reading in
                    HStack {
                        Text("\(reading.bpm) BPM")
                            .monospacedDigit()
                        Spacer()
                        Text(reading.timestamp, format: .dateTime.hour().minute().second())
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)

                    if reading.id != viewModel.readings.first?.id {
                        Divider()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Preview support

struct SimulatedHeartRateStreamer: HeartRateStreaming {
    var values: [Int] = [72, 74, 71, 76, 78, 75, 73, 77, 80, 76, 74, 72]
    var interval: Duration = .milliseconds(900)

    func readings() -> AsyncStream<HeartRateReading> {
        AsyncStream { continuation in
            let task = Task {
                for bpm in values {
                    do {
                        try await Task.sleep(for: interval)
                    } catch {
                        break
                    }
                    continuation.yield(HeartRateReading(bpm: bpm))
                }
                continuation.finish()
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }
}

#Preview("Live heart rate") {
    NavigationStack {
        HeartRateMonitorView(
            viewModel: HeartRateMonitorViewModel(
                streamer: SimulatedHeartRateStreamer(),
                windowSize: 8
            )
        )
    }
}
