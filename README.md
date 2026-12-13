# LifeTime

A macOS menu bar app that shows where you are in your weekly schedule. The schedule comes from a plain-text scheme file. The menu bar shows the symbol of the current activity and an optional focus line. The panel adds a timer that also keeps the Mac awake. Requires macOS 13 or later.

## Features

- **Menu bar item:** the SF Symbol of the current activity, or a countdown while a timer runs, followed by the focus text.
- **Panel:** the current activity with its time range and the time left, a scheme switcher (with Edit Scheme and New Scheme), the timer and the focus line.
- **Show more:** Day (timeline), Week (24 × 7 grid; hover a cell for the activity's full name) and Stats (hours and shares per activity). Drag the handle at the bottom to change the height.
- **Timer:** 5m, 10m, 15m, 20m, 30m, 1h, 2h, 5h or ∞. While it runs, the Mac does not go to idle sleep; ∞ keeps it awake until you press Stop.
- **Right-click menu** (menu bar item or panel): Edit Scheme, New Scheme, Launch at login, Quit.

## Scheme files

Schemes live in `~/Library/Application Support/LifeTime/schemes/` as `<name>.lifetime` files. On first launch the app writes its eight built-in schemes there. The app reloads the active scheme when its file changes, and lists parse problems as warnings in the panel header.

A scheme defines activities, then time blocks:

```text
# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>
@activity SLEEP    bed.double.fill  #5B6C8F
@activity WORK     briefcase.fill   #4C8BF5

# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>
MON-SUN  00:00-07:00  SLEEP
MON-FRI  09:00-17:00  WORK
```

- Days are `MON` to `SUN` (or full names), single or as a range such as `MON-FRI`.
- A block may cross midnight, e.g. `23:00-07:00`.
- Time not covered by a block counts as `FREE`.

## Project structure

- `LifeTime/Sources/`
  - `LifeTimeApp.swift`: app entry point and menu bar item.
  - `Model.swift`: days, activities, schedule blocks and schemes.
  - `Parser.swift`: scheme file parser with line-numbered warnings.
  - `Stats.swift`: hours per week and per day, and shares.
  - `Store.swift`: the schemes folder, built-in schemes, switching and live reload.
  - `Templates.swift`: the eight built-in schemes and the template for a new scheme.
  - `Clock.swift`: current day and minute, updated every second and after wake from sleep.
  - `ProductivityTimer.swift`: the timer and its keep-awake (power) assertion.
  - `FocusTarget.swift`: the focus text, saved between launches.
  - `Views.swift`: the panel, Day, Week and Stats views, scheme dialogs and right-click menu.
- `LifeTimeTests/`: tests for parsing, weekly statistics and blocks that cross midnight.
- `schemes/`: the built-in schemes as separate files, for reading and editing outside the app. The app uses the copies in `Templates.swift`.
- `scripts/`
  - `make_icon.swift`: draws the app icon and writes `Resources/AppIcon.icns`. Run `swift scripts/make_icon.swift` from the repository root.
  - `xlsx_to_lifetime.py`: converts a weekly Excel grid (hours 0–23 in rows 3–26, Monday to Sunday in columns C–I) to a scheme file. Run `python3 scripts/xlsx_to_lifetime.py <input.xlsx> <output.lifetime>`. Standard library only.
  - `verify_scheme.py`: prints the hours per week, hours per day and share of each activity in `schemes/standard-week.lifetime`, and compares the totals with fixed values from the spreadsheet that scheme was converted from. That file is the converter's default output and is not in this repository.
- `Resources/`: `Info.plist` and `AppIcon.icns`.
- `VERSION`: the app version. The build number is the commit count.
- `build.sh`: builds and installs the app (see below). `run.sh` opens the installed app.

## Build

Needs Xcode or only the Command Line Tools (`xcode-select --install`). Run the script with `bash`, from any folder:

| Command | Result |
| --- | --- |
| `bash build.sh` | Dialog: name suffix and install location (defaults: no suffix, `/Applications`; Return builds) |
| `bash build.sh --no-dialog` | `LifeTime.app` into `/Applications` |
| `bash build.sh --here` | `LifeTime.app` in this folder |
| `bash build.sh --suffix NAME` | `LifeTime_NAME.app` |
| `bash build.sh --zip` | Also `dist/LifeTime-<version>.zip` |
| `bash build.sh --clean` | Flush the build cache first |

- **Build cache:** `/private/tmp/LifeTime_build`, outside synced folders. It is kept, so a rebuild takes seconds.
- **SDK:** the script tries the newest macOS SDK first. It falls back to an older one when the Command Line Tools lack SwiftUI's macro plugin, and records the SDK it used in the binary.
- **Running copy:** quit before install and reopened after.
- **Signing:** with the self-signed certificate named in `SIGN_CERT` when the keychain has it, otherwise ad hoc. An ad-hoc build runs only on the Mac that built it.
