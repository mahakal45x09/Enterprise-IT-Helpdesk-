# Phase 2: Database Design & PostgreSQL Architecture

> **Simulation Disclaimer:** All plants, departments, user accounts, SAP incident categories, and SLA policies in this database are **educational simulation data** for learning enterprise IT helpdesk architecture.

---

## 1. Entity-Relationship (ER) Diagram

```mermaid
erDiagram
    ROLES ||--o{ USERS : "has"
    DEPARTMENTS ||--o{ USERS : "employs"
    PLANTS ||--o{ USERS : "stationed_at"

    USERS ||--o{ TICKETS : "requests (requester_id)"
    USERS ||--o{ TICKETS : "assigned_to (assigned_to_id)"
    TICKET_CATEGORIES ||--o{ TICKETS : "categorizes"
    DEPARTMENTS ||--o{ TICKETS : "belongs_to"
    PLANTS ||--o{ TICKETS : "reported_at"
    SLA_POLICIES ||--o{ TICKETS : "governs"
    KNOWLEDGE_BASE ||--o{ TICKETS : "linked_to"

    TICKETS ||--o{ TICKET_COMMENTS : "has"
    USERS ||--o{ TICKET_COMMENTS : "authors"

    TICKETS ||--o{ TICKET_ATTACHMENTS : "contains"
    USERS ||--o{ TICKET_ATTACHMENTS : "uploads"

    TICKETS ||--o{ TICKET_HISTORY : "audits"
    USERS ||--o{ TICKET_HISTORY : "performs"

    KNOWLEDGE_BASE_CATEGORIES ||--o{ KNOWLEDGE_BASE : "groups"
    TICKET_CATEGORIES ||--o{ KNOWLEDGE_BASE : "relates_to"
    USERS ||--o{ KNOWLEDGE_BASE : "writes"

    USERS ||--o{ NOTIFICATIONS : "receives"
    TICKETS ||--o{ NOTIFICATIONS : "triggers"
```

---

## 2. One-to-Many & Many-to-One Relationships Explained

In a normalized relational database (Third Normal Form / 3NF), we avoid repeating text like `"Manufacturing Plant - Vapi"` or `"L2 Support Engineer"` on every ticket row. Instead, lookup entities live in parent tables and child tables store **foreign keys (FKs)**.

### Practical Examples in This System
1. **`roles` (1) ↔ `users` (Many)**
   - *One-to-Many:* One role (`L1_Support`) can be assigned to many support engineers.
   - *Many-to-One:* Many users point to one `roles.id` via `users.role_id`.
   - *Why:* Renaming a role display label updates one row in `roles` instead of thousands of rows in `users`.

2. **`plants` (1) ↔ `tickets` (Many)** & **`departments` (1) ↔ `tickets` (Many)**
   - *One-to-Many:* One plant (`PLT-VAPI-01`) experiences many IT/SAP incidents over time.
   - *Many-to-One:* Each ticket belongs to one reporting plant (`tickets.plant_id`) and one department (`tickets.department_id`), enabling fast dashboard `GROUP BY` reports by plant and department.

3. **`users` (1) ↔ `tickets` (Many) — Dual Foreign Keys**
   - A single `tickets` row references `users` twice for two distinct business meanings:
     - `requester_id`: the employee who raised the incident (`NOT NULL`).
     - `assigned_to_id`: the L1/L2/L3 engineer currently handling it (`NULL` while `New`/`Open`).

4. **`tickets` (1) ↔ `ticket_comments` (Many)** & **`tickets` (1) ↔ `ticket_history` (Many)**
   - One incident accumulates multiple employee replies, internal engineer work notes (`is_internal = TRUE`), file attachments, and immutable audit log entries (`ticket_history`).
   - Deleting a ticket cascades cleanly to its child comments, attachments, and history (though in production, tickets are closed rather than deleted).

5. **`sla_policies` (1) ↔ `tickets` (Many)**
   - Each priority (`Critical`, `High`, `Medium`, `Low`) maps to one SLA rule containing `response_time_minutes` and `resolution_time_minutes`.

---

## 3. Complete Table Specifications (All 13 Tables)

| # | Table | Primary Key | Key Foreign Keys | Key Constraints & Indexes |
|---|---|---|---|---|
| 1 | `roles` | `id` | — | `UNIQUE(name)` |
| 2 | `departments` | `id` | — | `UNIQUE(code)`, `UNIQUE(name)` |
| 3 | `plants` | `id` | — | `UNIQUE(code)`, `CHECK(location_type)` |
| 4 | `users` | `id` | `role_id`, `department_id`, `plant_id` | `UNIQUE(employee_code)`, `UNIQUE(email)`, indexes on `role_id`, `plant_id`, `department_id` |
| 5 | `ticket_categories` | `id` | — | `UNIQUE(code)`, `UNIQUE(name)`, `CHECK(default_support_tier)` |
| 6 | `sla_policies` | `id` | — | `UNIQUE(priority)`, `CHECK(resolution >= response > 0)` |
| 7 | `knowledge_base_categories` | `id` | — | `UNIQUE(name)`, `UNIQUE(slug)` |
| 8 | `knowledge_base` | `id` | `kb_category_id`, `ticket_category_id`, `author_id` | `UNIQUE(slug)`, GIN/B-Tree search & FK indexes |
| 9 | `tickets` | `id` | `category_id`, `requester_id`, `assigned_to_id`, `department_id`, `plant_id`, `sla_policy_id`, `linked_kb_id` | `UNIQUE(ticket_number)`, `CHECK(priority)`, `CHECK(status)`, `CHECK(escalation_level)`, composite & SLA indexes |
| 10 | `ticket_comments` | `id` | `ticket_id`, `author_id` | Index on `(ticket_id, created_at)`, index on `is_internal` |
| 11 | `ticket_attachments` | `id` | `ticket_id`, `uploaded_by_id` | `UNIQUE(stored_filename)`, `CHECK(file_size_bytes > 0)` |
| 12 | `ticket_history` | `id` | `ticket_id`, `changed_by_id` | Index on `(ticket_id, created_at)` |
| 13 | `notifications` | `id` | `recipient_id`, `ticket_id` | `CHECK(notification_type)`, partial/composite index on `(recipient_id, is_read, created_at)` |

---

## 4. Indexing Strategy Explained
- **Foreign Key Indexes:** PostgreSQL automatically indexes `PRIMARY KEY` and `UNIQUE` columns, **not** foreign key columns. We explicitly index `tickets(requester_id)`, `tickets(assigned_to_id)`, `tickets(category_id)`, `tickets(department_id)`, `tickets(plant_id)`, `ticket_comments(ticket_id)`, `ticket_history(ticket_id)`, etc., so joins and role-filtered queues stay fast.
- **Dashboard & SLA Indexes:** `tickets(status, priority)`, `tickets(sla_due_at)`, and `tickets(created_at DESC)` accelerate overdue SLA scans and monthly trend aggregations.
- **Unread Notification Index:** `idx_notifications_recipient_unread` on `notifications(recipient_id, is_read, created_at DESC)` accelerates the notification bell badge query.
