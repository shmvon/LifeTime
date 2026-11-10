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
  - `main.swift`: `MenuBarExtra` entry point with dynamic SF Symbol.
- `.project/`:
  - `braincode.md`, `git.md`, `legacy.md`, `workplan.md`.

