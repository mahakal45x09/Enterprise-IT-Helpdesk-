# Phase 1: Requirements Analysis, System Architecture & Project Setup

> **Simulation Disclaimer:** This project is an **educational enterprise IT & SAP-support simulation** modeled around workflows typical of multi-plant manufacturing companies (such as chemical/manufacturing enterprises like Aarti Industries). It does **not** connect to, integrate with, or represent official systems or policies of Aarti Industries or SAP SE.

---

## 1. Business Problem Statement

In a multi-location manufacturing enterprise (operating chemical/manufacturing plants, central warehouses, dispatch gates, corporate offices, and QA laboratories), hundreds of employees rely daily on ERP (SAP ECC / S/4HANA) and IT infrastructure (thermal barcode printers, weighbridge terminals, LAN/VPN links, email, and workstations).

Without a centralized helpdesk system:
- **Unstructured Reporting:** Plant operators and warehouse clerks report SAP transaction errors (`MIGO`, `VL01N`, `CO15`) or printer failures via phone calls, WhatsApp messages, or informal emails.
- **No Accountability or Routing:** L1 support engineers lack visibility into ticket ownership, leading to duplicate effort or forgotten incidents.
- **Missed Deadlines (No SLA Tracking):** A dispatch gate barcode printer outage stops truck loading, yet it sits in the same inbox as a routine software install request.
- **Lack of Escalation Trail:** When L1 cannot solve a stuck SAP IDoc or database lock, there is no structured handoff to L2 (functional/application) or L3 (infrastructure/basis/engineering) teams, nor any audit trail of who changed what.
- **Repeated Troubleshooting:** Solutions discovered by senior engineers stay in personal notes instead of a searchable Knowledge Base, keeping Mean Time to Resolution (MTTR) high.

---

## 2. Project Objectives

1. **Centralize Incident Intake:** Provide a single web portal where employees across plants, warehouses, and offices submit categorized IT and simulated SAP support tickets.
2. **Enforce Role-Based Access Control (RBAC):** Separate capabilities across Employees, L1/L2/L3 Support Engineers, and Admins—enforced strictly on the FastAPI backend.
3. **Standardize the Incident Lifecycle & Escalation:** Enforce a clear workflow (`New → Open → Assigned → In Progress → Pending → Resolved → Closed`, plus `Reopened`) with L1 → L2 → L3 escalation and an immutable audit history.
4. **Automate SLA Tracking:** Compute response and resolution deadlines automatically from configurable priority-based SLA policies and highlight at-risk or overdue tickets.
5. **Protect Internal Work Notes:** Separate employee-visible comments from internal engineering work notes so sensitive diagnostics never leak to ordinary requesters.
6. **Enable Operational Visibility & Self-Service:** Provide interactive Recharts dashboards for SLA compliance, plant/department trends, and engineer workload, alongside a searchable Knowledge Base.

---

## 3. Functional Requirements (FR)

| ID | Module | Requirement |
|---|---|---|
| **FR-01** | Authentication | Users can register (or be provisioned by Admin), log in with email/password, receive JWT access tokens, and log out cleanly. |
| **FR-02** | RBAC | Backend APIs enforce permissions for 5 roles: `Employee`, `L1 Support Engineer`, `L2 Support Engineer`, `L3 Support Engineer`, and `Admin`. |
| **FR-03** | Ticket Management | Authenticated users can create tickets with Subject, Description, Category, Subcategory, Priority, Department, and Plant/Location. |
| **FR-04** | Incident Categories | Support simulated manufacturing & SAP categories: SAP Login, SAP MM, SAP PP, SAP SD, SAP FI/CO, Printer & Barcode Scanner, Network, Email/MS Office, Hardware, Software Installation, Database Access, and Warehouse/Dispatch Apps. |
| **FR-05** | Lifecycle & Audit | Enforce valid status transitions (`New → Open → Assigned → In Progress → Pending → Resolved → Closed`, plus `Reopened`) and record every status, priority, escalation, and assignment change in `ticket_history`. |
| **FR-06** | Escalation & Reassignment | L1 engineers can escalate to L2; L2 can escalate to L3; Admins/engineers can reassign tickets with mandatory notes. |
| **FR-07** | SLA Management | Automatically calculate `sla_due_date` on creation using priority policies (demonstration targets: Critical 15m/4h, High 30m/8h, Medium 2h/24h, Low 4h/48h) and compute SLA status & overdue flags. |
| **FR-08** | Comments & Work Notes | Support public comments (visible to requester + support) and internal work notes (visible only to L1/L2/L3/Admin). |
| **FR-09** | Knowledge Base | Engineers/Admins can publish troubleshooting articles mapped to categories; employees and engineers can search articles and link them to tickets. |
| **FR-10** | Dashboards & Reports | Display KPIs (total, open, resolved, critical, overdue, MTTR, SLA compliance %) and charts by priority, category, department, plant, month, and engineer workload. |
| **FR-11** | Notifications | Generate in-app notifications on assignment, escalation, status changes, and SLA warnings. |
| **FR-12** | Advanced Operations | Support pagination, sorting, multi-criteria filtering, file attachments, CSV export, bulk updates, rate limiting, structured logging, Docker deployment, and CI tests. |

---

## 4. Non-Functional Requirements (NFR)

| Category | Requirement |
|---|---|
| **Security** | Passwords hashed with `bcrypt` / Argon2; secrets stored in `.env` (never committed); Pydantic input validation; parameterized SQLAlchemy queries; strict CORS; internal notes filtered server-side; upload MIME/size validation; API rate limiting. |
| **Performance** | Indexed PostgreSQL foreign keys and filter columns (`status`, `priority`, `assigned_to`, `plant_id`, `sla_due_date`); paginated list endpoints (default 20 items/page) targeting sub-200ms API response under normal load. |
| **Reliability & Data Integrity** | Normalized 3NF PostgreSQL schema with foreign-key constraints, `CHECK` constraints, and database transactions so ticket updates and audit logs commit atomically. |
| **Maintainability** | Modular layered backend (`routers → services → models/schemas`), reusable React components, environment-driven configuration, and automated Pytest + React Testing Library test suites. |
| **Observability** | Structured JSON/key-value application logging (excluding passwords, JWTs, and secrets) and `/api/v1/health` readiness endpoint. |
| **Portability** | Local Windows development parity with containerized Docker Compose deployment (`frontend`, `backend`, `postgres`). |

---

## 5. User Roles & Workflows

### Role Matrix

| Role | Primary Responsibilities | Key Restrictions |
|---|---|---|
| **Employee** | Create tickets, track own tickets, add public comments, reopen resolved tickets if issue persists, search Knowledge Base. | Cannot view other users' tickets, cannot view internal notes, cannot assign/escalate or access Admin reports. |
| **L1 Support Engineer** | Triage `New`/`Open` tickets, claim unassigned tickets, perform initial troubleshooting, update status, add internal work notes, resolve L1 issues, escalate to **L2**. | Cannot manage users/SLA policies or escalate directly past L2 without workflow rules; cannot delete audit history. |
| **L2 Support Engineer** | Handle L2-escalated tickets (simulated SAP MM/PP/SD/FI-CO, network, DB access, warehouse apps), update technical findings, resolve or escalate to **L3**. | Cannot modify system-wide RBAC roles or SLA configuration. |
| **L3 Support Engineer** | Resolve complex infrastructure/ERP/DB root causes, document permanent RCA (Root Cause Analysis) and KB articles. | Focused on escalated L3 incidents and RCA; no user/role administration. |
| **Admin** | Manage users, roles, departments, plants, categories, and SLA policies; assign/bulk-update tickets; view full organization reports & audit logs. | Full administrative oversight; actions remain logged for auditability. |

### Core Incident & Escalation Workflow

```mermaid
stateDiagram-v2
    [*] --> New: Employee submits ticket
    New --> Open: Triaged / Acknowledged
    Open --> Assigned: Assigned to L1 Engineer
    Assigned --> InProgress: Engineer starts work
    InProgress --> Pending: Waiting on Employee / Vendor
    Pending --> InProgress: Info received
    InProgress --> InProgress: Escalate L1 -> L2 -> L3
    InProgress --> Resolved: Fix applied & notes recorded
    Resolved --> Closed: Verified / Auto-closed
    Resolved --> Reopened: Employee reports issue persists
    Reopened --> Assigned: Reassigned to Engineer
```

---

## 6. Technology Stack Justification

| Layer | Technology | Why It Was Chosen |
|---|---|---|
| **Frontend UI** | **React.js + Vite + JavaScript** | Fast HMR dev server, component reusability, and wide industry adoption for internal enterprise portals. |
| **Styling** | **Tailwind CSS** | Rapidly builds clean, consistent enterprise tables, status badges, and responsive layouts without CSS bloat. |
| **Forms & Routing** | **React Router + React Hook Form** | Declarative protected routes and performant form validation with minimal re-renders. |
| **HTTP & Charts** | **Axios + Recharts** | Centralized JWT interceptors in Axios; composable SVG charts in Recharts for SLA & plant analytics. |
| **Backend API** | **Python + FastAPI** | High-performance async-capable framework with automatic OpenAPI/Swagger documentation (`/docs`) and dependency injection for RBAC. |
| **Validation & ORM** | **Pydantic v2 + SQLAlchemy 2.0** | Strict request/response schemas (`Pydantic`) paired with safe parameterized ORM queries and relationships (`SQLAlchemy`). |
| **Auth** | **JWT + Passlib/Bcrypt** | Stateless token authentication ideal for SPA + REST APIs with secure salted password hashing. |
| **Database** | **PostgreSQL** | Enterprise-grade ACID relational database supporting complex joins, indexes, constraints, and reporting aggregations. |
| **Testing & DevOps** | **Pytest, React Testing Library, Postman, Docker** | Full-stack test pyramid (API + UI) and reproducible container builds. |

---

## 7. System Architecture

The application follows a strict **5-layer separation of concerns**:

```
React Frontend → FastAPI REST API → Service Layer → SQLAlchemy ORM → PostgreSQL
```

```mermaid
flowchart LR
    subgraph Client["Client Layer (Browser)"]
        UI["React + Vite + Tailwind UI"]
        Charts["Recharts Dashboards"]
        Axios["Axios Client (JWT Interceptor)"]
        UI --> Axios
        Charts --> Axios
    end

    subgraph API["FastAPI Application (Python)"]
        Router["API Routers (/api/v1/*)"]
        AuthDep["JWT & RBAC Dependencies"]
        Schemas["Pydantic Request/Response Schemas"]
        Service["Service Layer (SLA, Escalation, Audit, KB)"]
        ORM["SQLAlchemy 2.0 ORM Models"]
        Router --> AuthDep
        Router --> Schemas
        Router --> Service
        Service --> ORM
    end

    subgraph Data["Persistence & Ops"]
        PG[("PostgreSQL Database")]
        Files[("Local/Volume Attachment Storage")]
        Logs["Structured App Logs"]
    end

    Axios -- "HTTPS / JSON + Bearer JWT" --> Router
    ORM -- "Parameterized SQL / Connection Pool" --> PG
    Service --> Files
    API --> Logs
```

### Key Architectural Flows
1. **Request & Response Flow:** React dispatches an Axios HTTP request with `Authorization: Bearer <token>`. FastAPI routes it through Pydantic validation and RBAC dependencies before invoking a Service function, which executes transactional SQLAlchemy operations and returns a serialized Pydantic response.
2. **Authentication vs. Authorization:**
   - *Authentication* verifies **who you are** (login endpoint verifies password hash and issues signed JWT).
   - *Authorization* verifies **what you are allowed to do** (FastAPI dependency checks `current_user.role` and resource ownership, e.g., blocking Employees from internal notes or other users' tickets).
3. **Escalation & Audit Flow:** Escalating a ticket updates `escalation_level` (`L1 → L2 → L3`), updates `assigned_to`, writes an immutable row to `ticket_history`, and triggers an in-app notification—all inside one database transaction.

---

## 8. Complete 11-Phase Development Roadmap

| Phase | Title | Key Deliverables |
|---|---|---|
| **Phase 1** | Requirements Analysis & Project Setup | Requirements, architecture, folder structure, `.gitignore`, `.env.example`, runnable FastAPI `/health` + React Vite shell, Pytest & Vitest sanity checks. |
| **Phase 2** | Database Design & SQL Implementation | 13 normalized PostgreSQL tables, Mermaid ER diagram, SQL DDL & seed scripts, indexes, and constraints. |
| **Phase 3** | FastAPI Backend & Database Integration | SQLAlchemy 2.0 models, session management, Alembic/SQL integration, health check verifying DB connectivity. |
| **Phase 4** | Authentication & Role-Based Access | Registration, login, bcrypt hashing, JWT tokens, `get_current_user`, `require_roles` RBAC dependencies, auth tests. |
| **Phase 5** | Ticket Creation & Management | Ticket CRUD, manufacturing/SAP categories, filtering, search, pagination, and ownership enforcement. |
| **Phase 6** | Assignment, Escalation & SLA Management | Lifecycle state machine, L1→L2→L3 escalation, immutable `ticket_history` audit log, configurable SLA calculation. |
| **Phase 7** | React Frontend & Dashboards | Login/Register UI, role-based routes, Ticket Portal, Engineer Queue, Admin Console, Recharts analytics dashboards. |
| **Phase 8** | Comments, Notifications & Knowledge Base | Public comments vs. internal work notes, in-app notification engine, KB article CRUD/search/linking. |
| **Phase 9** | Testing, Security & Bug Fixing | Comprehensive Pytest suite (positive/negative/boundary/RBAC), React Testing Library UI tests, Postman collection, security hardening. |
| **Phase 10** | Docker, Deployment & GitHub Docs | Backend/Frontend Dockerfiles, `docker-compose.yml`, GitHub Actions CI workflow, complete `README.md` & screenshots checklist. |
| **Phase 11** | Advanced Features, Interview & Portfolio Prep | Attachments, CSV export, bulk updates, rate limiting, structured logging, full interview Q&A, and resume/LinkedIn kit. |
