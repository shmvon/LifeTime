import Foundation
import Combine
import AppKit
import IOKit.pwr_mgt

/// Countdown timer that doubles as a "Caffeine": while it runs, the Mac is
/// prevented from idle-sleeping (display and system).
public final class ProductivityTimerManager: ObservableObject {
    @Published public var activeDurationMinutes: Int? = nil
    @Published public var remainingSeconds: Int = 0
    @Published public var isRunning: Bool = false
    @Published public var isInfinite: Bool = false

    private var timer: AnyCancellable?
    private var displayAssertion: IOPMAssertionID = 0
    private var systemAssertion: IOPMAssertionID = 0

    public init() {}

    deinit { releaseAssertions() }

    public func start(minutes: Int) {
        begin(infinite: false, minutes: minutes)
    }

    public func startInfinite() {
        begin(infinite: true, minutes: nil)
    }

    private func begin(infinite: Bool, minutes: Int?) {
        timer?.cancel()
        self.isInfinite = infinite
        self.activeDurationMinutes = minutes
        self.remainingSeconds = (minutes ?? 0) * 60
        self.isRunning = true
        acquireAssertions()

        guard !infinite else { timer = nil; return }
        timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.remainingSeconds > 1 {
                    self.remainingSeconds -= 1
                } else {
                    self.stop()
                    NSSound.beep()
                }
            }
    }

    public func stop() {
        self.isRunning = false
        self.isInfinite = false
        self.activeDurationMinutes = nil
        self.remainingSeconds = 0
        timer?.cancel()
        timer = nil
        releaseAssertions()
    }

    private func acquireAssertions() {
        releaseAssertions()
        let reason = "LifeTime timer active" as CFString
        IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                    IOPMAssertionLevel(kIOPMAssertionLevelOn), reason, &displayAssertion)
        IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                                    IOPMAssertionLevel(kIOPMAssertionLevelOn), reason, &systemAssertion)
    }

    private func releaseAssertions() {
        if displayAssertion != 0 { IOPMAssertionRelease(displayAssertion); displayAssertion = 0 }
        if systemAssertion != 0 { IOPMAssertionRelease(systemAssertion); systemAssertion = 0 }
    }

    public var formattedRemaining: String {
        if isInfinite { return "∞" }
        let h = remainingSeconds / 3600
        let m = (remainingSeconds % 3600) / 60
        let s = remainingSeconds % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }
}
