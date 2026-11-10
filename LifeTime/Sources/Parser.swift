import Foundation

public struct ParseWarning: Identifiable {
    public let id = UUID()
    public let line: Int
    public let message: String
}

public struct ParseResult {
    public let scheme: Scheme
    public let warnings: [ParseWarning]
}

public enum SchemeParser {
    public static func extractSchemeName(from text: String, defaultName: String) -> String {
        let lines = text.components(separatedBy: .newlines)
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("#") {
                let comment = trimmed.dropFirst().trimmingCharacters(in: .whitespaces)
                let lower = comment.lowercased()
                if lower.hasPrefix("scheme:") || lower.hasPrefix("name:") {
                    let parts = comment.split(separator: ":", maxSplits: 1)
                    if parts.count == 2 {
                        let name = parts[1].trimmingCharacters(in: .whitespaces)
                        if !name.isEmpty { return name }
                    }
                }
            }
        }
        return defaultName
    }

    public static func parse(text: String, defaultName: String = "Scheme") -> ParseResult {
        let schemeName = extractSchemeName(from: text, defaultName: defaultName)
        var activities: [String: ActivityDefinition] = [:]
        var warnings: [ParseWarning] = []
        var rawDayMinutes: [DayOfWeek: [String?]] = [:]
        for d in DayOfWeek.allCases {
            rawDayMinutes[d] = Array(repeating: nil, count: 1440)
        }

        let lines = text.components(separatedBy: .newlines)
        for (idx, rawLine) in lines.enumerated() {
            let lineNum = idx + 1
            let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }

            if trimmed.hasPrefix("@activity") {
                let parts = trimmed.split(whereSeparator: { $0.isWhitespace }).map(String.init)
                // Format: @activity <NAME> <SYMBOL> <HEX_COLOR>
                if parts.count >= 4 {
                    let name = parts[1].uppercased()
                    let symbol = parts[2]
                    let hex = parts[3]
                    activities[name] = ActivityDefinition(name: name, symbol: symbol, hexColor: hex)
                } else if parts.count == 3 {
                    let name = parts[1].uppercased()
                    let symbol = parts[2]
                    activities[name] = ActivityDefinition(name: name, symbol: symbol)
                } else {
                    warnings.append(ParseWarning(line: lineNum, message: "Invalid @activity format. Expected: @activity NAME SYMBOL COLOR"))
                }
                continue
            }

            // Normal schedule line: <DAYS> <START>-<END> <ACTIVITY>
            let tokens = trimmed.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            guard tokens.count >= 3 else {
                warnings.append(ParseWarning(line: lineNum, message: "Malformed line: \(trimmed)"))
                continue
            }

            let daysToken = tokens[0]
            let timeToken = tokens[1]
            let activity = tokens[2].uppercased()

            guard let days = parseDays(daysToken) else {
                warnings.append(ParseWarning(line: lineNum, message: "Unrecognized day pattern: \(daysToken)"))
                continue
            }

            guard let (startMin, endMin) = parseTimeRange(timeToken) else {
                warnings.append(ParseWarning(line: lineNum, message: "Unrecognized time range: \(timeToken)"))
                continue
            }

            for day in days {
                if startMin <= endMin {
                    for m in startMin..<endMin {
                        rawDayMinutes[day]?[m] = activity
                    }
                } else {
                    // Midnight wraparound e.g. 23:00 to 07:00
                    for m in startMin..<1440 {
                        rawDayMinutes[day]?[m] = activity
                    }
                    // Next day morning
                    let nextDay = next(day: day)
                    for m in 0..<endMin {
                        rawDayMinutes[nextDay]?[m] = activity
                    }
                }
            }
        }

        // Build continuous blocks per day
        var resolvedBlocks: [ScheduleBlock] = []
        for day in DayOfWeek.allCases {
            guard let minutes = rawDayMinutes[day] else { continue }
            var currentAct: String? = nil
            var startM = 0
            for m in 0..<1440 {
                let act = minutes[m] ?? "FREE"
                if act != currentAct {
                    if let cur = currentAct {
                        resolvedBlocks.append(ScheduleBlock(day: day, startMinute: startM, endMinute: m, activityName: cur))
                    }
                    currentAct = act
                    startM = m
                }
            }
            if let cur = currentAct {
                resolvedBlocks.append(ScheduleBlock(day: day, startMinute: startM, endMinute: 1440, activityName: cur))
            }
        }

        let scheme = Scheme(name: schemeName, activities: activities, blocks: resolvedBlocks)
        return ParseResult(scheme: scheme, warnings: warnings)
    }

    private static func parseDays(_ token: String) -> [DayOfWeek]? {
        let upper = token.uppercased()
        if upper.contains("-") {
            let parts = upper.split(separator: "-").map { String($0) }
            guard parts.count == 2,
                  let d1 = DayOfWeek.from(string: parts[0]),
                  let d2 = DayOfWeek.from(string: parts[1]) else { return nil }
            if d1.rawValue <= d2.rawValue {
                return (d1.rawValue...d2.rawValue).compactMap { DayOfWeek(rawValue: $0) }
            } else {
                // e.g. FRI-MON
                let part1 = (d1.rawValue...7).compactMap { DayOfWeek(rawValue: $0) }
                let part2 = (1...d2.rawValue).compactMap { DayOfWeek(rawValue: $0) }
                return part1 + part2
            }
        } else if upper.contains(",") {
            let parts = upper.split(separator: ",").map { String($0) }
            var res: [DayOfWeek] = []
            for p in parts {
                guard let d = DayOfWeek.from(string: p) else { return nil }
                res.append(d)
            }
            return res
        } else {
            guard let d = DayOfWeek.from(string: upper) else { return nil }
            return [d]
        }
    }

    private static func parseTimeRange(_ token: String) -> (Int, Int)? {
        let parts = token.split(separator: "-").map { String($0) }
        guard parts.count == 2 else { return nil }
        guard let s = parseMinutes(parts[0]), let e = parseMinutes(parts[1]) else { return nil }
        return (s, e)
    }

    private static func parseMinutes(_ s: String) -> Int? {
        let cleaned = s.trimmingCharacters(in: .whitespaces)
        if cleaned == "24" || cleaned == "24:00" { return 1440 }
        let comps = cleaned.split(separator: ":").map { String($0) }
        if comps.count == 1, let h = Int(comps[0]) {
            return h * 60
        } else if comps.count == 2, let h = Int(comps[0]), let m = Int(comps[1]) {
            return h * 60 + m
        }
        return nil
    }

    private static func next(day: DayOfWeek) -> DayOfWeek {
        day == .sun ? .mon : DayOfWeek(rawValue: day.rawValue + 1)!
    }
}
