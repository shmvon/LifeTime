import SwiftUI

public enum DayOfWeek: Int, CaseIterable, Codable, Comparable {
    case mon = 1, tue, wed, thu, fri, sat, sun

    public static func < (lhs: DayOfWeek, rhs: DayOfWeek) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var shortName: String {
        switch self {
        case .mon: return "MON"
        case .tue: return "TUE"
        case .wed: return "WED"
        case .thu: return "THU"
        case .fri: return "FRI"
        case .sat: return "SAT"
        case .sun: return "SUN"
        }
    }

    public static func from(string: String) -> DayOfWeek? {
        let upper = string.trimmingCharacters(in: .whitespaces).uppercased()
        switch upper {
        case "MON", "MONDAY": return .mon
        case "TUE", "TUESDAY": return .tue
        case "WED", "WEDNESDAY": return .wed
        case "THU", "THURSDAY": return .thu
        case "FRI", "FRIDAY": return .fri
        case "SAT", "SATURDAY": return .sat
        case "SUN", "SUNDAY": return .sun
        default: return nil
        }
    }
}

public struct ActivityDefinition: Identifiable, Hashable, Codable {
    public var id: String { name }
    public let name: String
    public let symbol: String // SF Symbol name
    public let hexColor: String

    public init(name: String, symbol: String = "circle.fill", hexColor: String = "#4C8BF5") {
        self.name = name
        self.symbol = symbol
        self.hexColor = hexColor
    }

    public var color: Color {
        Color(hex: hexColor) ?? .accentColor
    }

    public static let fallback = ActivityDefinition(name: "FREE", symbol: "circle.dashed", hexColor: "#8E8E93")
}

public struct ScheduleBlock: Identifiable, Hashable, Codable {
    public var id: String { "\(day.rawValue)-\(startMinute)-\(endMinute)-\(activityName)" }
    public let day: DayOfWeek
    public let startMinute: Int // 0 to 1440
    public let endMinute: Int   // 0 to 1440
    public let activityName: String

    public init(day: DayOfWeek, startMinute: Int, endMinute: Int, activityName: String) {
        self.day = day
        self.startMinute = startMinute
        self.endMinute = endMinute
        self.activityName = activityName
    }

    public var durationMinutes: Int {
        endMinute - startMinute
    }

    public var formattedTimeRange: String {
        let startH = startMinute / 60
        let startM = startMinute % 60
        let endH = endMinute / 60
        let endM = endMinute % 60
        return String(format: "%02d:%02d–%02d:%02d", startH, startM, endH, endM)
    }
}

public struct Scheme: Identifiable, Codable {
    public var id: String { name }
    public let name: String
    public let activities: [String: ActivityDefinition]
    public let blocks: [ScheduleBlock] // Resolved, sorted non-overlapping per day

    public init(name: String, activities: [String: ActivityDefinition], blocks: [ScheduleBlock]) {
        self.name = name
        self.activities = activities
        self.blocks = blocks
    }

    public func activity(for name: String) -> ActivityDefinition {
        activities[name] ?? ActivityDefinition(name: name)
    }

    public func currentBlock(for day: DayOfWeek, minuteOfDay: Int) -> ScheduleBlock? {
        blocks.first { $0.day == day && minuteOfDay >= $0.startMinute && minuteOfDay < $0.endMinute }
    }

    public func blocks(for day: DayOfWeek) -> [ScheduleBlock] {
        blocks.filter { $0.day == day }.sorted { $0.startMinute < $1.startMinute }
    }
}

extension Color {
    init?(hex: String) {
        var cleanHex = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if cleanHex.hasPrefix("#") {
            cleanHex.removeFirst()
        }
        guard cleanHex.count == 6, let rgbValue = UInt64(cleanHex, radix: 16) else {
            return nil
        }
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
