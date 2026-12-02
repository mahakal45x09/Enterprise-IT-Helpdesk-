# Database Scripts (Phase 2)

PostgreSQL DDL and seed scripts for the **Enterprise IT Helpdesk & SAP Support System** (13 normalized tables).

## Execution Order

### Using `psql` (Windows PowerShell)
Add PostgreSQL `bin` to your session PATH if needed (`C:\Program Files\PostgreSQL\18\bin`):

```powershell
$env:Path += ";C:\Program Files\PostgreSQL\18\bin"

# 1. Create role & database (connect to default 'postgres' DB)
psql -U postgres -d postgres -f .\database\01_create_database.sql

# 2. Create all 13 tables, constraints, triggers, and indexes
psql -U postgres -d enterprise_helpdesk_db -f .\database\02_schema.sql

# 3. Insert realistic manufacturing & simulated SAP seed data
psql -U postgres -d enterprise_helpdesk_db -f .\database\03_seed_data.sql

# 4. Run verification queries
psql -U postgres -d enterprise_helpdesk_db -f .\database\04_verification_queries.sql
```

### Using pgAdmin 4
1. Open Query Tool on `postgres` database and run `CREATE DATABASE enterprise_helpdesk_db;` (and create `helpdesk_admin` role if desired).
2. Switch Query Tool connection to `enterprise_helpdesk_db`.
3. Open and execute `02_schema.sql`, then `03_seed_data.sql`, then `04_verification_queries.sql`.
