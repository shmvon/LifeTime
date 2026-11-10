import SwiftUI
import AppKit

struct PopoverView: View {
    @ObservedObject var store: SchemeStore
    @ObservedObject var clock: ClockManager
    @ObservedObject var prodTimer: ProductivityTimerManager
    @ObservedObject var focusTarget: FocusTargetManager

    @State private var isExpanded: Bool = false
    @State private var selectedTab: Tab = .day
    @State private var expandedHeight: CGFloat = 280

    enum Tab: String, CaseIterable {
        case day = "Day"
        case week = "Week"
        case stats = "Stats"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            headerBar
            currentActivityLine
            productivityTimerBar
            focusTargetLine
            expandCollapseToggle

            if isExpanded {
                Divider()
                expandedContent
                heightDragHandle
            }

            Divider()
            footerBar
        }
        .frame(width: isExpanded ? (selectedTab == .week ? 490 : 360) : 330)
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .onAppear {
            // Don't let the focus field grab the cursor when the popover opens.
            DispatchQueue.main.async { NSApp.keyWindow?.makeFirstResponder(nil) }
        }
        .animation(.easeInOut(duration: 0.22), value: isExpanded)
        .animation(.easeInOut(duration: 0.18), value: selectedTab)
    }

    // Header with readable scheme display name and switcher
    private var headerBar: some View {
        let currentItem = store.availableSchemes.first(where: { $0.fileName == store.activeSchemeId })
        let title = currentItem?.displayName ?? (store.currentScheme?.name ?? store.activeSchemeId)

        return HStack {
            Menu {
                ForEach(store.availableSchemes) { item in
                    Button(action: {
                        store.selectScheme(item.fileName)
                    }) {
                        HStack {
                            Text(item.displayName)
                            if item.fileName == store.activeSchemeId {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
                Divider()
                Button(action: {
                    openNewSchemeDialog()
                }) {
                    Label("New Scheme...", systemImage: "plus")
                }
            } label: {
                HStack(spacing: 4) {
                    Text(title)
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            .menuStyle(.borderlessButton)
            .fixedSize()

            Spacer()

            if !store.warnings.isEmpty {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.yellow)
                    .help("\(store.warnings.count) warnings in scheme file")
            }
        }
        .padding(.bottom, 2)
    }

    // One-line clean activity display: High-contrast white symbol + Activity Name + Timeframe + Remaining (h and m)
    private var currentActivityLine: some View {
        let scheme = store.currentScheme
        let currentBlock = scheme?.currentBlock(for: clock.currentDay, minuteOfDay: clock.minuteOfDay)
        let actName = currentBlock?.activityName ?? "FREE"
        let actDef = scheme?.activity(for: actName) ?? ActivityDefinition.fallback

        let duration = max(1, (currentBlock?.durationMinutes ?? 60))
        let elapsed = max(0, clock.minuteOfDay - (currentBlock?.startMinute ?? 0))
        let remaining = max(0, duration - elapsed)

        return HStack(spacing: 8) {
            // High-contrast icon badge
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(actDef.color)
                    .frame(width: 24, height: 24)
                Image(systemName: actDef.symbol)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
            }

            // Activity label
            Text(actName)
                .font(.system(.body, design: .rounded, weight: .bold))

            // Timeframe
            Text(currentBlock?.formattedTimeRange ?? "All Day")
                .font(.system(.callout, design: .monospaced))
                .foregroundColor(.secondary)

            Spacer()

            // Remaining duration formatted in hours and minutes
            Text(formatRemaining(remaining))
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 3)
        .padding(.horizontal, 4)
    }

    // Productivity timer (30m/1h/2h/5h/∞); also keeps the Mac awake while running
    private var productivityTimerBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "timer")
                .font(.caption2)
                .foregroundColor(.secondary)

            if prodTimer.isRunning {
                Text(prodTimer.formattedRemaining)
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .foregroundColor(.accentColor)

                Button("Stop") {
                    prodTimer.stop()
                }
                .buttonStyle(.borderless)
                .font(.caption2)
                .foregroundColor(.red)
            } else {
                Text("Timer:")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                ForEach([("30m", 30), ("1h", 60), ("2h", 120), ("5h", 300), ("∞", 0)], id: \.0) { label, mins in
                    Button(label) {
                        if mins == 0 { prodTimer.startInfinite() } else { prodTimer.start(minutes: mins) }
                    }
                    .buttonStyle(.borderless)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.secondary.opacity(0.12))
                    )
                    .help(mins == 0 ? "Keep awake until stopped" : "Timer + keep Mac awake for \(label)")
                }
            }

            Spacer()
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
    }

    // Focus Target editable input line
    private var focusTargetLine: some View {
        HStack(spacing: 6) {
            Image(systemName: "target")
                .font(.caption2)
                .foregroundColor(.secondary)

            Text("Focus:")
                .font(.caption2)
                .foregroundColor(.secondary)

            TextField("e.g. Write chapter 2...", text: $focusTarget.targetText)
                .textFieldStyle(.plain)
                .font(.system(size: 11))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondary.opacity(0.08))
                )
                .onSubmit { NSApp.keyWindow?.makeFirstResponder(nil) }

            if !focusTarget.targetText.isEmpty {
                Button(action: {
                    focusTarget.clear()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
    }

    // Toggle arrow to extend the planning: "show more"
    private var expandCollapseToggle: some View {
        Button(action: {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
        }) {
            HStack(spacing: 4) {
                Text(isExpanded ? "show less" : "show more")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // Expanded section: Day, Week, Stats with adjustable height
    private var expandedContent: some View {
        VStack(spacing: 8) {
            Picker("", selection: $selectedTab) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.top, 2)

            Group {
                switch selectedTab {
                case .day:
                    DayScheduleView(store: store, clock: clock)
                case .week:
                    WeekScheduleView(store: store, clock: clock)
                case .stats:
                    StatsScheduleView(store: store)
                }
            }
            .frame(height: expandedHeight)
        }
        .padding(.vertical, 4)
    }

    // Bottom draggable handle to adjust box height
    private var heightDragHandle: some View {
        HStack {
            Spacer()
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color.secondary.opacity(0.35))
                .frame(width: 32, height: 4)
            Spacer()
        }
        .frame(height: 10)
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onChanged { value in
                    let newHeight = expandedHeight + value.translation.height
                    expandedHeight = min(max(newHeight, 180), 550)
                }
        )
    }

    private var footerBar: some View {
        HStack {
            Button("Edit Scheme...") {
                openEditSchemeDialog()
            }
            .buttonStyle(.borderless)
            .font(.caption)

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.borderless)
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.top, 2)
    }

    private func formatRemaining(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if h > 0 && m > 0 {
            return "\(h)h \(m)m left"
        } else if h > 0 {
            return "\(h)h left"
        } else {
            return "\(m)m left"
        }
    }

    private func openEditSchemeDialog() {
        let schemeText = store.currentSchemeText()
        let schemeId = store.activeSchemeId

        let alert = NSAlert()
        alert.icon = nil // Suppress default app icon
        alert.messageText = "Edit Scheme: \(schemeId)"
        alert.informativeText = "Customize activities, SF Symbols, colors, and schedule blocks below."
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")

        // Main custom accessory container
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 480, height: 320))

        // Monospaced text editor inside scrollview
        let scrollView = NSScrollView(frame: NSRect(x: 0, y: 36, width: 480, height: 280))
        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 480, height: 280))
        textView.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        textView.isRichText = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.string = schemeText
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]

        scrollView.documentView = textView
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .bezelBorder
        container.addSubview(scrollView)

        // Bottom helper bar inside dialog
        let symbolLinkButton = NSButton(frame: NSRect(x: 0, y: 4, width: 140, height: 24))
        symbolLinkButton.title = "Browse SF Symbols ↗"
        symbolLinkButton.bezelStyle = .inline
        symbolLinkButton.target = ActionHelper.shared
        symbolLinkButton.action = #selector(ActionHelper.openSFSymbolsLink)
        container.addSubview(symbolLinkButton)

        let folderButton = NSButton(frame: NSRect(x: 148, y: 4, width: 140, height: 24))
        folderButton.title = "Open Schemes Folder"
        folderButton.bezelStyle = .inline
        folderButton.target = ActionHelper.shared
        folderButton.action = #selector(ActionHelper.openSchemesFolder)
        container.addSubview(folderButton)

        alert.accessoryView = container

        NSApp.activate(ignoringOtherApps: true)
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let updatedText = textView.string
            store.saveSchemeText(updatedText)
        }
    }

    private func openNewSchemeDialog() {
        let alert = NSAlert()
        alert.icon = nil
        alert.messageText = "Create New Scheme"
        alert.informativeText = "Enter a file name for the new scheme:"
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        input.placeholderString = "my-custom-schedule"
        alert.accessoryView = input

        NSApp.activate(ignoringOtherApps: true)
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let name = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                store.createNewScheme(fileName: name, templateContent: SchemeTemplates.baselineNewScheme)
                openEditSchemeDialog()
            }
        }
    }
}

// Action helper target for AppKit NSAlert accessory buttons
final class ActionHelper: NSObject {
    static let shared = ActionHelper()

    @objc func openSFSymbolsLink() {
        if let url = URL(string: "https://developer.apple.com/sf-symbols/") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func openSchemesFolder() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("LifeTime/schemes", isDirectory: true)
        NSWorkspace.shared.open(dir)
    }
}

// Day schedule vertical timeline with left margin
struct DayScheduleView: View {
    @ObservedObject var store: SchemeStore
    @ObservedObject var clock: ClockManager

    var body: some View {
        let blocks = store.currentScheme?.blocks(for: clock.currentDay) ?? []
        ScrollView {
            VStack(spacing: 4) {
                ForEach(blocks) { block in
                    let isCurrent = clock.minuteOfDay >= block.startMinute && clock.minuteOfDay < block.endMinute
                    let def = store.currentScheme?.activity(for: block.activityName) ?? ActivityDefinition.fallback

                    HStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(def.color)
                                .frame(width: 18, height: 18)
                            Image(systemName: def.symbol)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        }

                        Text(block.activityName)
                            .font(.system(.subheadline, design: .rounded, weight: isCurrent ? .bold : .regular))

                        Spacer()

                        Text(block.formattedTimeRange)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 5)
                            .fill(isCurrent ? def.color.opacity(0.18) : Color.clear)
                    )
                }
            }
            .padding(.vertical, 2)
        }
    }
}

// 7-day 24h matrix with increased font size
struct WeekScheduleView: View {
    @ObservedObject var store: SchemeStore
    @ObservedObject var clock: ClockManager

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            VStack(spacing: 3) {
                HStack(spacing: 3) {
                    Text("")
                        .frame(width: 38)
                    ForEach(DayOfWeek.allCases, id: \.self) { d in
                        Text(d.shortName)
                            .font(.system(size: 11, weight: .bold))
                            .frame(width: 58)
                            .foregroundColor(d == clock.currentDay ? .accentColor : .primary)
                    }
                }

                ForEach(0..<24, id: \.self) { h in
                    HStack(spacing: 3) {
                        Text(String(format: "%02d:00", h))
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.secondary)
                            .frame(width: 38)

                        ForEach(DayOfWeek.allCases, id: \.self) { d in
                            let minute = h * 60 + 30
                            let block = store.currentScheme?.currentBlock(for: d, minuteOfDay: minute)
                            let def = store.currentScheme?.activity(for: block?.activityName ?? "FREE") ?? ActivityDefinition.fallback
                            let isNow = d == clock.currentDay && (clock.minuteOfDay / 60 == h)

                            ZStack {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(def.color)
                                if isNow {
                                    RoundedRectangle(cornerRadius: 3)
                                        .stroke(Color.primary, lineWidth: 1.5)
                                }
                                HStack(spacing: 3) {
                                    Image(systemName: def.symbol)
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                    Text(block?.activityName.prefix(2) ?? "")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .lineLimit(1)
                            }
                            .frame(width: 58, height: 20)
                            .help(block?.activityName ?? "")
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// Activity statistics view
struct StatsScheduleView: View {
    @ObservedObject var store: SchemeStore

    var body: some View {
        let stats = store.currentScheme.map { StatsCalculator.calculate(scheme: $0) } ?? []
        ScrollView {
            VStack(spacing: 5) {
                ForEach(stats) { stat in
                    let def = store.currentScheme?.activity(for: stat.activityName) ?? ActivityDefinition.fallback
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(def.color)
                                .frame(width: 18, height: 18)
                            Image(systemName: def.symbol)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        }

                        Text(stat.activityName)
                            .font(.caption)
                            .fontWeight(.medium)

                        Spacer()

                        Text(String(format: "%.1fh/wk (%.0f%%)", stat.weeklyHours, stat.share * 100))
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                }
            }
            .padding(.vertical, 2)
        }
    }
}
