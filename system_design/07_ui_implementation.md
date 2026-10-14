# BuildEx - System Design: UI & Mobile Architecture

This document describes the Flutter mobile application's UI hierarchy, state management, navigation structure, and visual design system.

---

## 1. App Navigation & Screen Hierarchy

BuildEx is split into two primary screen experiences based on the logged-in user's role (Builder vs. Contractor), supported by shared utilities.

```mermaid
flowchart TD
    %% Base Onboarding
    Start([Launch App]) --> AuthScreen[1. Auth Screen: Sign In / Create Account]
    AuthScreen --> RoleCheck{Role Check?}

    %% Contractor Screens
    RoleCheck -- Contractor --> C_Projects[2. Projects List]
    C_Projects --> C_Home[3. Project Hub]
    C_Home --> C_Checklist[a. Phase Checklist]
    C_Home --> C_Logs[b. Modular Daily Logs]
    C_Logs --> C_Progress[i. Daily Progress & Machinery]
    C_Logs --> C_Attend[ii. Worker Attendance]
    C_Logs --> C_Material[iii. Material Log]
    C_Logs --> C_Photos[iv. Site Photos]
    C_Logs --> C_Summary[v. Daily Report Summary]
    C_Home --> C_Issue[c. Report Issue]

    %% Builder Screens
    RoleCheck -- Builder --> B_Projects[2. Projects List]
    B_Projects --> B_Dash[3. Project Dashboard]
    B_Dash --> B_Progress[a. Phase Progress]
    B_Dash --> B_Stock[b. Material Stock Panel]
    B_Stock --> B_Record[i. Record Stock Delivery]
    B_Dash --> B_Audit[c. Daily Report Audit]
    B_Dash --> B_Tracker[d. Issues & Defects Tracker]

    %% Shared Tabs
    C_Home & B_Dash --> SharedTabs[4. Shared Tabs: My Tasks, My Team, My Profile]
```

### Detailed Screen Profiles

#### A. Shared Screens
* **Sign In / Create Account:** Auth forms with implicit email role checking.
* **Projects List:** Feed of active assigned construction sites (with option to add projects).
* **My Tasks / Task Details / Add New Task:** Kanban-style task management tabs and task creation.
* **My Team / Invite Team Member:** Site team list and email invitation form.
* **My Profile:** User account details and app settings.

#### B. Contractor App Screens (Project Hub)
* **Project Hub:** Dashboard containing action grid shortcuts to submit reports, log materials, or check checklists.
* **Phase Checklist:** Collapsible nested checklist showing completed sub-points per phase.
* **Modular Daily Logs (DPR):** Separate inputs for:
  * *Daily Progress:* Notes and machinery operating run-hours.
  * *Worker Attendance:* Roll call list with worker names, roles, and daily wage rates.
  * *Material Log:* Daily quantities consumed.
  * *Site Photos:* Image uploads for site proof.
* **Daily Report Summary:** Compiled review card of all modular logs prior to submission.
* **Report Issue:** Form to submit defect logs (severity, description, photos).

#### C. Builder App Screens (Project Dashboard)
* **Project Dashboard:** Master hub showing completion percentage, low-stock flags, and active snag cards.
* **Phase Progress:** Completion percentage breakdowns per phase.
* **Material Stock Panel:** Current quantities remaining, low-stock warnings, and access to the **Record Stock Delivery** form.
* **Daily Reports History & Daily Report Audit:** History of submitted reports and DPR audit screens.
* **Issues & Defects Tracker & Issue Detail:** Log of active snags, photo details, and resolution cards.

---

## 2. State Management Architecture

BuildEx uses the **BLoC (Business Logic Component)** pattern to separate the UI layer from the database operations.

```mermaid
flowchart LR
    UI[Flutter Widget / UI] -- 1. Trigger Event --> BLoC[BLoC / State Controller]
    BLoC -- 2. Call DB API --> Repository[Repository / Data Service]
    Repository -- 3. Fetch/Update --> DB[(Firebase / REST API)]
    DB -- 4. Return Data/Model --> Repository
    Repository -- 5. Push Model --> BLoC
    BLoC -- 6. Emit State --> UI
```

### Core BLoCs & States

1. **`AuthBloc`**
   * *Events:* `AppLaunched`, `LoginSubmitted`, `LogoutRequested`, `SignUpSubmitted`.
   * *States:* `AuthLoading`, `Authenticated(User)`, `Unauthenticated`, `AuthError`.
2. **`ProjectProgressBloc`**
   * *Events:* `LoadProjectProgress`, `ToggleSubpointCompletion(subPhaseId)`.
   * *States:* `ProgressLoading`, `ProgressLoaded(ProjectModel)`, `ProgressSyncError`.
3. **`MaterialStockBloc`**
   * *Events:* `LoadStockLevels`, `RecordStockDelivery(MaterialStock)`, `LogConsumption(usage)`.
   * *States:* `StockLoading`, `StockLoaded(List<MaterialStock>)`, `LowStockAlert`, `StockActionSuccess`.
4. **`DailyLogBloc`**
   * *Events:* `SubmitDPR(DailyLog)`, `LoadDPRHistory`.
   * *States:* `LogSubmitting`, `LogSubmittedSuccess`, `LogHistoryLoaded`.
5. **`SiteIssueBloc`**
   * *Events:* `LogNewIssue`, `ResolveIssue(issueId, fixPhotoUrl)`, `CloseIssue(issueId)`.
   * *States:* `IssuesLoading`, `IssuesLoaded(List<SiteIssue>)`, `IssueUpdatedSuccess`.

---

## 3. Design System & Styling Tokens

To create a clean and professional look matching the construction environment, BuildEx uses the following design tokens:

### A. Color Palette
* **Primary (Brand Identity):** `#00696E` (Deep Construction Teal)
* **Secondary (Accents & Primary Buttons):** `#FFC800` (Safety Yellow)
* **Background Dark (Builder Mode/Header):** `#0F1E1F` (Charcoal/Dark Teal)
* **Background Light (Contractor Input Forms):** `#F2F8F8` (Off-white/Muted Ice)
* **Status Colors:**
  * *Pending/Alert:* `#D32F2F` (Alert Red)
  * *Arriving/In-Progress:* `#FBC02D` (Amber Yellow)
  * *Delivered/Closed:* `#388E3C` (Success Green)

### B. Typography
* **Primary Font:** `Inter` (Standard, clean sans-serif for numbers, tables, and lists)
* **Secondary Font:** `Outfit` (Modern, rounded font used for large headings and dashboard metrics)
* **Scale:**
  * Title/Progress Hero: `32px` (Bold)
  * Sub-headings: `18px` (Medium)
  * Body/Logs: `14px` (Regular)
  * Labels/Details: `12px` (Light)
