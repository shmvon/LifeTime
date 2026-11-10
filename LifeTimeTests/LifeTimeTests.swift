import XCTest
@testable import LifeTime

final class LifeTimeTests: XCTestCase {
    func testParsingAndWeeklyStats() {
        let sample = """
        # Scheme: Test
        @activity SLEEP bed.double.fill #5B6C8F
        @activity WORK  briefcase.fill  #4C8BF5

        MON-SUN 00:00-08:00 SLEEP
        MON-FRI 09:00-17:00 WORK
        """

        let result = SchemeParser.parse(text: sample)
        XCTAssertEqual(result.scheme.name, "Test")
        XCTAssertTrue(result.warnings.isEmpty)

        let stats = StatsCalculator.calculate(scheme: result.scheme)
        let sleepStat = stats.first { $0.activityName == "SLEEP" }
        XCTAssertNotNil(sleepStat)
        XCTAssertEqual(sleepStat?.weeklyHours, 56.0)

        let workStat = stats.first { $0.activityName == "WORK" }
        XCTAssertNotNil(workStat)
        XCTAssertEqual(workStat?.weeklyHours, 40.0)
    }

    func testMidnightWrap() {
        let sample = """
        MON 23:00-07:00 SLEEP
        """
        let result = SchemeParser.parse(text: sample)
        let monBlocks = result.scheme.blocks(for: .mon)
        let tueBlocks = result.scheme.blocks(for: .tue)

        XCTAssertTrue(monBlocks.contains { $0.activityName == "SLEEP" && $0.startMinute == 1380 })
        XCTAssertTrue(tueBlocks.contains { $0.activityName == "SLEEP" && $0.endMinute == 420 })
    }
}

