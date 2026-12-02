from typing import List, Optional

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.schemas.metadata import (
    DepartmentOut,
    PlantOut,
    RoleOut,
    SLAPolicyOut,
    TicketCategoryOut,
)
from app.services import metadata_service

router = APIRouter(prefix="/metadata", tags=["Reference Metadata"])


@router.get("/roles", response_model=List[RoleOut], summary="List RBAC Roles")
def get_roles(db: Session = Depends(get_db)) -> List[RoleOut]:
    return metadata_service.list_roles(db)


@router.get("/departments", response_model=List[DepartmentOut], summary="List Departments")
def get_departments(db: Session = Depends(get_db)) -> List[DepartmentOut]:
    return metadata_service.list_departments(db)


@router.get("/plants", response_model=List[PlantOut], summary="List Plants & Locations")
def get_plants(db: Session = Depends(get_db)) -> List[PlantOut]:
    return metadata_service.list_plants(db)


@router.get("/categories", response_model=List[TicketCategoryOut], summary="List Incident Categories")
def get_categories(
    sap_only: Optional[bool] = Query(
        default=None,
        description="Filter by simulated SAP categories (true) or general IT (false).",
    ),
    db: Session = Depends(get_db),
) -> List[TicketCategoryOut]:
    return metadata_service.list_ticket_categories(db, sap_only=sap_only)


@router.get("/sla-policies", response_model=List[SLAPolicyOut], summary="List SLA Policies")
def get_sla_policies(db: Session = Depends(get_db)) -> List[SLAPolicyOut]:
    return metadata_service.list_sla_policies(db)
