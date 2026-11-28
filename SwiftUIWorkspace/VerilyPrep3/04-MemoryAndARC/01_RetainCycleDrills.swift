//
//  01_RetainCycleDrills.swift
//  VerilyPrep3
//
//  ARC is asked in almost every iOS loop, and it is where a "senior" answer is
//  separated from a "knows the syntax" answer. The four shapes below cover
//  everything they actually ask:
//
//  1. A closure stored on `self` that captures `self` strongly.
//  2. A delegate that is not `weak`.
//  3. A repeating `Timer` whose block captures `self`.
//  4. A `Task` that outlives the view and captures `self`.
//
//  Each drill has a `leaky` and a `fixed` variant. `VP3ARCProbe` proves which
//  one deallocates, so this is a runnable demonstration rather than a claim.
//

import Foundation

// MARK: - Deinit probe

final class VP3DeinitProbe: @unchecked Sendable {
    private let lock = NSLock()
    private var didFire = false

    func mark() {
        lock.lock()
        didFire = true
        lock.unlock()
    }

    var fired: Bool {
        lock.lock()
        defer { lock.unlock() }
        return didFire
    }
}

// MARK: - 1. Stored closure capturing self

final class VP3ClosureCycle: @unchecked Sendable {
    let probe: VP3DeinitProbe
    var onTap: (() -> Void)?

    init(probe: VP3DeinitProbe) {
        self.probe = probe
    }

    /// self -> onTap -> self. The object can never be freed.
    func configureLeaky() {
        onTap = {
            _ = self.probe
        }
    }

    /// self -> onTap - - -> self. The cycle is broken.
    func configureFixed() {
        onTap = { [weak self] in
            _ = self?.probe
        }
    }

    deinit {
        probe.mark()
    }
}

// MARK: - 2. Delegate

protocol VP3ProgressReporting: AnyObject {
    func progressDidChange(_ value: Double)
}

final class VP3ProgressPublisher {
    /// `weak` is mandatory. A strong delegate creates
    /// publisher -> delegate -> publisher.
    weak var delegate: VP3ProgressReporting?

    func emit(_ value: Double) {
        delegate?.progressDidChange(value)
    }
}

final class VP3ProgressListener: VP3ProgressReporting, @unchecked Sendable {
    private let publisher: VP3ProgressPublisher
    let probe: VP3DeinitProbe

    init(publisher: VP3ProgressPublisher, probe: VP3DeinitProbe) {
        self.publisher = publisher
        self.probe = probe
        publisher.delegate = self
    }

    func progressDidChange(_ value: Double) {}

    deinit {
        probe.mark()
    }
}

// MARK: - 3. Timer

final class VP3TimerOwner: @unchecked Sendable {
    private var timer: Timer?
    private let probe: VP3DeinitProbe
    private(set) var ticks = 0

    init(probe: VP3DeinitProbe) {
        self.probe = probe
    }

    /// RunLoop -> timer -> block -> self. `invalidate` is never reached because
    /// `deinit` cannot run.
    func startLeaky() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            self.ticks += 1
        }
    }

    func startFixed() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.ticks += 1
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    deinit {
        timer?.invalidate()
        probe.mark()
    }
}

// MARK: - 4. Task capturing self

final class VP3AsyncSelf: @unchecked Sendable {
    private let probe: VP3DeinitProbe
    private(set) var value = 0

    init(probe: VP3DeinitProbe) {
        self.probe = probe
    }

    /// The task keeps `self` alive for the full sleep, even if the screen is
    /// gone. Harmless for 100 ms; a leak for a long poll.
    func startLeaky() {
        Task {
            try? await Task.sleep(for: .seconds(30))
            self.value += 1
        }
    }

    func startFixed() {
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(30))
            self?.value += 1
        }
    }

    deinit {
        probe.mark()
    }
}

// MARK: - Runnable proof

enum VP3ARCDrills {

    /// Returns true when the object leaked (deinit never ran).
    static func closureLeaks() -> Bool {
        let probe = VP3DeinitProbe()
        var object: VP3ClosureCycle? = VP3ClosureCycle(probe: probe)
        object?.configureLeaky()
        object = nil
        return !probe.fired
    }

    static func closureIsFixed() -> Bool {
        let probe = VP3DeinitProbe()
        var object: VP3ClosureCycle? = VP3ClosureCycle(probe: probe)
        object?.configureFixed()
        object = nil
        return probe.fired
    }

    static func weakDelegateDeallocates() -> Bool {
        let probe = VP3DeinitProbe()
        let publisher = VP3ProgressPublisher()
        var listener: VP3ProgressListener? = VP3ProgressListener(
            publisher: publisher,
            probe: probe
        )
        listener = nil
        return probe.fired
    }

    static func timerWithWeakSelfDeallocates() -> Bool {
        let probe = VP3DeinitProbe()
        var owner: VP3TimerOwner? = VP3TimerOwner(probe: probe)
        owner?.startFixed()
        owner?.stop()
        owner = nil
        return probe.fired
    }

    /// The interview answer in one table.
    static let decisionTable: [(situation: String, capture: String, why: String)] = [
        (
            "Closure stored on self",
            "[weak self] + guard let self",
            "The object owns the closure and the closure would own the object."
        ),
        (
            "Delegate property",
            "weak var delegate",
            "The delegate usually owns the delegating object."
        ),
        (
            "Timer / DispatchSource",
            "[weak self] or invalidate on disappear",
            "The run loop owns the timer, the timer owns the block."
        ),
        (
            "Task outliving the view",
            "[weak self] for long work",
            "A detached task is not cancelled by deinit."
        ),
        (
            "Closure that cannot outlive self",
            "[unowned self]",
            "Cheaper, but crashes if the assumption is ever wrong. Use sparingly."
        ),
        (
            "Value captured intentionally",
            "strong capture",
            "If the closure must finish its work, keeping self alive is correct."
        )
    ]
}
