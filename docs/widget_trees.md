# BuildEx — Widget Tree Structure (All Screens)

> Simple, shareable reference. Source: `BuildEx/buildex/lib/features/` + `lib/app.dart`.
> Pattern: `Scaffold > AppBar + Body + BottomNav / Button`

---

## 1. Splash Screen — `/`
File: `lib/features/splash/splash_screen.dart`

```
SplashScreen (Stateful)
└── Scaffold (bg #EFFBF9)
    └── SafeArea
        └── Column
            ├── Spacer(2)
            ├── Center
            │   └── Column
            │       ├── Container(96x96, teal)
            │       │   └── CustomPaint(_CrossedToolsPainter)
            │       ├── Text('BUILDEX')
            │       └── Text('Site Management Core')
            ├── Spacer(3)
            └── Padding(bottom:40)
                └── Column
                    ├── ClipRRect
                    │   └── AnimatedBuilder → LinearProgressIndicator (0.0→0.45)
                    └── Text('LOADING RESOURCES')
```

Logic: `AnimationController 1500ms` + `Future.delayed 2200ms → pushReplacement /sign-in`.

---

## 2. Create Account — `/create-account`
File: `lib/features/auth/create_account_screen.dart`

```
CreateAccountScreen (Stateful + Form)
└── Scaffold
    └── SafeArea → Center → SingleChildScrollView
        └── Column
            ├── Container(72x72) → CustomPaint(logo)
            ├── Text('Create Account')
            ├── Text('Join the professional...')
            └── Form(key)
                └── Column
                    ├── Label + TextFormField (Full Name)
                    ├── Label + TextFormField (Email)
                    ├── Label + DropdownButtonFormField (Choose Role)
                    ├── Label + TextFormField (Password + eye toggle)
                    ├── Label + TextFormField (Confirm Password)
                    ├── Text(disclaimer)
                    ├── ElevatedButton('SIGN UP →')
                    └── Row('Already have? Sign In')
```

Logic: `GlobalKey<FormState>`, 4 controllers, validate → `pushReplacement /projects`.

---

## 3. Sign In — `/sign-in`
File: `lib/features/auth/sign_in_screen.dart`

```
SignInScreen (Stateful + Form)
└── Scaffold
    └── SafeArea → Center → SingleChildScrollView
        └── Column
            ├── Container(76x76) → CustomPaint(logo)
            ├── Text('BuildEx')
            ├── Text('Precision management...')
            ├── Container(card, white, radius 20)
            │   └── Form(key)
            │       └── Column
            │           ├── Text('Sign In') + Text('Access your...')
            │           ├── Label + TextFormField (Username/Email)
            │           ├── Row(Label Password + 'Forgot Password?')
            │           ├── TextFormField (Password + visibility)
            │           ├── ElevatedButton('SIGN IN →')
            │           ├── Divider
            │           └── Row('Are you a Builder? Sign up')
            └── Text('CERTIFIED SITE RELIABILITY V4.2')
```

Logic: 2 controllers, validate → `pushReplacement /projects`. Sign up → `/create-account`.

---

## 4. My Projects — `/projects`
File: `lib/features/projects/my_projects_screen.dart`

```
MyProjectsScreen (Stateful, _isBuilder toggle)
└── Scaffold
    ├── BuildExAppBar(title:'My Projects', actions:[role toggle, search, bell])
    ├── ListView
    │   ├── Row(Column['3 Active','Q3...'] + Spacer + Filter chip)
    │   ├── Row(QuickActionCard[New Project*] + QuickActionCard[Analytics])
    │   └── ProjectCard x3 (name, location, badge, report, progress bar)
    ├── FloatingActionButton(+) → /projects/add
    └── BuildExBottomNav(index:0)
```

Logic: tap card → `/hub` (contractor) or `/dashboard` (builder).

---

## 5. Add New Project — `/projects/add`
File: `lib/features/projects/add_project_screen.dart`

```
AddProjectScreen (Stateful + Form)
└── Scaffold
    ├── BuildExAppBar('Add New Project')
    └── Form(key) → ListView
        ├── InfoCard
        │   └── Column
        │       ├── AppTextField(Project Name)
        │       ├── AppTextField(Client Name)
        │       ├── AppTextField(Location)
        │       ├── Row(AppDateField[Start] + AppDateField[End])
        │       └── AppDropdown(Assign Site Manager)
        ├── Text('CONSTRUCTION LIFECYCLE TEMPLATE')
        ├── TemplatePhaseRow x4 (checkbox + delete)
        ├── SecondaryButton('Add new site')
        ├── PrimaryButton('CREATE PROJECT') → pop if valid
        └── TextButton('Cancel')
```

---

## 6. Project Hub — `/hub`
File: `lib/features/hub/project_hub_screen.dart`

```
ProjectHubScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Project Hub')
    └── SingleChildScrollView
        └── Column
            ├── Row(Text('Metro Line Phase 2A') + StatusBadge[ACTIVE])
            ├── Text('Site ID: ML-2A-9902')
            ├── InfoCard → InkWell → /checklist
            │   └── Column(Row['Daily Report Progress','65%'] + LinearProgress + Text)
            ├── GridView(2 cols)
            │   ├── _actionCard(Progress Notes) → /daily-progress
            │   ├── _actionCard(Site Photos) → /site-photos
            │   ├── _actionCard(Labor Attendance) → /attendance
            │   └── _actionCard(Material Log) → /material-log
            ├── InfoCard → InkWell → /report-issue (Icon + Text + chevron)
            ├── HeroImageCard('Site Overview - Sector 4')
            └── PrimaryButton('SUBMIT DAILY REPORT') → /report-summary
```

---

## 7. Project Dashboard — `/dashboard`
File: `lib/features/dashboard/project_dashboard_screen.dart`

```
ProjectDashboardScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Metro Line Phase 2A' + bell)
    ├── ListView
    │   ├── HeroImageCard(North Corridor Sector 7)
    │   ├── InfoCard → Row(ProgressRing 65% + Column[StatusBadge, date, budget])
    │   ├── Row(MiniStatCard[SPENT TODAY] + MiniStatCard[TOTAL COST])
    │   ├── InfoCard → Column(Text DAILY SUMMARY + SummaryRow x4)
    │   └── PrimaryButton('VIEW DAILY REPORT DETAILS') → /report-audit
    └── BuildExBottomNav(index:0)
```

---

## 8. Daily Progress (Progress Notes) — `/daily-progress`
File: `lib/features/daily/daily_progress_screen.dart`

```
DailyProgressScreen (Stateful + Form)
└── Scaffold
    ├── BuildExAppBar('Daily Progress' + back + bell)
    └── SingleChildScrollView → Form(key)
        └── Column
            ├── Row(Text("Today's Progress") + StatusBadge[BT-2024-001])
            ├── Text('Log on-site...')
            ├── Text('Progress Status') + SegmentedStatus[On Track/Delayed/Blocked]
            ├── InfoCard → Column(Row['Daily Notes','x/500'] + TextFormField 5 lines)
            ├── Container(info banner, left teal border)
            ├── HeroImageCard('Concrete Pouring...')
            └── PrimaryButton('SAVE NOTES') → pop + snackbar
```

---

## 9. Site Photos — `/site-photos`
File: `lib/features/photos/site_photos_screen.dart`

```
SitePhotosScreen (Stateful)
└── Scaffold
    ├── BuildExAppBar('Site Photos' + back)
    └── SingleChildScrollView
        └── Column
            ├── Text(PROJECT NAME) + Text('Terminal 4 Expansion')
            ├── CaptureBox('Tap to Capture') → bottomSheet(camera/gallery)
            ├── SectionHeader('Recent Uploads','4 Photos')
            ├── GridView(2 cols) → _photoThumbnail(Image + time badge) x4
            ├── Container(Photo Guidelines + _guideline x3)
            └── PrimaryButton('SAVE PHOTOS') → pop
```

---

## 10. Worker Attendance — `/attendance`
File: `lib/features/attendance/worker_attendance_screen.dart`

```
WorkerAttendanceScreen (Stateful, search + toggle)
└── Scaffold
    ├── BuildExAppBar('Worker Attendance' + back)
    └── SingleChildScrollView
        └── Column
            ├── Text(CURRENT SITE) + Row(Icon + 'Harbor View...') + Text(Shift)
            ├── StatTriple[TOTAL | PRESENT | ABSENT]
            ├── SearchField('Search workers...')
            ├── SectionHeader('Worker Roll Call' + filter btn → bottomSheet)
            ├── ListView → WorkerTile(name, role, switch) xN
            └── PrimaryButton('SAVE ATTENDANCE') → pop
```

---

## 11. Attendance History — `/attendance/history`
File: `lib/features/attendance/attendance_history_screen.dart`

```
AttendanceHistoryScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Attendance History' + calendar)
    └── SingleChildScrollView
        └── Column
            ├── Container(Project/Date rows)
            ├── Row(_dateBox[Mon-Sat], Thu active)
            ├── StatTriple[Total Crew 12 | Present 10 | Absent 2]
            ├── SectionHeader('Crew Attendance','4 Records')
            ├── ListView → WorkerTile(badge PRESENT/ABSENT) x4
            └── ElevatedButton.icon("EDIT TODAY'S ATTENDANCE") → /attendance
```

---

## 12. Material Log — `/material-log`
File: `lib/features/materials/material_log_screen.dart`

```
MaterialLogScreen (Stateful + Form)
└── Scaffold
    ├── BuildExAppBar('Material Log' + back)
    └── SingleChildScrollView → Form
        └── Column
            ├── AlertBanner(Construction Phase: Foundation)
            ├── Container(form card)
            │   └── Column(AppDropdown[Material] + Row(AppTextField[Qty] + AppDropdown[Unit]) + ElevatedButton[ADD TO RECORD])
            ├── SectionHeader('Recent Entries' + View All)
            ├── ListView → _materialTile(icon, title, batch•time, amount+unit)
            ├── HeroImageCard('Site Inspection Ready')
            └── PrimaryButton('SAVE MATERIAL LOG') → pop
```

---

## 13. Material Stock Panel — `/stock`
File: `lib/features/stock/material_stock_screen.dart`

```
MaterialStockScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Material Stock Panel')
    ├── ListView
    │   ├── InfoCard(Row[Icon + '3 Materials Tracked'])
    │   ├── StockCard(Cement, LOW STOCK, 0.83 red)
    │   ├── StockCard(Sand, ON TRACK, 0.7 teal)
    │   └── StockCard(Rebar, ARRIVING, 0.35 yellow)
    └── Padding → PrimaryButton('+ Record Stock Delivery') → /stock/record
```

---

## 14. Record Stock Delivery — `/stock/record`
File: `lib/features/stock/record_delivery_screen.dart`

```
RecordDeliveryScreen (Stateful)
└── Scaffold
    ├── BuildExAppBar('Record Stock Delivery')
    ├── ListView
    │   ├── AppDropdown(Material Type)
    │   ├── Row(AppTextField[Quantity] + AppDropdown[Unit])
    │   ├── AppDateField(Delivery Date)
    │   ├── AppTextField(Supplier)
    │   └── AppTextField(Delivery Note, 4 lines)
    └── Padding → PrimaryButton('SUBMIT DELIVERY') → pop
```

---

## 15. Daily Report Summary — `/report-summary`
File: `lib/features/reports/daily_report_summary_screen.dart`

```
DailyReportSummaryScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Daily Report Summary' + back)
    └── SingleChildScrollView
        └── Column
            ├── Container(Project header: business icon + DATE + MANAGER)
            ├── Text(PHYSICAL PROGRESS) + Container(check icon + 'Ceiling...' + LinearProgress 33%)
            ├── Text(LABOR ATTENDANCE) + Container(10 PRESENT | 2 ABSENT + Finalized chip)
            ├── Text(DAILY MATERIAL LOG) + Container(Cement $400 + Sand $850 + Divider + TOTAL $1250)
            ├── Text(SITE ISSUES) + Container(warning + '1 Critical Defect...')
            ├── Row('UPLOADED PHOTOS (2)' + camera icon) + Row(Image x2 with time)
            ├── ElevatedButton('SUBMIT DAILY REPORT →')
            └── Text(sync note)
```

---

## 16. Daily Reports History — `/reports-history`
File: `lib/features/reports/daily_reports_history_screen.dart`

```
DailyReportsHistoryScreen (Stateful, _filter)
└── Scaffold
    ├── BuildExAppBar('Daily Reports' + filter)
    ├── ListView
    │   ├── InfoCard(Project + StatusBadge ACTIVE + 'Metro Line...')
    │   ├── FilterChips[All/This Week/This Month/Draft]
    │   └── ReportHistoryCard x3 (date, badge, progress, attendance, spent, issues) → /report-audit
    └── BuildExBottomNav(index:0)
```

---

## 17. Daily Report Audit — `/report-audit`
File: `lib/features/reports/daily_report_audit_screen.dart`

```
DailyReportAuditScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Daily Report Audit')
    ├── ListView
    │   ├── InfoCard(Title+date + _LockedBadge + Divider + Avatar[Krisha Akbari])
    │   ├── _Section(Daily Progress → _ProgressSubCard 33%)
    │   ├── _Section(Attendance → Row[_CountBox 10 + _CountBox 2])
    │   ├── _Section(Material Usage → _ExpenseRow x2 + TOTAL)
    │   ├── AlertBanner(1 CRITICAL DEFECT...)
    │   ├── Row('Site Photos (3)') + Row(Image x3, first=Defect tag)
    │   ├── PrimaryButton('APPROVE REPORT') → pop
    │   └── SecondaryButton('DOWNLOAD PDF')
    └── BuildExBottomNav(index:0)
```

---

## 18. Phase Checklist (Today's Tasks) — `/checklist`
File: `lib/features/checklist/phase_checklist_screen.dart`

```
PhaseChecklistScreen (Stateful, checklist toggle)
└── Scaffold
    ├── BuildExAppBar("Today's Tasks & Checklist" + back)
    ├── SingleChildScrollView
    │   └── Column
    │       ├── Container(Daily Report Progress 65% + View Overall Progress → /phase-progress)
    │       ├── SectionHeader('Phase 2: Base Creation' + Active chip)
    │       └── ListView → ChecklistRow x4 (checkbox)
    ├── FloatingActionButton(+) → /tasks/add
    └── SafeArea → PrimaryButton('Save Checklist') → pop
```

---

## 19. Phase Progress — `/phase-progress`
File: `lib/features/checklist/phase_progress_screen.dart`

```
PhaseProgressScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Phase Progress')
    ├── ListView
    │   ├── InfoCard(Row[Column(Overall 48%, Est. Chip) + ProgressRing 0.48])
    │   ├── Text('Detailed Phases')
    │   └── PhaseProgressRow x5 (name, bar, status color)
    └── BuildExBottomNav(index:0)
```

---

## 20. Report Issue — `/report-issue`
File: `lib/features/issues/report_issue_screen.dart`

```
ReportIssueScreen (Stateful + Form)
└── Scaffold
    ├── BuildExAppBar('Report Issue' + back)
    └── Form → SingleChildScrollView
        └── Column
            ├── Text('New Defect Report') + Text(subtitle)
            ├── Container(form card)
            │   └── Column(AppTextField[Title] + Text Severity + SeverityChips + AppTextField[Desc 4 lines] + Text Attach + CaptureBox)
            └── PrimaryButton('LOG ISSUE') → pop if valid
```

CaptureBox → bottomSheet(Take Photo / Gallery).

---

## 21. Issues & Defects Tracker — `/issues`
File: `lib/features/issues/issues_tracker_screen.dart`

```
IssuesTrackerScreen (Stateful, _filter=Open)
└── Scaffold
    ├── BuildExAppBar('Issues & Defects' + search)
    └── ListView
        ├── InfoCard(PROJECT + 'Metro Line...' + '3 Open (1 Critical)')
        ├── FilterChips[All/Critical/Open/Resolved]
        ├── IssueCard(CRITICAL/OPEN Slab Cracking...) → /issues/detail
        ├── IssueCard(HIGH/OPEN Water Leakage...) → /issues/detail
        ├── IssueCard(MEDIUM/RESOLVED Delayed Rebar...)
        └── PrimaryButton('REPORT NEW ISSUE') → /report-issue
```

---

## 22. Issue Detail — `/issues/detail`
File: `lib/features/issues/issue_detail_screen.dart`

```
IssueDetailScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('Issue Detail')
    └── ListView
        ├── AlertBanner(CRITICAL BLOCKER, red)
        ├── HeroImageCard(issue_site.jpg)
        ├── InfoCard(Reported By, Time, Divider, Description)
        ├── Row('Timeline & Comments')
        ├── _Comment(Jainil...) + _Comment(Site Builder, tinted)
        ├── PrimaryButton('RESOLVE ISSUE', green) → pop
        └── SecondaryButton('REASSIGN / UPDATE SEVERITY')
```

---

## 23. My Tasks — `/tasks`
File: `lib/features/tasks/my_tasks_screen.dart`

```
MyTasksScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('My Tasks' + back)
    ├── SingleChildScrollView
    │   └── Column
    │       ├── Text('Daily Agenda') + Text('Wed, Oct 25 • 3 active...')
    │       ├── Container(Task1 In Progress: badge + title + due + progress 65% + Update → /tasks/detail)
    │       ├── Container(Task2 Pending: badge + dependency + spec + avatars)
    │       ├── Container(Task3 Completed: strikethrough + Verified)
    │       └── Container(Weekly Overview: '12 tasks...' + 4 bars)
    ├── FloatingActionButton(+) → /tasks/add
    └── BuildExBottomNav(index:1)
```

---

## 24. Task Detail — `/tasks/detail`
File: `lib/features/tasks/task_detail_screen.dart`

```
TaskDetailScreen (Stateful, checklist + comments)
└── Scaffold
    ├── BuildExAppBar('Task Details' + back)
    └── Column
        ├── Expanded → SingleChildScrollView
        │   └── Column
        │       ├── Container(Task info: category+badge + title + due + desc)
        │       ├── Row('Inspection Checklist')
        │       ├── Container(check rows with custom checkbox)
        │       ├── Row('Activity & Comments')
        │       ├── Container(comment: avatar + author + time + body) xN
        │       └── Container(TextField[Write...] + send btn)
        └── Container(bottom bar)
            ├── ElevatedButton(COMPLETE/REOPEN TASK, yellow)
            └── OutlinedButton(REASSIGN TASK)
```

---

## 25. Add New Task — `/tasks/add`
File: `lib/features/tasks/add_task_screen.dart`

```
AddTaskScreen (Stateful + Form + date picker)
└── Scaffold
    ├── BuildExAppBar('New Task' + back)
    └── SafeArea → Form → SingleChildScrollView
        └── Column
            ├── Container(form card)
            │   └── Column
            │       ├── Label + TextFormField(Task Title)
            │       ├── Label + Dropdown(Assigned Project)
            │       ├── Label + Dropdown(Assigned To)
            │       ├── Label + TextFormField(Due Date + calendar → showDatePicker)
            │       └── Label + TextFormField(Description 4 lines)
            └── ElevatedButton('CREATE TASK') → pop if valid
```

---

## 26. My Team — `/team`
File: `lib/features/team/my_team_screen.dart`

```
MyTeamScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('My Team' + logo + bell)
    ├── SingleChildScrollView
    │   └── Column
    │       ├── Container(teal EFFICIENCY INSIGHTS: +12%, 142 Done, 0 Accidents)
    │       ├── Row('On Site Today' + '8 ACTIVE' chip)
    │       └── _memberCard x4 (avatar + name/role + PRESENT/OFF-SITE + location)
    ├── FloatingActionButton(person_add) → /team/invite
    └── BuildExBottomNav(index:2)
```

---

## 27. Invite Team Member — `/team/invite`
File: `lib/features/team/invite_member_screen.dart`

```
InviteMemberScreen (Stateful + Form)
└── Scaffold
    ├── BuildExAppBar('Invite Member' + back)
    ├── SingleChildScrollView → Form
    │   └── Column
    │       ├── Text(description)
    │       ├── Container(form card: Name + Email + Phone + Role dropdown + Project dropdown)
    │       └── ElevatedButton('SEND INVITATION →') → snackbar + pop
    └── BuildExBottomNav(index:2)
```

---

## 28. My Profile — `/profile`
File: `lib/features/profile/my_profile_screen.dart`

```
MyProfileScreen (Stateless)
└── Scaffold
    ├── BuildExAppBar('BuildTrack' + logo + bell)
    ├── SingleChildScrollView
    │   └── Column
    │       ├── Stack(Avatar 96 + edit badge yellow)
    │       ├── Text('Alex Thompson') + Text(SITE ENGINEER) + Text(email)
    │       ├── ElevatedButton('EDIT PROFILE')
    │       ├── Row(StatCard[24 ACTIVE] + StatCard[142 TASKS])
    │       └── Container(ListTile x4: Notifications, Language, Help, Logout → /sign-in)
    └── BuildExBottomNav(index:3)
```

---

## Shared Widgets Used

`BuildExAppBar`, `BuildExBottomNav`, `PrimaryButton`, `SecondaryButton`, `InfoCard`, `AppTextField`, `AppDropdown`, `AppDateField`, `StatusBadge`, `FilterChips`, `SegmentedStatus`, `SeverityChips`, `ChecklistRow`, `WorkerTile`, `StatTriple`, `SearchField`, `AlertBanner`, `HeroImageCard`, `CaptureBox`, `ProgressRing`, `ProjectCard`, `QuickActionCard`, `IssueCard`, `StockCard`, `ReportHistoryCard`.
