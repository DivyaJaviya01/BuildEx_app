# BuildEx - System Design: Sequence Diagrams

This document contains highly simplified Sequence Diagrams showing the message flow between the Contractor, the Builder, the Mobile App, and the Database.

---

## 1. Daily Progress & Dashboard Sync

This diagram shows how a Contractor's task update reaches the Builder's dashboard.

```mermaid
%%{init: { 'sequence': { 'mirrorActors': false } } }%%
sequenceDiagram
    Contractor->>App: Mark task completed
    App->>DB: Save progress
    DB->>App: Push updated progress %
    App->>Builder: Display "48% Completed"
```

---

## 2. Material Stock Tracking & Low-Stock Alerts

This diagram shows how logging material usage triggers alerts for the Builder.

```mermaid
%%{init: { 'sequence': { 'mirrorActors': false } } }%%
sequenceDiagram
    Contractor->>App: Log material consumption
    App->>DB: Deduct usage from stock
    DB->>App: Push low-stock alert
    App->>Builder: Alert: "Cement running low"
```

---

## 3. Site Issue Logging & Resolution (Snag Tracker)

This diagram shows the lifecycle of a site issue from report to resolution and closure.

```mermaid
%%{init: { 'sequence': { 'mirrorActors': false } } }%%
sequenceDiagram
    Builder->>App: Log issue (with photo)
    App->>DB: Save open issue
    DB->>App: Notify Contractor
    Contractor->>App: Upload fix & resolve
    App->>DB: Save resolution
    DB->>App: Notify Builder
    Builder->>App: Close issue
    App->>DB: Mark issue closed
```
