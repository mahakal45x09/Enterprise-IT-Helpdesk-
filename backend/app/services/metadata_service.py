from typing import List, Optional

from sqlalchemy import select, text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.models.organization import Department, Plant, Role
from app.models.ticket import SLAPolicy, TicketCategory


def check_database_connection(db: Session) -> bool:
    """Verify PostgreSQL connectivity using a lightweight SELECT 1 probe."""
    try:
        db.execute(text("SELECT 1"))
        return True
    except SQLAlchemyError:
        return False


def list_roles(db: Session) -> List[Role]:
    """Return all configured RBAC roles ordered by ID."""
    stmt = select(Role).order_by(Role.id.asc())
    return list(db.scalars(stmt).all())


def list_departments(db: Session, active_only: bool = True) -> List[Department]:
    """Return organizational departments."""
    stmt = select(Department)
    if active_only:
        stmt = stmt.where(Department.is_active.is_(True))
    stmt = stmt.order_by(Department.name.asc())
    return list(db.scalars(stmt).all())


def list_plants(db: Session, active_only: bool = True) -> List[Plant]:
    """Return manufacturing plants, warehouses, and offices."""
    stmt = select(Plant)
    if active_only:
        stmt = stmt.where(Plant.is_active.is_(True))
    stmt = stmt.order_by(Plant.code.asc())
    return list(db.scalars(stmt).all())


def list_ticket_categories(
    db: Session,
    sap_only: Optional[bool] = None,
    active_only: bool = True,
) -> List[TicketCategory]:
    """Return incident categories, optionally filtered by SAP relation."""
    stmt = select(TicketCategory)
    if active_only:
        stmt = stmt.where(TicketCategory.is_active.is_(True))
    if sap_only is True:
        stmt = stmt.where(TicketCategory.is_sap_related.is_(True))
    elif sap_only is False:
        stmt = stmt.where(TicketCategory.is_sap_related.is_(False))
    stmt = stmt.order_by(TicketCategory.id.asc())
    return list(db.scalars(stmt).all())


def list_sla_policies(db: Session, active_only: bool = True) -> List[SLAPolicy]:
    """Return priority-based SLA policies ordered from strictest to longest."""
    stmt = select(SLAPolicy)
    if active_only:
        stmt = stmt.where(SLAPolicy.is_active.is_(True))
    stmt = stmt.order_by(SLAPolicy.resolution_time_minutes.asc())
    return list(db.scalars(stmt).all())
