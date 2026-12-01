# BuildEx — Firebase scripts

Admin helpers for the `buildex-b53ef` Firebase project.

## 1. Service account key

Put the Firebase **Admin SDK service-account key** here as:

```
scripts/serviceAccountKey.json
```

Download it from: Firebase Console → ⚙️ Project settings → **Service accounts** →
**Generate new private key**.

> ⚠️ This file is a secret. It is git-ignored (`scripts/serviceAccountKey.json`).
> Never commit it or share it.

## 2. Install dependencies

```bash
cd scripts
npm install
```

## 3. Seed Firestore

```bash
npm run seed
```

This creates/overwrites these collections with demo data:

| Collection | Contents |
|---|---|
| `projects` | 3 projects (Metro Line, Downtown Hub, Riverside) |
| `phases` | project phases with % progress |
| `sub_phases` | checklist items |
| `tasks` | My Tasks screen data |
| `daily_logs` | daily progress notes |
| `daily_attendance` | worker attendance |
| `daily_material_usages` | material usage |
| `material_stock` | stock levels |
| `site_issues` | issue tracker entries |
| `users` | demo users |

Safe to re-run — fixed document IDs, so no duplicates.

## 4. Deploy security rules

From the Flutter project root (`buildex/`):

```bash
firebase deploy --only firestore:rules
```

Rules live in `firestore.rules` (wired via `firebase.json`).
