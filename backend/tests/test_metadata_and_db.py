from fastapi.testclient import TestClient
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import (
    Department,
    KnowledgeBase,
    KnowledgeBaseCategory,
    Notification,
    Plant,
    Role,
    SLAPolicy,
    Ticket,
    TicketCategory,
    TicketComment,
    TicketHistory,
    User,
)


def test_metadata_roles_endpoint(client: TestClient):
    response = client.get("/api/v1/metadata/roles")
    assert response.status_code == 200
    roles = response.json()
    assert len(roles) == 3
    assert roles[0]["name"] == "Employee"


def test_metadata_departments_and_plants_endpoints(client: TestClient):
    dept_res = client.get("/api/v1/metadata/departments")
    plant_res = client.get("/api/v1/metadata/plants")
    assert dept_res.status_code == 200
    assert plant_res.status_code == 200
    assert len(dept_res.json()) == 2
    assert len(plant_res.json()) == 2


def test_metadata_categories_sap_filter(client: TestClient):
    all_res = client.get("/api/v1/metadata/categories")
    sap_res = client.get("/api/v1/metadata/categories?sap_only=true")
    it_res = client.get("/api/v1/metadata/categories?sap_only=false")

    assert all_res.status_code == 200
    assert len(all_res.json()) == 2
    assert len(sap_res.json()) == 1
    assert sap_res.json()[0]["code"] == "SAP-MM"
    assert len(it_res.json()) == 1
    assert it_res.json()[0]["code"] == "PRN-SCAN"


def test_metadata_sla_policies_ordered_strictest_first(client: TestClient):
    response = client.get("/api/v1/metadata/sla-policies")
    assert response.status_code == 200
    policies = response.json()
    assert [p["priority"] for p in policies] == ["Critical", "Low"]


def test_orm_relationships_across_models(db_session: Session):
    role = db_session.scalar(select(Role).where(Role.name == "Employee"))
    sup_role = db_session.scalar(select(Role).where(Role.name == "L1_Support"))
    dept = db_session.scalar(select(Department).where(Department.code == "DISP"))
    plant = db_session.scalar(select(Plant).where(Plant.code == "DISP-DHJ-01"))
    category = db_session.scalar(
        select(TicketCategory).where(TicketCategory.code == "PRN-SCAN")
    )
    sla = db_session.scalar(select(SLAPolicy).where(SLAPolicy.priority == "Critical"))

    requester = User(
        employee_code="EMP-TEST-1",
        full_name="Test Employee",
        email="emp.test@sim.local",
        password_hash="placeholder-hash",
        role_id=role.id,
        department_id=dept.id,
        plant_id=plant.id,
    )
    engineer = User(
        employee_code="SUP-TEST-1",
        full_name="Test Engineer",
        email="sup.test@sim.local",
        password_hash="placeholder-hash",
        role_id=sup_role.id,
        department_id=dept.id,
        plant_id=plant.id,
    )
    kb_cat = KnowledgeBaseCategory(name="Peripherals", slug="peripherals")
    db_session.add_all([requester, engineer, kb_cat])
    db_session.flush()

    kb = KnowledgeBase(
        title="Printer Fix",
        slug="printer-fix",
        kb_category_id=kb_cat.id,
        ticket_category_id=category.id,
        author_id=engineer.id,
        symptoms="Offline",
        resolution_steps="Restart spooler",
    )
    db_session.add(kb)
    db_session.flush()

    ticket = Ticket(
        ticket_number="INC-TEST-0001",
        subject="Printer down",
        description="Gate 1 zebra printer offline",
        category_id=category.id,
        priority="Critical",
        status="Assigned",
        escalation_level="L1",
        requester_id=requester.id,
        assigned_to_id=engineer.id,
        department_id=dept.id,
        plant_id=plant.id,
        sla_policy_id=sla.id,
        linked_kb_id=kb.id,
    )
    db_session.add(ticket)
    db_session.flush()

    comment = TicketComment(
        ticket_id=ticket.id,
        author_id=engineer.id,
        body="Internal check started",
        is_internal=True,
    )
    history = TicketHistory(
        ticket_id=ticket.id,
        changed_by_id=engineer.id,
        action_type="ASSIGNED",
        field_name="assigned_to_id",
        new_value=str(engineer.id),
    )
    notification = Notification(
        recipient_id=engineer.id,
        ticket_id=ticket.id,
        notification_type="TICKET_ASSIGNED",
        title="Assigned",
        message="New critical ticket",
    )
    db_session.add_all([comment, history, notification])
    db_session.commit()
    db_session.refresh(ticket)

    assert ticket.requester.email == "emp.test@sim.local"
    assert ticket.assigned_to.email == "sup.test@sim.local"
    assert ticket.plant.code == "DISP-DHJ-01"
    assert ticket.linked_kb.slug == "printer-fix"
    assert len(ticket.comments) == 1
    assert len(ticket.history) == 1
    assert len(ticket.notifications) == 1
