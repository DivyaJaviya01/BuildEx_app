// BuildEx — Firestore seed script
// Usage:
//   1) Put the Firebase Admin service-account key at scripts/serviceAccountKey.json
//   2) cd scripts && npm install
//   3) npm run seed
//
// Safe to re-run: every document uses a fixed ID, so seeding overwrites (no duplicates).

const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

const data = {
  // ---------- projects (Divya) ----------
  projects: {
    p1: {
      project_id: 'p1',
      name: 'Metro Line Phase 2A',
      location: 'Sector 62, Noida',
      status: 'ACTIVE',
      overall_progress: 0.82,
      report: 'Submitted (10:15 AM)',
      created_at: new Date('2026-01-10'),
    },
    p2: {
      project_id: 'p2',
      name: 'Downtown Commercial Hub',
      location: 'MG Road, Bengaluru',
      status: 'ACTIVE',
      overall_progress: 0.45,
      report: '',
      created_at: new Date('2026-02-02'),
    },
    p3: {
      project_id: 'p3',
      name: 'Riverside Apartments',
      location: 'Kochi',
      status: 'ON HOLD',
      overall_progress: 0.0,
      report: 'Awaiting Permits',
      created_at: new Date('2026-03-15'),
    },
  },

  // ---------- phases + sub_phases (Jainil) ----------
  phases: {
    ph1: { phase_id: 'ph1', project_id: 'p1', name: 'Foundation & Earthwork', progress_percent: 1.0, order: 1 },
    ph2: { phase_id: 'ph2', project_id: 'p1', name: 'Pillar & Structure', progress_percent: 0.82, order: 2 },
    ph3: { phase_id: 'ph3', project_id: 'p1', name: 'Finishing & Handover', progress_percent: 0.15, order: 3 },
    ph4: { phase_id: 'ph4', project_id: 'p2', name: 'Site Preparation', progress_percent: 0.9, order: 1 },
    ph5: { phase_id: 'ph5', project_id: 'p2', name: 'Core Construction', progress_percent: 0.4, order: 2 },
  },
  sub_phases: {
    sp1: { sub_phase_id: 'sp1', phase_id: 'ph2', name: 'Pier 45 concreting', is_completed: true },
    sp2: { sub_phase_id: 'sp2', phase_id: 'ph2', name: 'Pier 46 rebar binding', is_completed: false },
    sp3: { sub_phase_id: 'sp3', phase_id: 'ph2', name: 'Pier 47 shuttering', is_completed: false },
    sp4: { sub_phase_id: 'sp4', phase_id: 'ph3', name: 'Plastering ground floor', is_completed: false },
  },

  // ---------- tasks (My Tasks screen) ----------
  tasks: {
    t1: { task_id: 't1', project_id: 'p1', name: 'Concreting Pier 45', due: 'Today', status: 'IN PROGRESS', progress: 0.65 },
    t2: { task_id: 't2', project_id: 'p1', name: 'Rebar Binding Pier 46', due: 'Tomorrow', status: 'PENDING', progress: 0.0 },
    t3: { task_id: 't3', project_id: 'p2', name: 'Site Safety Walk', due: '-', status: 'COMPLETED', progress: 1.0 },
  },

  // ---------- daily_logs (Jainil) ----------
  daily_logs: {
    dl1: {
      log_id: 'dl1',
      project_id: 'p1',
      date: '2026-11-27',
      notes: 'Concreting Pier 45 completed; 3 cement bags used.',
      machinery_hours: 6.5,
    },
    dl2: {
      log_id: 'dl2',
      project_id: 'p2',
      date: '2026-11-27',
      notes: 'Rebar delivery received; site safety walk completed.',
      machinery_hours: 4.0,
    },
  },

  // ---------- daily_attendance (Jainil) ----------
  daily_attendance: {
    da1: { attendance_id: 'da1', project_id: 'p1', date: '2026-11-27', worker_name: 'Rajesh Kumar', is_present: true },
    da2: { attendance_id: 'da2', project_id: 'p1', date: '2026-11-27', worker_name: 'Vikram Singh', is_present: true },
    da3: { attendance_id: 'da3', project_id: 'p1', date: '2026-11-27', worker_name: 'Sunil Dutt', is_present: false },
    da4: { attendance_id: 'da4', project_id: 'p1', date: '2026-11-27', worker_name: 'Anil Sharma', is_present: true },
  },

  // ---------- daily_material_usages (Jainil) ----------
  daily_material_usages: {
    dmu1: { usage_id: 'dmu1', project_id: 'p1', date: '2026-11-27', material_name: 'Cement', quantity: 50, unit: 'Bags' },
    dmu2: { usage_id: 'dmu2', project_id: 'p1', date: '2026-11-27', material_name: 'Coarse Sand', quantity: 200, unit: 'CFT' },
  },

  // ---------- material_stock (Divya) ----------
  material_stock: {
    ms1: { stock_id: 'ms1', project_id: 'p1', material_name: 'Cement', remaining_quantity: 120, unit: 'Bags' },
    ms2: { stock_id: 'ms2', project_id: 'p1', material_name: 'Coarse Sand', remaining_quantity: 450, unit: 'CFT' },
    ms3: { stock_id: 'ms3', project_id: 'p1', material_name: 'Steel Rebar', remaining_quantity: 2.5, unit: 'Tons' },
  },

  // ---------- site_issues (Divya) ----------
  site_issues: {
    is1: {
      issue_id: 'is1',
      project_id: 'p1',
      title: 'Hairline crack on Pier 45 footing',
      description: 'Observed during inspection; needs grouting.',
      severity: 'HIGH',
      status: 'OPEN',
      reporter: 'Rajesh Kumar',
      created_at: new Date('2026-11-26'),
    },
    is2: {
      issue_id: 'is2',
      project_id: 'p2',
      title: 'Water seepage in basement',
      description: 'Seepage near the north wall after rain.',
      severity: 'MEDIUM',
      status: 'OPEN',
      reporter: 'Amit Patel',
      created_at: new Date('2026-11-25'),
    },
    is3: {
      issue_id: 'is3',
      project_id: 'p1',
      title: 'Safety helmet missing at gate',
      description: 'Resolved the same day.',
      severity: 'LOW',
      status: 'RESOLVED',
      reporter: 'Vikram Singh',
      created_at: new Date('2026-11-20'),
    },
  },

  // ---------- users (Krisha) ----------
  users: {
    u1: { user_id: 'u1', name: 'Divya Javiya', email: 'divyajaviya010@gmail.com', role: 'BUILDER' },
    u2: { user_id: 'u2', name: 'Jainil Patel', email: 'jainil@buildex.app', role: 'CONTRACTOR' },
    u3: { user_id: 'u3', name: 'Krisha Shah', email: 'krisha@buildex.app', role: 'CONTRACTOR' },
  },
};

async function seed() {
  console.log(`Seeding Firebase project: ${serviceAccount.project_id}`);
  for (const [collection, docs] of Object.entries(data)) {
    const entries = Object.entries(docs);
    for (const [id, doc] of entries) {
      await db.collection(collection).doc(id).set(doc);
    }
    console.log(`✅ ${collection}: ${entries.length} documents`);
  }
  console.log('\n🎉 Seed complete.');
}

seed()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('❌ Seed failed:', err);
    process.exit(1);
  });
