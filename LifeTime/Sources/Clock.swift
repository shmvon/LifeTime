import Foundation
import Combine
import AppKit

public final class ClockManager: ObservableObject {
    @Published public var now: Date = Date()
    @Published public var currentDay: DayOfWeek = .mon
    @Published public var minuteOfDay: Int = 0

    private var timer: AnyCancellable?

    public init() {
        updateTime()
        // Align with the minute tick
        let sub = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in
                self?.updateTime()
            }
        self.timer = sub

        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateTime()
        }
    }

    public func updateTime() {
        let calendar = Calendar.current
        let date = Date()
        self.now = date
        let weekday = calendar.component(.weekday, from: date)
        // 1=Sun, 2=Mon... in Gregorian Calendar
        switch weekday {
        case 1: currentDay = .sun
        case 2: currentDay = .mon
        case 3: currentDay = .tue
        case 4: currentDay = .wed
        case 5: currentDay = .thu
        case 6: currentDay = .fri
        case 7: currentDay = .sat
        default: currentDay = .mon
        }

        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        self.minuteOfDay = hour * 60 + minute
    }
}

