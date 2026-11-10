import SwiftUI

@main
struct LifeTimeApp: App {
    @StateObject private var store = SchemeStore.shared

    init() {
        DispatchQueue.main.async { StatusItemMenu.shared.install(store: SchemeStore.shared) }
    }
    @StateObject private var clock = ClockManager()
    @StateObject private var prodTimer = ProductivityTimerManager()
    @StateObject private var focusTarget = FocusTargetManager()

    var body: some Scene {
        MenuBarExtra {
            PopoverView(store: store, clock: clock, prodTimer: prodTimer, focusTarget: focusTarget)
        } label: {
            HStack(spacing: 4) {
                if prodTimer.isRunning {
                    Image(systemName: "timer")
                    Text(prodTimer.formattedRemaining)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                } else {
                    let actName = store.currentScheme?.currentBlock(for: clock.currentDay, minuteOfDay: clock.minuteOfDay)?.activityName ?? "FREE"
                    let actDef = store.currentScheme?.activity(for: actName) ?? ActivityDefinition.fallback

                    Image(systemName: actDef.symbol)
                }

                if !focusTarget.targetText.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text(focusTarget.targetText.trimmingCharacters(in: .whitespaces))
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}
