# Widget Viva Sheet — exact names, no guessing

Golden rule: name the **exact Dart class**. If faculty points and you are unsure,
say what it is composed of ("custom card built from Card + Column + Text") —
never invent a name. There is **no `Matrix` widget in Flutter**.

## The 5 traps (memorize these)

| Faculty points at | WRONG answer | CORRECT answer |
|---|---|---|
| Hub 2×2 action grid / photo grid / severity 2×2 | "matrix view" | **`GridView.count`** with `crossAxisCount: 2` |
| 65% ring (dashboard) | "progress bar" | **`CircularProgressIndicator`** (inside custom `ProgressRing`) |
| Straight bars (hub card, checklist, stock) | "progress ring" | **`LinearProgressIndicator`** |
| Attendance Present/Absent toggle | "checkbox" | **`Switch`** (inside custom `WorkerTile`) |
| Phase/task tick boxes | "switch" | **`CheckboxListTile`** (inside `ChecklistRow` / `TemplatePhaseRow`) |

## Scrolling — which one, where

- Whole pages scroll: **`SingleChildScrollView` + `Column`** (every form/detail screen).
- Item lists with gaps: **`ListView.separated`** (worker roll call, material entries, checklist rows, crew list).
- Horizontal chip row: **`SingleChildScrollView(scrollDirection: Axis.horizontal)` + `Row`** (`FilterChips`).

## Inputs — exact names

- Text boxes: **`TextFormField`** + `validator`, inside a `Form` with `GlobalKey<FormState>`; controllers created in `State`, released in `dispose()` (faculty pattern).
- Dropdowns: **`DropdownButtonFormField<String>`** (`AppDropdown`).
- Date boxes: read-only **`TextFormField`** + **`showDatePicker`** with `mounted` check (`AppDateField`).
- Attendance toggle: **`Switch`** with `activeThumbColor`.
- Filter pills: **`ChoiceChip`** (`FilterChips`).
- Segmented On Track/Delayed/Blocked + severity 2×2: custom containers in `GestureDetector` (`SegmentedStatus`, `SeverityChips` — severity grid itself is a `GridView.count`).

## Popups, buttons, bars

- Filter sheet / photo options: **`showModalBottomSheet`** (attendance filter, capture options).
- All feedback toasts: **`SnackBar`** via `ScaffoldMessenger`.
- Yellow CTAs: custom **`PrimaryButton`** (= `ElevatedButton`); outline variant **`SecondaryButton`** (= `OutlinedButton`); green Resolve = `PrimaryButton` with color params.
- Top bars: custom **`BuildExAppBar`** (= `AppBar`); bottom tabs: custom **`BuildExBottomNav`** (= `Container` + `Row` + `GestureDetector`).
- `+` buttons: **`FloatingActionButton`**.
- Badges/pills: custom **`StatusBadge`** (= `Container`); cards: **`InfoCard`** (= `Card`).

## Custom vs framework (say this)

"Shared + page widgets (`BuildExAppBar`, `ProjectCard`, `WorkerTile`…) are **custom
`StatelessWidget`s I composed from framework widgets** so all 28 screens stay
consistent. Screens holding input state are **`StatefulWidget`** (`_Nib...State`
with `setState`); display-only screens are **`StatelessWidget`**."

## If asked "which state management?"

Honest answer: "Local state with `StatefulWidget` + `setState`, static mock data
in `MockData` — TCIE-II is UI-only by rubric. Backend/BLoC wiring is the TSEE phase;
models already carry `fromJson`/`toJson` for it."

## If asked "how does navigation work?"

"Named routes in `app.dart` (`initialRoute: SplashScreen.route`, 28 entries),
`Navigator.pushNamed` forward, `Navigator.pop` back, `pushReplacementNamed` for
tab switches and auth handoffs so the back stack stays clean."
