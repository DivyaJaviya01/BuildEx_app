# BuildEx – Project Technical Report

> Generated on: 2026-12-02  
> App: BuildEx (Construction Management Flutter App)  
> Firebase Project: `buildex-b53ef`

---

## 1. Overview

BuildEx is a Flutter-based construction management app that connects **builders and contractors** on a single platform. Contractors manage daily progress, site issues, tasks, attendance, materials, and deliveries, while builders monitor dashboards and project health in real time.

---

## 2. API Integration

The app integrates with the **Firebase Backend** via FlutterFire SDK packages (no custom REST backend was used).

| Service | Package | Version | Integration Location |
|---|---|---|---|
| Firebase Core | `firebase_core` | ^3.0.0 | `lib/main.dart` – `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` |
| Firebase Authentication | `firebase_auth` | ^5.7.0 | `lib/features/auth/sign_in_screen.dart`, `create_account_screen.dart`, forgot-password flow, role routing via `users/{uid}` |
| Cloud Firestore | `cloud_firestore` | ^5.6.12 | All feature screens – projects, phases, tasks, daily logs, attendance, materials, issues, deliveries, invitations, users |
| Firebase Storage | `firebase_storage` | ^12.0.0 | Site photos via `ImagePicker` → Firebase Storage |

### Key API/Data Flows
- **Auth flow:** Email/Password → session persist → `BUILDER` / `CONTRACTOR` role routing.
- **Builder ↔ Contractor loop:** Contractor daily report submit → Firestore `daily_logs` → Builder dashboard reads.
- **Photos:** Capture → Firebase Storage.

---

## 3. Database

**Firebase Firestore** (NoSQL, document-based) – project: `buildex-b53ef`

**Collections used:**
- `projects`
- `phases`
- `sub_phases`
- `tasks`
- `daily_logs`
- `daily_attendance`
- `daily_material_usages`
- `material_stock`
- `site_issues`
- `users`
- `deliveries`
- `invitations`

**Auth Provider:** Firebase Authentication (Email/Password)

---

## 4. Widgets / Design System

Reusable widgets live in `lib/resources/widgets/`:

- `app_bar.dart`, `bottom_nav_bar.dart`
- `primary_button.dart`, `secondary_button.dart`
- `app_text_field.dart`, `app_dropdown.dart`, `app_date_field.dart`
- `info_card.dart`, `section_header.dart`, `alert_banner.dart`
- `progress_ring.dart`, `stat_card.dart`, `status_badge.dart`
- `checklist_row.dart`, `capture_box.dart`, `filter_chips.dart`, `segmented_chips.dart`
- `severity_chips.dart`, `search_field.dart`, `worker_tile.dart`, `hero_image_card.dart`

Theme resources: `lib/resources/theme/app_colors.dart`, `app_text.dart`

Feature-level widgets: `phase_progress_row`, `issue_card`, `project_card`, `quick_action_card`, `template_phase_row`, `report_history_card`, `stock_card`

---

## 5. Third-Party Libraries

From `pubspec.yaml`:

- `firebase_core` – Firebase app init
- `firebase_auth` – Authentication
- `cloud_firestore` – NoSQL database
- `firebase_storage` – File storage
- `flutter_test`, `flutter_lints` – testing/linting

---

## 6. Current Status (2026-12-02)

- ✅ `flutter analyze` → **No issues found**
- ✅ `flutter test` → **All tests passed**
- ✅ Firestore rules deployed & seed run
- ✅ Secrets redacted from repo + git history rewritten + force-pushed to `main`
- ✅ Android SDK Platform 34 (revision 3) installed
- ✅ Debug APK build → **in progress**

---

## 7. Security Note

- Google/Firebase API keys were detected by GitHub secret scanning.
- All keys were **redacted** to placeholders (`REPLACE_WITH_FIREBASE_*_API_KEY`) in:
  - `BuildEx/buildex/lib/firebase_options.dart`
  - `BuildEx/buildex/android/app/google-services.json`
  - `BuildEx/buildex/ios/Runner/GoogleService-Info.plist`
- Git history was scrubbed via `git filter-repo`.
- **Recommended:** Rotate the Firebase API keys in the Google Cloud/Firebase Console.
