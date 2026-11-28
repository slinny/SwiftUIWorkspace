//
//  SyncEngineSkeleton.swift
//  VerilyPrep3
//
//  The architecture round asks you to design, not to type a finished app.
//  This is the smallest runnable skeleton that demonstrates the four things
//  interviewers probe:
//
//  1. A durable outbound queue (here: in-memory, with the shape of a real one).
//  2. Idempotency, so a retried upload cannot create a duplicate record.
//  3. Bounded retry with a terminal state, so a poison record does not loop.
//  4. Conflict resolution as an explicit policy, not an accident.
//
//  See `README.md` in this folder for the full whiteboard answer.
//

import Foundation

// MARK: - Record

struct VP3SyncRecord: Identifiable, Equatable, Sendable {
    let id: String
    /// Stable across retries. The server deduplicates on this, not on `id`.
    let idempotencyKey: String
    var payload: [String: String]
    var attempt: Int
    var lastError: String?
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        idempotencyKey: String = UUID().uuidString,
        payload: [String: String],
        attempt: Int = 0,
        lastError: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.idempotencyKey = idempotencyKey
        self.payload = payload
        self.attempt = attempt
        self.lastError = lastError
        self.createdAt = createdAt
    }
}

// MARK: - Conflict policy

enum VP3ConflictResolution: String, CaseIterable, Identifiable, Sendable {
    case serverWins
    case clientWins
    case lastWriteWins
    case manualMerge

    var id: String { rawValue }

    var title: String {
        switch self {
        case .serverWins: "Server wins"
        case .clientWins: "Client wins"
        case .lastWriteWins: "Last write wins"
        case .manualMerge: "Manual merge"
        }
    }

    var explanation: String {
        switch self {
        case .serverWins:
            "The server's version is authoritative. Safe for derived or computed fields."
        case .clientWins:
            "The local edit overwrites the server. Only for fields the client owns outright."
        case .lastWriteWins:
            "Compare timestamps or versions and keep the newer one. Simple, but silently loses data."
        case .manualMerge:
            "Surface both versions and ask the user. Correct for clinical data where losing an edit is unacceptable."
        }
    }
}

// MARK: - Transport

protocol VP3SyncTransport: Sendable {
    func upload(_ record: VP3SyncRecord) async throws
    func fetch(_ id: String) async throws -> VP3SyncRecord?
}

// MARK: - Engine

actor VP3SyncEngine {
    enum State: Equatable {
        case idle
        case syncing
        case failed(String)
    }

    private(set) var state: State = .idle
    private(set) var pending: [VP3SyncRecord] = []

    private let transport: VP3SyncTransport
    private let maxAttempts: Int
    private let conflict: VP3ConflictResolution

    init(
        transport: VP3SyncTransport,
        maxAttempts: Int = 3,
        conflict: VP3ConflictResolution = .serverWins
    ) {
        self.transport = transport
        self.maxAttempts = maxAttempts
        self.conflict = conflict
    }

    var pendingCount: Int { pending.count }

    /// Enqueue is idempotent by key: tapping "save" twice does not queue twice.
    func enqueue(_ record: VP3SyncRecord) {
        guard !pending.contains(where: { $0.idempotencyKey == record.idempotencyKey }) else {
            return
        }
        pending.append(record)
    }

    /// Attempts every queued record once. Failures stay queued until
    /// `maxAttempts`, then are dropped so one poison record cannot block the
    /// queue forever.
    func drain() async {
        guard state != .syncing, !pending.isEmpty else { return }

        state = .syncing
        let snapshot = pending
        pending = []

        var retryable: [VP3SyncRecord] = []
        var terminalFailures = 0

        for var record in snapshot {
            do {
                try await transport.upload(record)
            } catch {
                record.attempt += 1
                record.lastError = String(describing: error)

                if record.attempt < maxAttempts {
                    retryable.append(record)
                } else {
                    terminalFailures += 1
                }
            }
        }

        pending = retryable

        if !retryable.isEmpty {
            state = .failed("\(retryable.count) record(s) waiting to retry")
        } else if terminalFailures > 0 {
            state = .failed("\(terminalFailures) record(s) could not be synced")
        } else {
            state = .idle
        }
    }

    /// Called when a 409 arrives. The policy decides the winner; the engine
    /// records the decision so the UI can explain it.
    func resolveConflict(
        local: VP3SyncRecord,
        remote: VP3SyncRecord
    ) -> (winner: VP3SyncRecord, explanation: String) {
        switch conflict {
        case .serverWins:
            return (remote, "Server version kept. Local edit discarded.")
        case .clientWins:
            return (local, "Local version kept and will be re-uploaded.")
        case .lastWriteWins:
            let winner = local.createdAt >= remote.createdAt ? local : remote
            return (winner, "Newest timestamp kept (\(winner.id)).")
        case .manualMerge:
            return (local, "Both versions surfaced; the user must choose.")
        }
    }
}

// MARK: - In-memory transport for the demo

actor VP3InMemorySyncTransport: VP3SyncTransport {
    private(set) var uploaded: [VP3SyncRecord] = []
    private var failuresRemaining = 0

    func setFailuresRemaining(_ count: Int) {
        failuresRemaining = count
    }

    func upload(_ record: VP3SyncRecord) async throws {
        if failuresRemaining > 0 {
            failuresRemaining -= 1
            throw URLError(.timedOut)
        }
        uploaded.append(record)
    }

    func fetch(_ id: String) async throws -> VP3SyncRecord? {
        uploaded.first { $0.id == id }
    }
}

// MARK: - The design questions behind the skeleton

enum VP3ArchitectureQuestions {
    static let prompts: [String] = [
        "What happens if the app is killed with records still queued? (Answer: the queue must be on disk, not in memory.)",
        "What happens if the server processes the upload but the response is lost? (Answer: the idempotency key makes the retry a no-op.)",
        "What happens if two devices edit the same record? (Answer: versions/ETags plus an explicit conflict policy.)",
        "What happens when the schema changes between app versions? (Answer: version the payload and migrate on read.)",
        "How do you avoid uploading PHI in a crash log? (Answer: redact payloads, log IDs only.)",
        "How do you bound battery and bandwidth? (Answer: coalesce, batch, backoff, and pause when backgrounded.)"
    ]
}
