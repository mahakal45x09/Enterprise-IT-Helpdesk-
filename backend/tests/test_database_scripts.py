from pathlib import Path
import re

ROOT_DIR = Path(__file__).resolve().parents[2]
DATABASE_DIR = ROOT_DIR / "database"

REQUIRED_TABLES = [
    "users",
    "roles",
    "departments",
    "plants",
    "tickets",
    "ticket_categories",
    "ticket_comments",
    "ticket_attachments",
    "ticket_history",
    "sla_policies",
    "notifications",
    "knowledge_base",
    "knowledge_base_categories",
]


def test_sql_scripts_exist():
    expected_files = [
        "01_create_database.sql",
        "02_schema.sql",
        "03_seed_data.sql",
        "04_verification_queries.sql",
    ]
    for filename in expected_files:
        assert (DATABASE_DIR / filename).is_file(), f"Missing {filename}"


def test_schema_defines_all_13_required_tables():
    schema_sql = (DATABASE_DIR / "02_schema.sql").read_text(encoding="utf-8")
    created_tables = set(
        re.findall(
            r"CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+([a-z_]+)",
            schema_sql,
            flags=re.IGNORECASE,
        )
    )
    assert set(REQUIRED_TABLES).issubset(created_tables)
    assert len(created_tables) == 13


def test_schema_and_seed_transactions_are_balanced():
    for filename in ("02_schema.sql", "03_seed_data.sql"):
        sql = (DATABASE_DIR / filename).read_text(encoding="utf-8")
        assert "BEGIN;" in sql
        assert "COMMIT;" in sql


def test_seed_data_covers_roles_sla_and_12_categories():
    seed_sql = (DATABASE_DIR / "03_seed_data.sql").read_text(encoding="utf-8")
    for role in ("Employee", "L1_Support", "L2_Support", "L3_Support", "Admin"):
        assert f"'{role}'" in seed_sql
    for priority in ("Critical", "High", "Medium", "Low"):
        assert f"'{priority}'" in seed_sql
    for cat_code in (
        "SAP-AUTH",
        "SAP-MM",
        "SAP-PP",
        "SAP-SD",
        "SAP-FICO",
        "PRN-SCAN",
        "NET-CONN",
        "MAIL-OFF",
        "HW-ISSUE",
        "SW-INST",
        "DB-ACCESS",
        "WH-DISP",
    ):
        assert f"'{cat_code}'" in seed_sql
