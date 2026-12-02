-- ============================================================================
-- Phase 2: Database Initialization Script
-- Run this connected to the default 'postgres' database as a superuser.
-- Note: CREATE DATABASE cannot run inside a transaction block in PostgreSQL.
-- ============================================================================

-- Optional: create dedicated application role if it does not exist
DO
$$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'helpdesk_admin') THEN
        CREATE ROLE helpdesk_admin WITH LOGIN PASSWORD 'change_this_local_dev_password';
    END IF;
END
$$;

-- Create the application database if it does not already exist (psql meta-command)
-- In pgAdmin, run only: CREATE DATABASE enterprise_helpdesk_db OWNER helpdesk_admin;
SELECT 'CREATE DATABASE enterprise_helpdesk_db OWNER helpdesk_admin ENCODING ''UTF8'''
WHERE NOT EXISTS (
    SELECT 1 FROM pg_database WHERE datname = 'enterprise_helpdesk_db'
)\gexec
