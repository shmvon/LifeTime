import Foundation

public enum SchemeTemplates {
    public static let baselineNewScheme = """
# Scheme: New Custom Scheme
# Define activities, symbols, and hourly blocks below.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  checklist             #A0A0A0
@activity WORK     briefcase.fill        #4C8BF5
@activity EXERCISE figure.run            #5CB85C
@activity LEISURE  cup.and.saucer.fill   #F0AD4E

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:00  ROUTINE
MON-FRI      08:00-12:00  WORK
MON-FRI      12:00-13:00  ROUTINE
MON-FRI      13:00-17:00  WORK
MON-FRI      17:00-18:00  EXERCISE
MON-FRI      18:00-20:00  ROUTINE
MON-FRI      20:00-23:00  LEISURE
MON-SUN      23:00-24:00  SLEEP

SAT-SUN      08:00-10:00  EXERCISE
SAT-SUN      10:00-13:00  LEISURE
SAT-SUN      13:00-14:30  ROUTINE
SAT-SUN      14:30-18:00  LEISURE
SAT-SUN      18:00-20:00  ROUTINE
SAT-SUN      20:00-23:00  LEISURE
"""

    public static let healthyLifestyle = """
# Scheme: Healthy lifestyle
# Original baseline weekly scheme from daily structure.xlsx with 8 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  checklist             #A0A0A0
@activity COMMUTE  car.fill              #D9B26F
@activity WORK     briefcase.fill        #4C8BF5
@activity EXERCISE figure.run            #5CB85C
@activity LEISURE  cup.and.saucer.fill   #F0AD4E

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON,WED,FRI  00:00-07:00  SLEEP
MON,WED,FRI  07:00-08:00  ROUTINE
MON,WED,FRI  08:00-09:00  COMMUTE
MON,WED,FRI  09:00-17:00  WORK
MON,WED,FRI  17:00-18:00  COMMUTE
MON,WED,FRI  18:00-20:00  ROUTINE
MON,WED,FRI  20:00-22:00  LEISURE
MON,WED,FRI  22:00-23:00  ROUTINE
MON,WED,FRI  23:00-24:00  SLEEP
TUE,THU      00:00-07:00  SLEEP
TUE,THU      07:00-08:00  ROUTINE
TUE,THU      08:00-09:00  COMMUTE
TUE,THU      09:00-17:00  WORK
TUE,THU      17:00-18:00  COMMUTE
TUE,THU      18:00-20:00  ROUTINE
TUE,THU      20:00-22:00  EXERCISE
TUE,THU      22:00-23:00  ROUTINE
TUE,THU      23:00-24:00  SLEEP
SAT          00:00-07:00  SLEEP
SAT          07:00-08:00  ROUTINE
SAT          08:00-12:00  LEISURE
SAT          12:00-14:00  ROUTINE
SAT          14:00-18:00  LEISURE
SAT          18:00-20:00  ROUTINE
SAT          20:00-22:00  LEISURE
SAT          22:00-23:00  ROUTINE
SAT          23:00-24:00  SLEEP
SUN          00:00-07:00  SLEEP
SUN          07:00-08:00  ROUTINE
SUN          08:00-12:00  EXERCISE
SUN          12:00-14:00  ROUTINE
SUN          14:00-18:00  LEISURE
SUN          18:00-20:00  ROUTINE
SUN          20:00-22:00  LEISURE
SUN          22:00-23:00  ROUTINE
SUN          23:00-24:00  SLEEP
"""

    public static let fourDayWorkweek = """
# Scheme: 4-day workweek
# Mon-Thu focused 9-hour workdays with a 3-day weekend. 8 hours of sleep daily.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  checklist             #A0A0A0
@activity WORK     briefcase.fill        #0A84FF
@activity EXERCISE figure.run            #32D74B
@activity LEISURE  sparkles              #FFD60A

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:00  ROUTINE
MON-THU      08:00-12:30  WORK
MON-THU      12:30-13:30  ROUTINE
MON-THU      13:30-18:00  WORK
MON-THU      18:00-19:00  EXERCISE
MON-THU      19:00-20:30  ROUTINE
MON-THU      20:30-23:00  LEISURE
MON-SUN      23:00-24:00  SLEEP

# Friday (Day Off)
FRI          08:00-10:00  EXERCISE
FRI          10:00-12:30  LEISURE
FRI          12:30-14:00  ROUTINE
FRI          14:00-18:00  LEISURE
FRI          18:00-20:00  ROUTINE
FRI          20:00-23:00  LEISURE

# Weekend
SAT-SUN      08:00-10:00  EXERCISE
SAT-SUN      10:00-13:00  LEISURE
SAT-SUN      13:00-14:30  ROUTINE
SAT-SUN      14:30-18:00  LEISURE
SAT-SUN      18:00-20:00  ROUTINE
SAT-SUN      20:00-23:00  LEISURE
"""

    public static let fiveDayWorkweek = """
# Scheme: 5-day workweek
# Traditional Monday-Friday workday schedule with commute and daily 8 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  checklist             #A0A0A0
@activity COMMUTE  car.fill              #D9B26F
@activity WORK     briefcase.fill        #4C8BF5
@activity EXERCISE figure.run            #5CB85C
@activity LEISURE  cup.and.saucer.fill   #F0AD4E

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:00  ROUTINE
MON-FRI      08:00-09:00  COMMUTE
MON-FRI      09:00-12:30  WORK
MON-FRI      12:30-13:30  ROUTINE
MON-FRI      13:30-17:00  WORK
MON-FRI      17:00-18:00  COMMUTE
MON-FRI      18:00-19:30  EXERCISE
MON-FRI      19:30-21:00  ROUTINE
MON-FRI      21:00-23:00  LEISURE
MON-SUN      23:00-24:00  SLEEP

# Weekend
SAT-SUN      08:00-10:00  EXERCISE
SAT-SUN      10:00-13:00  LEISURE
SAT-SUN      13:00-14:30  ROUTINE
SAT-SUN      14:30-18:00  LEISURE
SAT-SUN      18:00-20:00  ROUTINE
SAT-SUN      20:00-23:00  LEISURE
"""

    public static let trainingCamp = """
# Scheme: Training camp
# High-volume athletic conditioning, recovery, and nutrition with 9 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill                      #5B6C8F
@activity ROUTINE  fork.knife                           #A0A0A0
@activity TRAINING figure.run                           #FF3B30
@activity STRENGTH figure.strengthtraining.traditional  #FF9500
@activity RECOVERY figure.cooldown                      #34C759
@activity LEISURE  book.fill                            #5856D6

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:00  ROUTINE
MON-SAT      08:00-11:00  TRAINING
MON-SAT      11:00-12:30  RECOVERY
MON-SUN      12:30-14:00  ROUTINE
MON-SUN      14:00-15:00  SLEEP
MON-FRI      15:00-17:00  STRENGTH
MON-FRI      17:00-18:30  RECOVERY
MON-SUN      18:30-20:00  ROUTINE
MON-SUN      20:00-22:00  LEISURE
MON-SUN      22:00-23:00  ROUTINE
MON-SUN      23:00-24:00  SLEEP

# Saturday Afternoon (Half Rest)
SAT          15:00-18:30  LEISURE

# Sunday (Full Rest Day)
SUN          08:00-12:30  LEISURE
SUN          15:00-18:30  RECOVERY
"""

    public static let beachHoliday = """
# Scheme: Beach holiday
# Relaxing seaside getaway with leisurely mornings, beach time, walks, and 9 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  fork.knife            #A0A0A0
@activity BEACH    sun.max.fill          #FF9500
@activity WALK     figure.walk           #34C759
@activity LEISURE  wineglass.fill        #AF52DE

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-08:00  SLEEP
MON-SUN      08:00-09:30  ROUTINE
MON-SUN      09:30-13:00  BEACH
MON-SUN      13:00-14:30  ROUTINE
MON-SUN      14:30-15:30  SLEEP
MON-SUN      15:30-18:00  BEACH
MON-SUN      18:00-19:30  WALK
MON-SUN      19:30-21:30  ROUTINE
MON-SUN      21:30-24:00  LEISURE
"""

    public static let unemployed = """
# Scheme: Unemployed
# Structured job search, upskilling, personal projects, daily fitness, and 8 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP       bed.double.fill       #5B6C8F
@activity ROUTINE     checklist             #A0A0A0
@activity JOBSEARCH   envelope.open.fill    #007AFF
@activity UPSKILLING  laptopcomputer        #5856D6
@activity EXERCISE    figure.run            #34C759
@activity LEISURE     sparkles              #FF9500

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:30  ROUTINE
MON-FRI      08:30-11:30  JOBSEARCH
MON-FRI      11:30-12:30  EXERCISE
MON-SUN      12:30-13:30  ROUTINE
MON-FRI      13:30-16:30  UPSKILLING
MON-FRI      16:30-18:00  JOBSEARCH
MON-FRI      18:00-19:30  ROUTINE
MON-FRI      19:30-23:00  LEISURE
MON-SUN      23:00-24:00  SLEEP

# Weekend
SAT-SUN      08:30-10:30  EXERCISE
SAT-SUN      10:30-12:30  LEISURE
SAT-SUN      13:30-18:00  LEISURE
SAT-SUN      18:00-19:30  ROUTINE
SAT-SUN      19:30-23:00  LEISURE
"""

    public static let classes = """
# Scheme: Classes
# University / course semester schedule: lectures, campus commute, study blocks, and 8 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  checklist             #A0A0A0
@activity COMMUTE  tram.fill             #D9B26F
@activity CLASS    graduationcap.fill    #007AFF
@activity STUDY    book.closed.fill      #5856D6
@activity EXERCISE figure.run            #34C759
@activity LEISURE  cup.and.saucer.fill   #FF9500

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:00  ROUTINE
MON-FRI      08:00-09:00  COMMUTE
MON-FRI      09:00-12:30  CLASS
MON-SUN      12:30-13:30  ROUTINE
MON-FRI      13:30-16:00  CLASS
MON-FRI      16:00-17:00  COMMUTE
MON-FRI      17:00-19:00  STUDY
MON-FRI      19:00-20:00  EXERCISE
MON-FRI      20:00-21:30  ROUTINE
MON-FRI      21:30-23:00  LEISURE
MON-SUN      23:00-24:00  SLEEP

# Weekend
SAT-SUN      08:00-10:00  EXERCISE
SAT-SUN      10:00-12:30  STUDY
SAT-SUN      13:30-15:30  STUDY
SAT-SUN      15:30-18:30  LEISURE
SAT-SUN      18:30-20:00  ROUTINE
SAT-SUN      20:00-23:00  LEISURE
"""

    public static let exams = """
# Scheme: Exams
# Intensive revision and exam preparation schedule with regular breaks and 8 hours of sleep.

# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill       #5B6C8F
@activity ROUTINE  checklist             #A0A0A0
@activity REVISION brain.head.profile    #AF52DE
@activity EXAM     pencil.and.ruler.fill #FF3B30
@activity WALK     figure.walk           #34C759
@activity LEISURE  sparkles              #FF9500

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN      00:00-07:00  SLEEP
MON-SUN      07:00-08:00  ROUTINE
MON-FRI      08:00-11:30  REVISION
MON-FRI      11:30-12:30  WALK
MON-SUN      12:30-13:30  ROUTINE
MON-FRI      13:30-17:00  REVISION
MON-FRI      17:00-18:00  WALK
MON-FRI      18:00-19:30  ROUTINE
MON-FRI      19:30-21:30  REVISION
MON-FRI      21:30-23:00  LEISURE
MON-SUN      23:00-24:00  SLEEP

# Weekend
SAT-SUN      08:00-11:30  REVISION
SAT-SUN      11:30-12:30  WALK
SAT-SUN      13:30-16:30  REVISION
SAT-SUN      16:30-18:00  WALK
SAT-SUN      18:00-19:30  ROUTINE
SAT-SUN      19:30-23:00  LEISURE
"""

    public static let allPredefined: [(id: String, content: String)] = [
        ("4-day-workweek", fourDayWorkweek),
        ("5-day-workweek", fiveDayWorkweek),
        ("training-camp", trainingCamp),
        ("beach-holiday", beachHoliday),
        ("unemployed", unemployed),
        ("classes", classes),
        ("exams", exams),
        ("healthy-lifestyle", healthyLifestyle)
    ]
}
