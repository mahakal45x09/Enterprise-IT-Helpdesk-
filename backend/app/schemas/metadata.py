from typing import Optional

from pydantic import BaseModel, ConfigDict


class RoleOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    display_name: str
    description: Optional[str] = None


class DepartmentOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    code: str
    name: str
    description: Optional[str] = None
    is_active: bool


class PlantOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    code: str
    name: str
    location_type: str
    city: str
    state: str
    is_active: bool


class TicketCategoryOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    code: str
    name: str
    default_support_tier: str
    is_sap_related: bool
    description: Optional[str] = None
    is_active: bool


class SLAPolicyOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    priority: str
    response_time_minutes: int
    resolution_time_minutes: int
    description: Optional[str] = None
    is_active: bool
