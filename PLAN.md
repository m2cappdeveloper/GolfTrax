# GolfTrax V1 - Golf Scoring App

## Context

Building out the initial UI and functionality for GolfTrax, a SwiftUI golf scoring app. The project already has SwiftData models (Course, Tee, Round) and an app shell with a placeholder MainTabView. The goal is a functional v1 where users can add courses (real or simulator), log rounds with total score/putts/mulligans, and see basic stats.

## Model Updates

### New: `GolfTrax/Models/RoundType.swift`
- `RoundType` enum: `front9`, `back9`, `full18` (String raw value, Codable, CaseIterable)
- Computed properties: `displayName`, `holeCount`

### Modify: `GolfTrax/Models/Round.swift`
- Add `roundType: RoundType` stored property (default `.full18`)
- Update init to accept `roundType`
- Update `scoreRelativeToPar` to use front9Par/back9Par from tee when applicable

### Modify: `GolfTrax/Models/Tee.swift`
- Add optional fields: `front9Par: Int?`, `back9Par: Int?`, `front9Yardage: Int?`, `back9Yardage: Int?`
- Add to init as optional params with nil defaults

## Tab Structure

### Modify: `GolfTrax/Views/MainTabView.swift`
- Replace placeholder with `TabView` containing 3 tabs:
  - **Rounds** (flag.fill) - landing tab, shows `RoundListView`
  - **Courses** (map.fill) - shows `CourseListView`
  - **Stats** (chart.bar.fill) - shows `StatsView`

## Utility

### New: `GolfTrax/Utilities/ColorExtension.swift`
- `Color` extension to init from hex string (needed for tee color display)

## Reusable Components (Views/Components/)

### New: `ScoreDisplayView.swift`
- Shows score + relative-to-par text with color coding (green = under, red = over, default = even)

### New: `TeeColorIndicator.swift`
- Small colored circle from tee hex color

### New: `RoundRowView.swift`
- Row for round list: course name, date, score, round type badge

### New: `CourseRowView.swift`
- Row for course list: name, location, simulator icon if applicable

## Course Views (Views/Courses/)

### New: `CourseListView.swift`
- NavigationStack with @Query for courses sorted by name
- Searchable list with NavigationLinks to CourseDetailView
- Toolbar "+" to present CourseFormView as sheet
- ContentUnavailableView for empty state

### New: `CourseDetailView.swift`
- Sections: info, tees list, recent rounds at this course
- Toolbar: edit (CourseFormView), add tee (TeeFormView)

### New: `CourseFormView.swift`
- Add/Edit form (sheet): name, city, state, country, numberOfHoles picker (9/18), isSimulatorCourse toggle
- Accepts optional Course for edit mode

### New: `TeeFormView.swift`
- Add/Edit tee form (sheet): name, color picker (common colors), totalPar, totalYardage
- Optional 9-hole details in DisclosureGroup: front9Par, back9Par, front9Yardage, back9Yardage
- Optional courseRating, slopeRating

## Round Views (Views/Rounds/)

### New: `RoundListView.swift`
- NavigationStack with @Query for rounds sorted by date descending
- List with RoundRowView, NavigationLink to RoundDetailView
- Toolbar "+" to present RoundFormView as sheet
- Swipe-to-delete
- ContentUnavailableView for empty state

### New: `RoundFormView.swift` (core feature)
- Score entry form presented as sheet with NavigationStack
- **Course section**: Course picker, Tee picker (updates when course changes)
- **Round Details section**: RoundType segmented picker (Front 9 / Back 9 / Full 18), DatePicker
- **Score section**: Stepper for totalScore (starts at par), optional stepper for putts, optional stepper for mulligans
- **Notes section**: TextField for notes
- Validates course + tee selected before save
- Handles case where no courses exist yet

### New: `RoundDetailView.swift`
- Score summary with large score display and relative-to-par
- Course/tee info, date, putts, mulligans, notes
- Toolbar: delete with confirmation

## Stats View (Views/Stats/)

### New: `StatsView.swift`
- NavigationStack with @Query for all rounds
- Basic computed stats: total rounds played, average score (full 18 only), best score, average putts
- ContentUnavailableView when no rounds exist

## Build Order

1. Models: RoundType.swift, modify Round.swift, modify Tee.swift
2. Utility: ColorExtension.swift
3. Components: ScoreDisplayView, TeeColorIndicator, RoundRowView, CourseRowView
4. Course forms: CourseFormView, TeeFormView
5. Course views: CourseDetailView, CourseListView
6. Round form: RoundFormView
7. Round views: RoundDetailView, RoundListView
8. Stats: StatsView
9. Wire up: MainTabView

## File Summary

**New files (14):** RoundType.swift, ColorExtension.swift, ScoreDisplayView.swift, TeeColorIndicator.swift, RoundRowView.swift, CourseRowView.swift, CourseListView.swift, CourseDetailView.swift, CourseFormView.swift, TeeFormView.swift, RoundListView.swift, RoundFormView.swift, RoundDetailView.swift, StatsView.swift

**Modified files (3):** Round.swift, Tee.swift, MainTabView.swift

## Verification

1. Build the project in Xcode (`xcodebuild build`) to confirm compilation
2. Launch in simulator - verify tab bar with 3 tabs, Rounds as landing
3. Add a course (both real and simulator) - verify persistence
4. Add tees to the course
5. Log a round - verify course/tee picker, round type selection, score entry
6. Check round appears in Rounds list with correct display
7. Check Stats tab shows computed values
8. Kill and relaunch app - verify all data persists
