-- ============================================================================
-- Phase 2: Sample Seed Data (Educational Manufacturing & SAP Support Simulation)
-- Target Database: enterprise_helpdesk_db
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. ROLES
-- ----------------------------------------------------------------------------
INSERT INTO roles (name, display_name, description) VALUES
    ('Employee',   'Employee',             'Plant, warehouse, or office employee submitting and tracking own tickets.'),
    ('L1_Support', 'L1 Support Engineer',  'First-line helpdesk triage, password/login resets, basic IT fixes, and L2 escalation.'),
    ('L2_Support', 'L2 Support Engineer',  'Application, network, DB, and simulated SAP functional troubleshooting and L3 escalation.'),
    ('L3_Support', 'L3 Support Engineer',  'Advanced infrastructure, ERP basis/engineering, and permanent root cause analysis.'),
    ('Admin',      'System Administrator', 'Full governance over users, roles, plants, departments, categories, and SLA policies.')
ON CONFLICT (name) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 2. DEPARTMENTS
-- ----------------------------------------------------------------------------
INSERT INTO departments (code, name, description) VALUES
    ('PROD', 'Production Operations',   'Chemical reactor lines, shift manufacturing, and shop-floor execution.'),
    ('WH',   'Warehouse & Stores',      'Raw material receiving, bin management, and barcode inventory.'),
    ('DISP', 'Dispatch & Logistics',    'Weighbridge, gate-pass printing, tanker loading, and outbound delivery.'),
    ('QC',   'Quality Control & QA',    'Lab testing, batch inspection, and Certificate of Analysis workflows.'),
    ('FIN',  'Finance & Accounts',      'Invoice posting, cost center accounting, and vendor reconciliation.'),
    ('IT',   'Enterprise IT & Support', 'Central IT helpdesk, SAP functional support, and infrastructure team.'),
    ('SCM',  'Supply Chain & Sales',    'Procurement, purchase requisitions, and customer sales order processing.')
ON CONFLICT (code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 3. PLANTS / LOCATIONS (Simulated Manufacturing Footprint)
-- ----------------------------------------------------------------------------
INSERT INTO plants (code, name, location_type, city, state) VALUES
    ('PLT-VAPI-01', 'Vapi Manufacturing Unit 1',    'Manufacturing Plant', 'Vapi',     'Gujarat'),
    ('PLT-JHG-02',  'Jhagadia Specialty Plant 2',   'Manufacturing Plant', 'Jhagadia', 'Gujarat'),
    ('WH-TAR-01',   'Tarapur Central Warehouse',    'Warehouse',           'Tarapur',  'Maharashtra'),
    ('DISP-DHJ-01', 'Dahej Tanker Dispatch Hub',    'Dispatch Hub',        'Dahej',    'Gujarat'),
    ('CORP-MUM-01', 'Mumbai Corporate IT Center',   'Corporate Office',    'Mumbai',   'Maharashtra')
ON CONFLICT (code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 4. TICKET CATEGORIES (12 Manufacturing & Simulated SAP Scenarios)
-- ----------------------------------------------------------------------------
INSERT INTO ticket_categories (code, name, default_support_tier, is_sap_related, description) VALUES
    ('SAP-AUTH', 'SAP Login Problems',                  'L1', TRUE,  'User ID lockouts, expired passwords, SAP GUI connection errors, and role checks.'),
    ('SAP-MM',   'SAP MM (Materials Management)',       'L2', TRUE,  'Simulated PO release, MIGO goods receipt, and material master errors.'),
    ('SAP-PP',   'SAP PP (Production Planning)',        'L2', TRUE,  'Simulated process order confirmation (CO15), BOM, and batch tracking issues.'),
    ('SAP-SD',   'SAP SD (Sales and Distribution)',     'L2', TRUE,  'Simulated outbound delivery (VL01N), billing document, and dispatch gate errors.'),
    ('SAP-FICO', 'SAP FI/CO-Related Issues',            'L2', TRUE,  'Simulated cost center posting, GST invoice print, and GL period locks.'),
    ('PRN-SCAN', 'Printer & Barcode Scanner Problems',  'L1', FALSE, 'Zebra thermal label printers, RF handheld scanners, and weighbridge slip printers.'),
    ('NET-CONN', 'Network Connectivity Issues',         'L2', FALSE, 'Plant Wi-Fi drops, LAN port outages, and site-to-site VPN latency.'),
    ('MAIL-OFF', 'Email & Microsoft Office Issues',     'L1', FALSE, 'Outlook sync errors, Excel macro crashes, and Teams audio/login issues.'),
    ('HW-ISSUE', 'Hardware Problems',                   'L1', FALSE, 'Shop-floor terminal monitors, UPS battery alerts, keyboards, and laptops.'),
    ('SW-INST',  'Software Installation Requests',      'L1', FALSE, 'Approved engineering software, SAP GUI patch rollout, and PDF tools.'),
    ('DB-ACCESS','Database Access Problems',            'L2', FALSE, 'Read-only reporting DB permissions, connection timeouts, and lock waits.'),
    ('WH-DISP',  'Warehouse & Dispatch Applications',   'L2', FALSE, 'Weighbridge integration bridge, gate-entry kiosk, and handheld sync errors.')
ON CONFLICT (code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 5. SLA POLICIES (Demonstration Targets Only)
-- ----------------------------------------------------------------------------
INSERT INTO sla_policies (priority, response_time_minutes, resolution_time_minutes, description) VALUES
    ('Critical', 15,  240,  'Demo Target: Production line, dispatch gate, or plant-wide outage (15m response / 4h resolution).'),
    ('High',     30,  480,  'Demo Target: Single department blocker or urgent SAP posting error (30m response / 8h resolution).'),
    ('Medium',   120, 1440, 'Demo Target: Standard operational issue with workaround available (2h response / 24h resolution).'),
    ('Low',      240, 2880, 'Demo Target: General request, software install, or minor query (4h response / 48h resolution).')
ON CONFLICT (priority) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 6. USERS (Placeholder password hashes — real bcrypt auth starts in Phase 4)
-- ----------------------------------------------------------------------------
INSERT INTO users (employee_code, full_name, email, password_hash, phone, role_id, department_id, plant_id)
VALUES
    ('EMP-1001', 'Aarav Patel',    'aarav.patel@sim-enterprise.local',   '$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800001001',
     (SELECT id FROM roles WHERE name = 'Employee'),   (SELECT id FROM departments WHERE code = 'PROD'), (SELECT id FROM plants WHERE code = 'PLT-VAPI-01')),
    ('EMP-1002', 'Sneha Kulkarni', 'sneha.kulkarni@sim-enterprise.local','$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800001002',
     (SELECT id FROM roles WHERE name = 'Employee'),   (SELECT id FROM departments WHERE code = 'DISP'), (SELECT id FROM plants WHERE code = 'DISP-DHJ-01')),
    ('EMP-1003', 'Rohan Deshmukh', 'rohan.deshmukh@sim-enterprise.local','$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800001003',
     (SELECT id FROM roles WHERE name = 'Employee'),   (SELECT id FROM departments WHERE code = 'WH'),   (SELECT id FROM plants WHERE code = 'WH-TAR-01')),
    ('SUP-2001', 'Priya Nair',     'priya.nair@sim-enterprise.local',    '$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800002001',
     (SELECT id FROM roles WHERE name = 'L1_Support'), (SELECT id FROM departments WHERE code = 'IT'),   (SELECT id FROM plants WHERE code = 'PLT-VAPI-01')),
    ('SUP-2002', 'Vikram Joshi',   'vikram.joshi@sim-enterprise.local',  '$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800002002',
     (SELECT id FROM roles WHERE name = 'L1_Support'), (SELECT id FROM departments WHERE code = 'IT'),   (SELECT id FROM plants WHERE code = 'CORP-MUM-01')),
    ('SUP-3001', 'Meera Iyer',     'meera.iyer@sim-enterprise.local',    '$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800003001',
     (SELECT id FROM roles WHERE name = 'L2_Support'), (SELECT id FROM departments WHERE code = 'IT'),   (SELECT id FROM plants WHERE code = 'CORP-MUM-01')),
    ('SUP-4001', 'Karthik Rao',    'karthik.rao@sim-enterprise.local',   '$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800004001',
     (SELECT id FROM roles WHERE name = 'L3_Support'), (SELECT id FROM departments WHERE code = 'IT'),   (SELECT id FROM plants WHERE code = 'CORP-MUM-01')),
    ('ADM-9001', 'Ananya Sharma',  'ananya.sharma@sim-enterprise.local', '$2b$12$Phase2SeedPlaceholderHashNotForProductionLogin0000000', '+91-9800009001',
     (SELECT id FROM roles WHERE name = 'Admin'),      (SELECT id FROM departments WHERE code = 'IT'),   (SELECT id FROM plants WHERE code = 'CORP-MUM-01'))
ON CONFLICT (employee_code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 7. KNOWLEDGE BASE CATEGORIES & ARTICLES
-- ----------------------------------------------------------------------------
INSERT INTO knowledge_base_categories (name, slug, description) VALUES
    ('SAP Access & GUI',        'sap-access-gui',        'Troubleshooting SAP GUI logins, locked accounts, and client settings.'),
    ('SAP Functional Guides',   'sap-functional-guides', 'Simulated runbooks for MM, PP, SD, and FI/CO error codes.'),
    ('Shop-Floor Peripherals',  'shop-floor-peripherals','Thermal barcode printers, RF scanners, and weighbridge terminals.'),
    ('Network & Connectivity',  'network-connectivity',  'Plant LAN, Wi-Fi roaming, and VPN troubleshooting.'),
    ('Workplace Productivity',  'workplace-productivity','Microsoft Outlook, Office 365, and approved software setup.')
ON CONFLICT (slug) DO NOTHING;

INSERT INTO knowledge_base (title, slug, kb_category_id, ticket_category_id, author_id, symptoms, resolution_steps, tags, view_count)
VALUES
    (
        'Resolving Locked SAP User ID After Failed Logins (Simulated)',
        'resolving-locked-sap-user-id',
        (SELECT id FROM knowledge_base_categories WHERE slug = 'sap-access-gui'),
        (SELECT id FROM ticket_categories WHERE code = 'SAP-AUTH'),
        (SELECT id FROM users WHERE employee_code = 'SUP-2001'),
        'User sees "Too many failed logon attempts; user locked" on SAP GUI logon screen.',
        '1. Verify employee identity via employee code and plant phone.\n2. Check lock reason in simulated user administration checklist.\n3. Unlock user ID, trigger temporary password reset, and confirm user updates password on next login.',
        'sap,login,lockout,password,l1',
        42
    ),
    (
        'Zebra Thermal Barcode Printer Not Printing Dispatch Labels',
        'zebra-barcode-printer-not-printing',
        (SELECT id FROM knowledge_base_categories WHERE slug = 'shop-floor-peripherals'),
        (SELECT id FROM ticket_categories WHERE code = 'PRN-SCAN'),
        (SELECT id FROM users WHERE employee_code = 'SUP-2001'),
        'Dispatch gate printer shows solid red status LED or prints blank labels after roll change.',
        '1. Confirm label roll sensor alignment and close print head latch.\n2. Run media calibration (hold Feed button until 2 flashes).\n3. Ping static printer IP from dispatch terminal and restart print spooler.',
        'printer,zebra,barcode,dispatch,l1',
        67
    ),
    (
        'SAP MM Goods Receipt (MIGO) Posting Period Closed Error (Simulated)',
        'sap-mm-migo-posting-period-closed',
        (SELECT id FROM knowledge_base_categories WHERE slug = 'sap-functional-guides'),
        (SELECT id FROM ticket_categories WHERE code = 'SAP-MM'),
        (SELECT id FROM users WHERE employee_code = 'SUP-3001'),
        'Warehouse clerk gets simulated posting period error when posting MIGO goods receipt at month-end.',
        '1. Confirm posting date vs current open MM/FI period.\n2. Escalate to L2 SAP Functional + Finance approver if prior period extension is required.\n3. Document approval ticket reference in resolution notes.',
        'sap-mm,migo,posting-period,warehouse,l2',
        29
    ),
    (
        'Weighbridge Terminal Not Syncing Weight to Dispatch App',
        'weighbridge-terminal-sync-failure',
        (SELECT id FROM knowledge_base_categories WHERE slug = 'shop-floor-peripherals'),
        (SELECT id FROM ticket_categories WHERE code = 'WH-DISP'),
        (SELECT id FROM users WHERE employee_code = 'SUP-4001'),
        'Truck tare/gross weight appears on local serial display but fails to populate dispatch gate web screen.',
        '1. Verify COM port service is running on gate PC.\n2. Check local LAN reachability to plant dispatch bridge.\n3. Escalate to L3 if serial-to-TCP gateway firmware or DB queue is deadlocked.',
        'weighbridge,dispatch,serial,l2,l3',
        18
    )
ON CONFLICT (slug) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 8. SAMPLE TICKETS
-- ----------------------------------------------------------------------------
INSERT INTO tickets (
    ticket_number, subject, description, category_id, subcategory, priority, status, escalation_level,
    requester_id, assigned_to_id, department_id, plant_id, sla_policy_id, linked_kb_id,
    response_due_at, first_responded_at, sla_due_at, resolved_at, root_cause, resolution_notes, created_at
) VALUES
    (
        'INC-2026-0001',
        'Dispatch Gate 2 Zebra barcode printer offline — trucks queued',
        'Thermal barcode printer at Dahej Gate 2 is unresponsive; outbound drum labels cannot print.',
        (SELECT id FROM ticket_categories WHERE code = 'PRN-SCAN'),
        'Thermal Label Printer',
        'Critical',
        'In Progress',
        'L1',
        (SELECT id FROM users WHERE employee_code = 'EMP-1002'),
        (SELECT id FROM users WHERE employee_code = 'SUP-2001'),
        (SELECT id FROM departments WHERE code = 'DISP'),
        (SELECT id FROM plants WHERE code = 'DISP-DHJ-01'),
        (SELECT id FROM sla_policies WHERE priority = 'Critical'),
        (SELECT id FROM knowledge_base WHERE slug = 'zebra-barcode-printer-not-printing'),
        NOW() - INTERVAL '1 hour' + INTERVAL '15 minutes',
        NOW() - INTERVAL '52 minutes',
        NOW() + INTERVAL '3 hours',
        NULL,
        NULL,
        NULL,
        NOW() - INTERVAL '1 hour'
    ),
    (
        'INC-2026-0002',
        'Simulated SAP MM MIGO error during raw material GRN at Tarapur',
        'Posting GRN against PO 4500018922 throws simulated posting period error.',
        (SELECT id FROM ticket_categories WHERE code = 'SAP-MM'),
        'MIGO Goods Receipt',
        'High',
        'In Progress',
        'L2',
        (SELECT id FROM users WHERE employee_code = 'EMP-1003'),
        (SELECT id FROM users WHERE employee_code = 'SUP-3001'),
        (SELECT id FROM departments WHERE code = 'WH'),
        (SELECT id FROM plants WHERE code = 'WH-TAR-01'),
        (SELECT id FROM sla_policies WHERE priority = 'High'),
        (SELECT id FROM knowledge_base WHERE slug = 'sap-mm-migo-posting-period-closed'),
        NOW() - INTERVAL '3 hours' + INTERVAL '30 minutes',
        NOW() - INTERVAL '2 hours 40 minutes',
        NOW() + INTERVAL '5 hours',
        NULL,
        NULL,
        NULL,
        NOW() - INTERVAL '3 hours'
    ),
    (
        'INC-2026-0003',
        'SAP GUI account locked for Vapi Plant shift supervisor',
        'Entered wrong password 3 times at shift handover; unable to log into simulated SAP PP.',
        (SELECT id FROM ticket_categories WHERE code = 'SAP-AUTH'),
        'User Lockout',
        'Medium',
        'Resolved',
        'L1',
        (SELECT id FROM users WHERE employee_code = 'EMP-1001'),
        (SELECT id FROM users WHERE employee_code = 'SUP-2001'),
        (SELECT id FROM departments WHERE code = 'PROD'),
        (SELECT id FROM plants WHERE code = 'PLT-VAPI-01'),
        (SELECT id FROM sla_policies WHERE priority = 'Medium'),
        (SELECT id FROM knowledge_base WHERE slug = 'resolving-locked-sap-user-id'),
        NOW() - INTERVAL '1 day' + INTERVAL '2 hours',
        NOW() - INTERVAL '23 hours 30 minutes',
        NOW(),
        NOW() - INTERVAL '22 hours',
        'Multiple failed password attempts during shift change.',
        'Verified employee ID, unlocked simulated SAP account, and confirmed successful logon.',
        NOW() - INTERVAL '1 day'
    ),
    (
        'INC-2026-0004',
        'Weighbridge TCP gateway timeout intermittently dropping weight capture',
        'Dahej weighbridge app loses connection to central reporting DB every 20 minutes.',
        (SELECT id FROM ticket_categories WHERE code = 'WH-DISP'),
        'Weighbridge Integration',
        'Critical',
        'Assigned',
        'L3',
        (SELECT id FROM users WHERE employee_code = 'EMP-1002'),
        (SELECT id FROM users WHERE employee_code = 'SUP-4001'),
        (SELECT id FROM departments WHERE code = 'DISP'),
        (SELECT id FROM plants WHERE code = 'DISP-DHJ-01'),
        (SELECT id FROM sla_policies WHERE priority = 'Critical'),
        (SELECT id FROM knowledge_base WHERE slug = 'weighbridge-terminal-sync-failure'),
        NOW() - INTERVAL '5 hours' + INTERVAL '15 minutes',
        NOW() - INTERVAL '4 hours 50 minutes',
        NOW() - INTERVAL '1 hour', -- intentionally overdue for SLA testing
        NULL,
        NULL,
        NULL,
        NOW() - INTERVAL '5 hours'
    ),
    (
        'INC-2026-0005',
        'Install approved PDF viewer on QA lab workstation',
        'Need PDF reader installed on QC terminal 4 for reading batch COA attachments.',
        (SELECT id FROM ticket_categories WHERE code = 'SW-INST'),
        'Standard Software',
        'Low',
        'New',
        'L1',
        (SELECT id FROM users WHERE employee_code = 'EMP-1001'),
        NULL,
        (SELECT id FROM departments WHERE code = 'QC'),
        (SELECT id FROM plants WHERE code = 'PLT-VAPI-01'),
        (SELECT id FROM sla_policies WHERE priority = 'Low'),
        NULL,
        NOW() + INTERVAL '4 hours',
        NULL,
        NOW() + INTERVAL '48 hours',
        NULL,
        NULL,
        NULL,
        NOW()
    )
ON CONFLICT (ticket_number) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 9. SAMPLE COMMENTS (Public + Internal Work Notes)
-- ----------------------------------------------------------------------------
INSERT INTO ticket_comments (ticket_id, author_id, body, is_internal)
SELECT t.id, u.id, 'Truck queue is building up at Gate 2. Please prioritize.', FALSE
FROM tickets t, users u
WHERE t.ticket_number = 'INC-2026-0001' AND u.employee_code = 'EMP-1002'
AND NOT EXISTS (
    SELECT 1 FROM ticket_comments c WHERE c.ticket_id = t.id AND c.body LIKE 'Truck queue%'
);

INSERT INTO ticket_comments (ticket_id, author_id, body, is_internal)
SELECT t.id, u.id, 'INTERNAL NOTE: Ping to 10.24.8.55 timed out; checking switch port 14 with plant electrician.', TRUE
FROM tickets t, users u
WHERE t.ticket_number = 'INC-2026-0001' AND u.employee_code = 'SUP-2001'
AND NOT EXISTS (
    SELECT 1 FROM ticket_comments c WHERE c.ticket_id = t.id AND c.body LIKE 'INTERNAL NOTE:%'
);

-- ----------------------------------------------------------------------------
-- 10. SAMPLE TICKET HISTORY (Audit Log)
-- ----------------------------------------------------------------------------
INSERT INTO ticket_history (ticket_id, changed_by_id, action_type, field_name, old_value, new_value, notes)
SELECT t.id, u.id, 'CREATED', 'status', NULL, 'New', 'Ticket logged by employee.'
FROM tickets t, users u
WHERE t.ticket_number = 'INC-2026-0004' AND u.employee_code = 'EMP-1002'
AND NOT EXISTS (
    SELECT 1 FROM ticket_history h WHERE h.ticket_id = t.id AND h.action_type = 'CREATED'
);

INSERT INTO ticket_history (ticket_id, changed_by_id, action_type, field_name, old_value, new_value, notes)
SELECT t.id, u.id, 'ESCALATED', 'escalation_level', 'L2', 'L3', 'Escalated to L3 infrastructure/DB team due to recurring gateway socket deadlock.'
FROM tickets t, users u
WHERE t.ticket_number = 'INC-2026-0004' AND u.employee_code = 'SUP-3001'
AND NOT EXISTS (
    SELECT 1 FROM ticket_history h WHERE h.ticket_id = t.id AND h.action_type = 'ESCALATED'
);

-- ----------------------------------------------------------------------------
-- 11. SAMPLE NOTIFICATIONS
-- ----------------------------------------------------------------------------
INSERT INTO notifications (recipient_id, ticket_id, notification_type, title, message, is_read)
SELECT u.id, t.id, 'TICKET_ESCALATED', 'L3 Escalation: INC-2026-0004', 'Weighbridge TCP gateway incident escalated to L3 for root cause analysis.', FALSE
FROM users u, tickets t
WHERE u.employee_code = 'SUP-4001' AND t.ticket_number = 'INC-2026-0004'
AND NOT EXISTS (
    SELECT 1 FROM notifications n WHERE n.recipient_id = u.id AND n.ticket_id = t.id
);

COMMIT;
