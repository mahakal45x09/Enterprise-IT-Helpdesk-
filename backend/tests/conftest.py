from collections.abc import Generator

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.orm import Session, sessionmaker
from sqlalchemy.pool import StaticPool

from app.db.base import Base
from app.db.session import get_db
from app.main import app
from app.models import (
    Department,
    Plant,
    Role,
    SLAPolicy,
    TicketCategory,
)

TEST_DATABASE_URL = "sqlite:///:memory:"

test_engine = create_engine(
    TEST_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)


@event.listens_for(test_engine, "connect")
def _enable_sqlite_foreign_keys(dbapi_connection, _connection_record):
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.close()


TestingSessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=test_engine,
    class_=Session,
)


def _seed_reference_data(db: Session) -> None:
    db.add_all(
        [
            Role(name="Employee", display_name="Employee"),
            Role(name="L1_Support", display_name="L1 Support Engineer"),
            Role(name="Admin", display_name="System Administrator"),
        ]
    )
    db.add_all(
        [
            Department(code="PROD", name="Production Operations"),
            Department(code="DISP", name="Dispatch & Logistics"),
        ]
    )
    db.add_all(
        [
            Plant(
                code="PLT-VAPI-01",
                name="Vapi Manufacturing Unit 1",
                location_type="Manufacturing Plant",
                city="Vapi",
                state="Gujarat",
            ),
            Plant(
                code="DISP-DHJ-01",
                name="Dahej Tanker Dispatch Hub",
                location_type="Dispatch Hub",
                city="Dahej",
                state="Gujarat",
            ),
        ]
    )
    db.add_all(
        [
            TicketCategory(
                code="SAP-MM",
                name="SAP MM (Materials Management)",
                default_support_tier="L2",
                is_sap_related=True,
            ),
            TicketCategory(
                code="PRN-SCAN",
                name="Printer & Barcode Scanner Problems",
                default_support_tier="L1",
                is_sap_related=False,
            ),
        ]
    )
    db.add_all(
        [
            SLAPolicy(
                priority="Critical",
                response_time_minutes=15,
                resolution_time_minutes=240,
            ),
            SLAPolicy(
                priority="Low",
                response_time_minutes=240,
                resolution_time_minutes=2880,
            ),
        ]
    )
    db.commit()


@pytest.fixture()
def db_session() -> Generator[Session, None, None]:
    Base.metadata.create_all(bind=test_engine)
    db = TestingSessionLocal()
    _seed_reference_data(db)
    try:
        yield db
    finally:
        db.close()
        Base.metadata.drop_all(bind=test_engine)


@pytest.fixture()
def client(db_session: Session) -> Generator[TestClient, None, None]:
    def override_get_db() -> Generator[Session, None, None]:
        yield db_session

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()
