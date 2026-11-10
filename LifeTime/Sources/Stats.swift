import Foundation

public struct ActivityStat: Identifiable {
    public var id: String { activityName }
    public let activityName: String
    public let totalMinutes: Int
    public let weeklyHours: Double
    public let dailyHours: Double
    public let share: Double // 0.0 to 1.0
}

public enum StatsCalculator {
    public static func calculate(scheme: Scheme) -> [ActivityStat] {
        var minuteCounts: [String: Int] = [:]
        for block in scheme.blocks {
            minuteCounts[block.activityName, default: 0] += block.durationMinutes
        }

        let totalMinutes = 7 * 24 * 60 // 10080
        return minuteCounts.map { (name, mins) in
            let weeklyH = Double(mins) / 60.0
            let dailyH = weeklyH / 7.0
            let share = Double(mins) / Double(totalMinutes)
            return ActivityStat(activityName: name, totalMinutes: mins, weeklyHours: weeklyH, dailyHours: dailyH, share: share)
        }.sorted { $0.weeklyHours > $1.weeklyHours }
    }
}

