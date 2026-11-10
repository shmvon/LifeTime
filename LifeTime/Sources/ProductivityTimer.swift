import Foundation
import Combine
import AppKit

public final class ProductivityTimerManager: ObservableObject {
    @Published public var activeDurationMinutes: Int? = nil
    @Published public var remainingSeconds: Int = 0
    @Published public var isRunning: Bool = false

    private var timer: AnyCancellable?

    public init() {}

    public func start(minutes: Int) {
        self.activeDurationMinutes = minutes
        self.remainingSeconds = minutes * 60
        self.isRunning = true

        timer?.cancel()
        timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.remainingSeconds > 0 {
                    self.remainingSeconds -= 1
                } else {
                    self.stop()
                    NSSound.beep()
                }
            }
    }

    public func stop() {
        self.isRunning = false
        self.activeDurationMinutes = nil
        self.remainingSeconds = 0
        timer?.cancel()
        timer = nil
    }

    public var formattedRemaining: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

