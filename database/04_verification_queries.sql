-- ============================================================================
-- Phase 2: Verification & Reporting Queries
-- Run against enterprise_helpdesk_db after 02_schema.sql and 03_seed_data.sql
-- ============================================================================

-- 1. Confirm all 13 tables exist in public schema
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- 2. Verify row counts across seeded tables
SELECT 'roles' AS table_name, COUNT(*) AS row_count FROM roles
UNION ALL SELECT 'departments', COUNT(*) FROM departments
UNION ALL SELECT 'plants', COUNT(*) FROM plants
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'ticket_categories', COUNT(*) FROM ticket_categories
UNION ALL SELECT 'sla_policies', COUNT(*) FROM sla_policies
UNION ALL SELECT 'knowledge_base_categories', COUNT(*) FROM knowledge_base_categories
UNION ALL SELECT 'knowledge_base', COUNT(*) FROM knowledge_base
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'ticket_comments', COUNT(*) FROM ticket_comments
UNION ALL SELECT 'ticket_history', COUNT(*) FROM ticket_history
UNION ALL SELECT 'notifications', COUNT(*) FROM notifications
ORDER BY table_name;

-- 3. Ticket queue joined with plant, department, category, requester, and assignee
SELECT
    t.ticket_number,
    t.priority,
    t.status,
    t.escalation_level,
    p.code AS plant_code,
    d.code AS dept_code,
    c.name AS category,
    req.full_name AS requester,
    COALESCE(eng.full_name, 'Unassigned') AS assigned_engineer,
    CASE
        WHEN t.status NOT IN ('Resolved', 'Closed') AND t.sla_due_at < NOW() THEN 'OVERDUE'
        ELSE 'ON_TRACK'
    END AS sla_status
FROM tickets t
JOIN plants p ON p.id = t.plant_id
JOIN departments d ON d.id = t.department_id
JOIN ticket_categories c ON c.id = t.category_id
JOIN users req ON req.id = t.requester_id
LEFT JOIN users eng ON eng.id = t.assigned_to_id
ORDER BY t.created_at DESC;

-- 4. Verify internal comments filtering (what an Employee sees vs Support Engineer)
SELECT t.ticket_number, u.full_name AS author, tc.is_internal, tc.body
FROM ticket_comments tc
JOIN tickets t ON t.id = tc.ticket_id
JOIN users u ON u.id = tc.author_id
WHERE tc.is_internal = FALSE;
