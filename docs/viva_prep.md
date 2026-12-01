# BuildEx — Viva Preparation

## 1. 30-sec intro (say first)
> BuildEx is UI-only Flutter app. Entry `main.dart → BuildExApp (app.dart)` with named routes. Each Figma PNG = one file in `features/<area>/<screen>.dart`. Shared UI in `resources/widgets/`, colors/fonts in `resources/theme/`, static data in `data/mock_data.dart`, table shapes in `models/`. No backend yet.

## 2. Folder structure (draw this if asked)
```
lib/
  main.dart → runApp(BuildExApp)
  app.dart → MaterialApp, theme, routes{} (28 routes)
  resources/theme/ → app_colors.dart (AppColors), app_text.dart (AppText)
  resources/widgets/ → 21 shared widgets (only Divya edits)
  models/ → 7 models (user, project, phase, daily_log, attendance, material, issue)
  data/mock_data.dart → MockData static lists
  features/<area>/<screen>.dart → one screen each
  features/<area>/widgets/ → private widget used by only that screen
```

How it works: `main` builds `BuildExApp`. `initialRoute: '/'` (Splash). `Navigator.pushNamed(context, route)` moves. Screens read `MockData`, never API.

## 3. Custom widgets (21) — what to say
| Widget | Use for |
|---|---|
| BuildExAppBar | teal 56px top bar on every page |
| BuildExBottomNav | cream bar Projects/Tasks/Team/Profile |
| PrimaryButton / SecondaryButton | yellow CTA / outline button |
| InfoCard | white rounded card container |
| AppTextField + validator | form input with validation |
| AppDropdown | DropdownButtonFormField for role/material/project |
| AppDateField | date input with showDatePicker + mounted check |
| StatusBadge, FilterChips, SegmentedStatus, SeverityChips | small labels / selectable chips |
| ChecklistRow, WorkerTile | checkbox row, worker row with Present switch |
| SearchField, SectionHeader, StatTriple (StatCard) | search, title+action row, 3-count stats |
| AlertBanner, HeroImageCard, CaptureBox | warning banner, image with title overlay, dashed upload box |
| ProgressRing | circular % ring |

Private (not shared): `ProjectCard, QuickActionCard, StockCard, IssueCard, PhaseProgressRow, ReportHistoryCard, SummaryRow, MiniStatCard`.

## 4. How you started (5 steps — faculty loves this)
1. Opened my PNG in `docs/figma_screens/`, listed sections top-to-bottom on paper.
2. Opened my stub in `features/...` (route + owner already set, never renamed).
3. Composed only with `resources/widgets/` + `MockData`. No hardcoded colors — used `AppColors.primary/accent`.
4. Forms: `GlobalKey<FormState>` + controllers + `validator:` + `dispose()` + `validate()` on submit.
5. `flutter run` side-by-side with PNG, tap all buttons, then branch→add one file→commit→push→PR.

## 5. Example answers (pick your screens)

**Splash (`/`, Stateful):** Scaffold>SafeArea>Column[Spacer, Center(Container 96 + CustomPaint tools + 2 Texts), Spacer, Progress]. `AnimationController 1500ms` drives `LinearProgressIndicator 0→0.45`, `Future.delayed 2200ms → pushReplacement /sign-in`. Stateful because animation + timer.

**Sign In / Create Account (Stateful + Form):** Scaffold>Center>SingleChildScrollView>Column[logo Container, titles, white Card>Form[TextFormField x2, Dropdown, ElevatedButton]]. `validate()` → `pushReplacement /projects`.

**List screen (e.g. My Projects / My Tasks / My Team — Stateless or Stateful):** Scaffold[BuildExAppBar, ListView/GridView of Cards from MockData, FAB, BuildExBottomNav]. Tap card → `pushNamed(detail route)`.

**Form + save (e.g. Add Project / Daily Progress / Report Issue):** Scaffold>Form(key)>ListView[InfoCard/AppTextField/AppDropdown/AppDateField/CaptureBox, PrimaryButton]. Save → `validate()` → snackbar + `pop`.

## 6. Top Q&A
1. **Stateless vs Stateful?** Stateless = static display (Hub, Dashboard). Stateful = input/toggle/animation (forms, checklist, splash). Need `setState`.
2. **Why dispose()?** Controllers leak memory. Every `TextEditingController/AnimationController` disposed in `dispose()`.
3. **GlobalKey<FormState>?** Validates all fields together via `_formKey.currentState!.validate()`.
4. **Why shared widgets?** One copy, same look. Fix once, updates everywhere. Else 28 different buttons.
5. **Where are routes?** Only `app.dart`. Members never add routes.
6. **Where is data from?** `MockData` static. `models/` are table shapes with `fromJson/toJson` for later backend.
7. **Why SingleChildScrollView + shrinkWrap?** 390px Figma base, small phones overflow. `NeverScrollableScrollPhysics` inside parent scroll.
8. **How navigation?** `pushNamed` (keep back), `pushReplacementNamed` (auth/tab switch), `pop` (save/cancel).
9. **AppColors?** `primary 0xFF0C6B6D` teal, `accent 0xFFFFC800` yellow, `background`, `card`, `textPrimary/Secondary`, `success/warning/danger`.
10. **Your role?** Divya: 10 screens + shared/app/models. Jainil: Hub + 8 children. Krisha: entry + tasks/team/profile (9). One branch = one screen = one PR.

## 7. Traps
- Never say backend/Firebase — it is UI-only, TSEE later.
- Never say you edited `app.dart/resources/models` unless you are Divya.
- If asked a widget you did not use: "That is shared, I reused it, Divya owns it."
- If asked code you forgot: point to file + line, explain section order, not line-by-line.
