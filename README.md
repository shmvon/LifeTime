# LifeTime

macOS Menu Bar app displaying weekly schedules and real-time activity status from plain-text scheme files.

## Project Structure
- `schemes/standard-week.lifetime`: Default scheme converted directly from `daily structure.xlsx`.
- `scripts/xlsx_to_lifetime.py`: Python CLI converter from Excel schedule grids to `.lifetime` text files.
- `scripts/verify_scheme.py`: Verifies hour distribution totals and percentages.
- `LifeTime/Sources/`:
  - `Model.swift`: `DayOfWeek`, `ActivityDefinition`, `ScheduleBlock`, `Scheme`.
  - `Parser.swift`: Plain-text scheme parser supporting day ranges, midnight wraparounds, overrides, and error diagnostics.
  - `Stats.swift`: Calculates hours per week, hours per day, and percentage shares.
  - `Store.swift`: Manages schemes folder (`~/Library/Application Support/LifeTime/schemes/`), live reloads via file system events.
  - `Clock.swift`: System clock manager, wake-from-sleep listener, and minute ticks.
  - `Views.swift`: SwiftUI Popover interface with compact current activity card, down-arrow expansion to day timeline, week grid, and statistics.
  - `LifeTimeApp.swift`: `MenuBarExtra` entry point with dynamic SF Symbol.
- `Resources/`: `Info.plist` and `AppIcon.icns` (regenerate the icon with `swift scripts/make_icon.swift`).
- `VERSION`: app version; the build number is the commit count.


## Build

Needs Xcode or only the Command Line Tools (`xcode-select --install`).

| Command | Result |
| --- | --- |
| `bash build.sh` | Dialog: name suffix and install location (defaults: no suffix, `/Applications`; Return builds) |
| `bash build.sh --no-dialog` | `LifeTime.app` into `/Applications` |
| `bash build.sh --here` | `LifeTime.app` in this folder |
| `bash build.sh --suffix NAME` | `LifeTime_NAME.app` |
| `bash build.sh --zip` | Also `dist/LifeTime-<version>.zip` |
| `bash build.sh --clean` | Flush the build cache first |

The build cache lives in `/private/tmp/LifeTime_build` (not in the synced folder) and is reused, so rebuilds take seconds. The script tries the newest macOS SDK first and falls back to an older one when the Command Line Tools lack SwiftUI's macro plugin. A running copy is quit and reopened after install.
