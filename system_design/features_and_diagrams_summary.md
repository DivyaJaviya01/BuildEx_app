# BuildEx - Project Features & System Diagrams Index

This document provides a consolidated list of all application features for the **BuildEx** mobile app and indexes the design files containing their respective system architecture diagrams.

---

## 1. List of Application Features

### A. Shared Authentication & Onboarding
* **Sign In & Create Account:** Secure email authentication with implicit role assignment.
* **Projects List:** Dashboard showing all assigned construction projects.
* **Add New Project:** Form to quickly register a new construction site profile.

### B. Contractor App Features (Project Hub Site Logs)
* **Phase Checklist:** Check off nested construction sub-points completed on-site.
* **Daily Progress:** Input daily notes and machinery run-hours.
* **Labor Attendance:** Present/Absent roll call with wage rates per worker profile.
* **Material Log:** Log quantities of sand, cement, and rebar consumed today.
* **Site Photos:** In-app capture and uploads for site progress verification.
* **Daily Report Summary:** Compiled overview page to review all logs before final submission.
* **Report Issue:** Quick form to log site snags with photo, description, and severity.

### C. Builder App Features (Project Dashboard Hub)
* **Project Dashboard:** High-level dashboard displaying overall progress %, low stock, and active issues.
* **Phase Progress:** Completion percentage breakdowns per project phase.
* **Material Stock:** Mapped stock list displaying remaining levels and low-stock alerts.
* **Record Stock Delivery:** Inventory replenishment form (material, quantity, vendor).
* **Daily Report Audit:** Log review page to audit and approve contractor submissions.
* **Issues Tracker:** Interactive board listing all active site defects.
* **Issue Detail Review:** In-depth ticket inspect page to resolve or close snags.

### D. Task, Team & Profile Modules
* **Kanban Task Board:** Lists active tasks grouped under To Do, In Progress, and Done tabs.
* **Add New Task:** Form to assign and delegate new site tasks.
* **My Team Directory:** List of active team members, contact emails, and system roles.
* **Invite Team Member:** Form to invite new users to the site project via email.
* **My Profile:** View and edit personal user credentials and settings.

---

## 2. Directory of System Diagrams

Below is the directory mapping each system architecture diagram to its corresponding markdown design file:

| Diagram Type | Filename | Description |
| :--- | :--- | :--- |
| **Use Case Diagram** | [02_use_cases.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/02_use_cases.md) | Maps Builder and Contractor actions inside system modules. |
| **Data Flow Diagrams (Level 0 & 1)** | [03_data_flow_diagrams.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/03_data_flow_diagrams.md) | Details data inputs/outputs and datastore integrations. |
| **Class Diagram & DB Schema** | [04_class_diagram_database.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/04_class_diagram_database.md) | Outlines Firestore database collections and structures. |
| **Activity Diagram** | [05_activity_diagram.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/05_activity_diagram.md) | Illustrates the step-by-step workflow of a Daily Report submission. |
| **Sequence Diagram** | [06_sequence_diagram.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/06_sequence_diagram.md) | Maps the chronological lifecycle of a Site Issue/Snag event. |
| **UI Navigation Hierarchy** | [07_ui_implementation.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/07_ui_implementation.md) | Visualizes Flutter application routes and block boundaries. |
| **Page Redirection Flow Chart** | [08_page_redirection_flow.md](file:///d:/Workspace/Apps/Flutter_Projects/MainProject/system_design/08_page_redirection_flow.md) | Tree chart of screen-to-screen navigation mapped with Stitch IDs. |
