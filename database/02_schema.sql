-- ============================================================================
-- Phase 2: Enterprise IT Helpdesk & SAP Support System — PostgreSQL DDL
-- Target Database: enterprise_helpdesk_db
-- Tables: 13 normalized tables with PKs, FKs, CHECK constraints, and indexes.
-- ============================================================================

BEGIN;

-- Helper function to automatically maintain updated_at timestamps on updates
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ----------------------------------------------------------------------------
-- 1. ROLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    display_name    VARCHAR(80) NOT NULL,
    description     TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_roles_name CHECK (
        name IN ('Employee', 'L1_Support', 'L2_Support', 'L3_Support', 'Admin')
    )
);

-- ----------------------------------------------------------------------------
-- 2. DEPARTMENTS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS departments (
    id              SERIAL PRIMARY KEY,
    code            VARCHAR(20) NOT NULL UNIQUE,
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 3. PLANTS / LOCATIONS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS plants (
    id              SERIAL PRIMARY KEY,
    code            VARCHAR(20) NOT NULL UNIQUE,
    name            VARCHAR(120) NOT NULL,
    location_type   VARCHAR(40) NOT NULL,
    city            VARCHAR(80) NOT NULL,
    state           VARCHAR(80) NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_plants_location_type CHECK (
        location_type IN (
            'Manufacturing Plant',
            'Warehouse',
            'Dispatch Hub',
            'Corporate Office',
            'R&D / QA Lab'
        )
    )
);

-- ----------------------------------------------------------------------------
-- 4. USERS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id              SERIAL PRIMARY KEY,
    employee_code   VARCHAR(30) NOT NULL UNIQUE,
    full_name       VARCHAR(120) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    phone           VARCHAR(30),
    role_id         INTEGER NOT NULL REFERENCES roles(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    department_id   INTEGER REFERENCES departments(id) ON UPDATE CASCADE ON DELETE SET NULL,
    plant_id        INTEGER REFERENCES plants(id) ON UPDATE CASCADE ON DELETE SET NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    last_login_at   TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_users_role_id ON users(role_id);
CREATE INDEX IF NOT EXISTS idx_users_department_id ON users(department_id);
CREATE INDEX IF NOT EXISTS idx_users_plant_id ON users(plant_id);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);

DROP TRIGGER IF EXISTS trg_users_updated_at ON users;
CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 5. TICKET CATEGORIES (Manufacturing & Simulated SAP Support Scenarios)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ticket_categories (
    id                      SERIAL PRIMARY KEY,
    code                    VARCHAR(30) NOT NULL UNIQUE,
    name                    VARCHAR(100) NOT NULL UNIQUE,
    default_support_tier    VARCHAR(10) NOT NULL DEFAULT 'L1',
    is_sap_related          BOOLEAN NOT NULL DEFAULT FALSE,
    description             TEXT,
    is_active               BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_ticket_categories_tier CHECK (
        default_support_tier IN ('L1', 'L2', 'L3')
    )
);

CREATE INDEX IF NOT EXISTS idx_ticket_categories_sap ON ticket_categories(is_sap_related);

-- ----------------------------------------------------------------------------
-- 6. SLA POLICIES (Configurable Priority Targets)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sla_policies (
    id                      SERIAL PRIMARY KEY,
    priority                VARCHAR(20) NOT NULL UNIQUE,
    response_time_minutes   INTEGER NOT NULL,
    resolution_time_minutes INTEGER NOT NULL,
    description             TEXT,
    is_active               BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_sla_priority CHECK (
        priority IN ('Critical', 'High', 'Medium', 'Low')
    ),
    CONSTRAINT chk_sla_response_positive CHECK (response_time_minutes > 0),
    CONSTRAINT chk_sla_resolution_gte_response CHECK (
        resolution_time_minutes >= response_time_minutes
    )
);

DROP TRIGGER IF EXISTS trg_sla_policies_updated_at ON sla_policies;
CREATE TRIGGER trg_sla_policies_updated_at
    BEFORE UPDATE ON sla_policies
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 7. KNOWLEDGE BASE CATEGORIES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS knowledge_base_categories (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE,
    slug            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 8. KNOWLEDGE BASE ARTICLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS knowledge_base (
    id                  SERIAL PRIMARY KEY,
    title               VARCHAR(200) NOT NULL,
    slug                VARCHAR(220) NOT NULL UNIQUE,
    kb_category_id      INTEGER NOT NULL REFERENCES knowledge_base_categories(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ticket_category_id  INTEGER REFERENCES ticket_categories(id) ON UPDATE CASCADE ON DELETE SET NULL,
    author_id           INTEGER NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    symptoms            TEXT NOT NULL,
    resolution_steps    TEXT NOT NULL,
    tags                VARCHAR(255),
    is_published        BOOLEAN NOT NULL DEFAULT TRUE,
    view_count          INTEGER NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_kb_view_count_non_negative CHECK (view_count >= 0)
);

CREATE INDEX IF NOT EXISTS idx_kb_category_id ON knowledge_base(kb_category_id);
CREATE INDEX IF NOT EXISTS idx_kb_ticket_category_id ON knowledge_base(ticket_category_id);
CREATE INDEX IF NOT EXISTS idx_kb_published ON knowledge_base(is_published);
CREATE INDEX IF NOT EXISTS idx_kb_title_search ON knowledge_base USING GIN (
    to_tsvector('english', COALESCE(title, '') || ' ' || COALESCE(symptoms, '') || ' ' || COALESCE(resolution_steps, ''))
);

DROP TRIGGER IF EXISTS trg_knowledge_base_updated_at ON knowledge_base;
CREATE TRIGGER trg_knowledge_base_updated_at
    BEFORE UPDATE ON knowledge_base
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 9. TICKETS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tickets (
    id                  SERIAL PRIMARY KEY,
    ticket_number       VARCHAR(30) NOT NULL UNIQUE,
    subject             VARCHAR(200) NOT NULL,
    description         TEXT NOT NULL,
    category_id         INTEGER NOT NULL REFERENCES ticket_categories(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    subcategory         VARCHAR(100),
    priority            VARCHAR(20) NOT NULL,
    status              VARCHAR(20) NOT NULL DEFAULT 'New',
    escalation_level    VARCHAR(10) NOT NULL DEFAULT 'L1',
    requester_id        INTEGER NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    assigned_to_id      INTEGER REFERENCES users(id) ON UPDATE CASCADE ON DELETE SET NULL,
    department_id       INTEGER NOT NULL REFERENCES departments(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    plant_id            INTEGER NOT NULL REFERENCES plants(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    sla_policy_id       INTEGER REFERENCES sla_policies(id) ON UPDATE CASCADE ON DELETE SET NULL,
    linked_kb_id        INTEGER REFERENCES knowledge_base(id) ON UPDATE CASCADE ON DELETE SET NULL,
    response_due_at     TIMESTAMPTZ,
    first_responded_at  TIMESTAMPTZ,
    sla_due_at          TIMESTAMPTZ,
    resolved_at         TIMESTAMPTZ,
    closed_at           TIMESTAMPTZ,
    root_cause          TEXT,
    resolution_notes    TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_tickets_priority CHECK (
        priority IN ('Critical', 'High', 'Medium', 'Low')
    ),
    CONSTRAINT chk_tickets_status CHECK (
        status IN (
            'New',
            'Open',
            'Assigned',
            'In Progress',
            'Pending',
            'Resolved',
            'Closed',
            'Reopened'
        )
    ),
    CONSTRAINT chk_tickets_escalation CHECK (
        escalation_level IN ('L1', 'L2', 'L3')
    )
);

CREATE INDEX IF NOT EXISTS idx_tickets_status_priority ON tickets(status, priority);
CREATE INDEX IF NOT EXISTS idx_tickets_requester_id ON tickets(requester_id);
CREATE INDEX IF NOT EXISTS idx_tickets_assigned_to_id ON tickets(assigned_to_id);
CREATE INDEX IF NOT EXISTS idx_tickets_category_id ON tickets(category_id);
CREATE INDEX IF NOT EXISTS idx_tickets_department_id ON tickets(department_id);
CREATE INDEX IF NOT EXISTS idx_tickets_plant_id ON tickets(plant_id);
CREATE INDEX IF NOT EXISTS idx_tickets_sla_due_at ON tickets(sla_due_at);
CREATE INDEX IF NOT EXISTS idx_tickets_created_at_desc ON tickets(created_at DESC);

DROP TRIGGER IF EXISTS trg_tickets_updated_at ON tickets;
CREATE TRIGGER trg_tickets_updated_at
    BEFORE UPDATE ON tickets
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 10. TICKET COMMENTS (Public Replies & Internal Support Work Notes)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ticket_comments (
    id              SERIAL PRIMARY KEY,
    ticket_id       INTEGER NOT NULL REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
    author_id       INTEGER NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    body            TEXT NOT NULL,
    is_internal     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ticket_comments_ticket_created
    ON ticket_comments(ticket_id, created_at ASC);
CREATE INDEX IF NOT EXISTS idx_ticket_comments_is_internal
    ON ticket_comments(ticket_id, is_internal);

DROP TRIGGER IF EXISTS trg_ticket_comments_updated_at ON ticket_comments;
CREATE TRIGGER trg_ticket_comments_updated_at
    BEFORE UPDATE ON ticket_comments
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 11. TICKET ATTACHMENTS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ticket_attachments (
    id                  SERIAL PRIMARY KEY,
    ticket_id           INTEGER NOT NULL REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
    uploaded_by_id      INTEGER NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    original_filename   VARCHAR(255) NOT NULL,
    stored_filename     VARCHAR(255) NOT NULL UNIQUE,
    content_type        VARCHAR(120) NOT NULL,
    file_size_bytes     BIGINT NOT NULL,
    storage_path        VARCHAR(500) NOT NULL,
    is_internal         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_attachment_size_positive CHECK (file_size_bytes > 0)
);

CREATE INDEX IF NOT EXISTS idx_ticket_attachments_ticket_id
    ON ticket_attachments(ticket_id);

-- ----------------------------------------------------------------------------
-- 12. TICKET HISTORY (Immutable Audit Log)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ticket_history (
    id              SERIAL PRIMARY KEY,
    ticket_id       INTEGER NOT NULL REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
    changed_by_id   INTEGER NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    action_type     VARCHAR(50) NOT NULL,
    field_name      VARCHAR(60),
    old_value       TEXT,
    new_value       TEXT,
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ticket_history_ticket_created
    ON ticket_history(ticket_id, created_at ASC);
CREATE INDEX IF NOT EXISTS idx_ticket_history_action_type
    ON ticket_history(action_type);

-- ----------------------------------------------------------------------------
-- 13. NOTIFICATIONS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications (
    id                  SERIAL PRIMARY KEY,
    recipient_id        INTEGER NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE CASCADE,
    ticket_id           INTEGER REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
    notification_type   VARCHAR(40) NOT NULL,
    title               VARCHAR(160) NOT NULL,
    message             TEXT NOT NULL,
    is_read             BOOLEAN NOT NULL DEFAULT FALSE,
    read_at             TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_notifications_type CHECK (
        notification_type IN (
            'TICKET_ASSIGNED',
            'TICKET_ESCALATED',
            'STATUS_CHANGED',
            'COMMENT_ADDED',
            'SLA_WARNING',
            'SLA_BREACHED'
        )
    )
);

CREATE INDEX IF NOT EXISTS idx_notifications_recipient_unread
    ON notifications(recipient_id, is_read, created_at DESC);

COMMIT;
