import Foundation

public struct SessionDetails {
    public var cycles: Int
    public var inhaleDuration: Double
    public var exhaleDuration: Double
    public var pauseDuration: Double

}

public enum BreathPhase: String {
    case inhale = "Inspire"
    case hold   = "Prenda o ar"
    case exhale = "Expire"
    case rest   = "Descanse"
}

public final class SessionAudioManager {
    public typealias TickHandler = (_ totalElapsed: Int, _ phase: BreathPhase, _ secondsLeftInPhase: Int, _ cycle: Int, _ totalTime: Int) -> Void
    public typealias PhaseHandler = (_ phase: BreathPhase, _ cycle: Int) -> Void

    private enum State { case idle, running, paused, finished }

    private(set) var details: SessionDetails
    private var timer: DispatchSourceTimer?

    private(set) var currentCycle: Int = 0
    private(set) var currentPhase: BreathPhase = .inhale
    private var secondsLeft: Int = 0
    private var totalElapsed: Int = 0
    private var totalTime: Int { (Int(details.inhaleDuration) + Int(details.exhaleDuration) + Int(details.pauseDuration * 2)) * details.cycles }

    private var state: State = .idle
    private var isTimerSuspended = false

    private let onTick: TickHandler?
    private let onPhaseChange: PhaseHandler?
    private let onComplete: (() -> Void)?
    private let onPhaseCue: ((BreathPhase) -> Void)?
    private let onTickPulse: (() -> Void)?

    public init(
        details: SessionDetails,
        onTick: TickHandler? = nil,
        onPhaseChange: PhaseHandler? = nil,
        onComplete: (() -> Void)? = nil,
        onPhaseCue: ((BreathPhase) -> Void)? = nil,
        onTickPulse: (() -> Void)? = nil
    ) {
        self.details = details
        self.onTick = onTick
        self.onPhaseChange = onPhaseChange
        self.onComplete = onComplete
        self.onPhaseCue = onPhaseCue
        self.onTickPulse = onTickPulse
    }

    deinit { stop() }

    public func start() {
        stop()
        totalElapsed = 0
        currentCycle = 1
        transition(to: .inhale, seconds: seconds(details.inhaleDuration))

        let t = DispatchSource.makeTimerSource(queue: .main)
        // 1s inicial de delay para entrar no primeiro tick “cheio”
        t.schedule(deadline: .now() + 1, repeating: 1, leeway: .milliseconds(50))
        t.setEventHandler { [weak self] in
            guard let self else { return }
            self.onTickPulse?()
            self.totalElapsed += 1
            self.secondsLeft -= 1
            self.onTick?(self.totalElapsed, self.currentPhase, max(self.secondsLeft, 0), self.currentCycle, self.totalTime)

            if self.secondsLeft <= 0 {
                self.advance()
            }
        }
        timer = t
        state = .running
        isTimerSuspended = false
        t.resume()
    }

    public func pauseSession() {
        guard state == .running, let t = timer, !isTimerSuspended else { return }
        t.suspend()
        isTimerSuspended = true
        state = .paused
    }

    public func resumeSession() {
        guard state == .paused, let t = timer, isTimerSuspended else { return }
        t.resume()
        isTimerSuspended = false
        state = .running
        
    }

    public func stop() {
        guard let t = timer else { return }
        if isTimerSuspended {
            t.resume()
            isTimerSuspended = false
        }
        t.cancel()
        timer = nil
        state = .idle
    }

    private func advance() {
        switch currentPhase {
        case .inhale:
            if seconds(details.pauseDuration) > 0 {
                transition(to: .hold, seconds: seconds(details.pauseDuration))
            } else {
                transition(to: .exhale, seconds: seconds(details.exhaleDuration))
            }

        case .hold:
            transition(to: .exhale, seconds: seconds(details.exhaleDuration))

        case .exhale:
            if seconds(details.pauseDuration) > 0 {
                transition(to: .rest, seconds: seconds(details.pauseDuration))
            } else {
                nextCycleOrFinish()
            }

        case .rest:
            nextCycleOrFinish()
        }
    }

    private func nextCycleOrFinish() {
        if currentCycle < details.cycles {
            currentCycle += 1
            transition(to: .inhale, seconds: seconds(details.inhaleDuration))
        } else {
            stop()
            state = .finished
            onComplete?()
        }
    }

    private func transition(to phase: BreathPhase, seconds: Int) {
        currentPhase = phase
        secondsLeft = seconds
        onPhaseChange?(phase, currentCycle)
        onPhaseCue?(phase)
    }

    private func seconds(_ d: Double) -> Int { max(0, Int(ceil(d))) }
}
