from datetime import datetime
from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base

if TYPE_CHECKING:
    from app.models.knowledge_base import KnowledgeBase
    from app.models.notification import Notification
    from app.models.organization import Department, Plant, Role
    from app.models.ticket import Ticket, TicketAttachment, TicketComment, TicketHistory


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    employee_code: Mapped[str] = mapped_column(String(30), unique=True, nullable=False)
    full_name: Mapped[str] = mapped_column(String(120), nullable=False)
    email: Mapped[str] = mapped_column(String(150), unique=True, nullable=False, index=True)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    phone: Mapped[Optional[str]] = mapped_column(String(30), nullable=True)

    role_id: Mapped[int] = mapped_column(
        Integer, ForeignKey("roles.id", onupdate="CASCADE", ondelete="RESTRICT"), nullable=False, index=True
    )
    department_id: Mapped[Optional[int]] = mapped_column(
        Integer, ForeignKey("departments.id", onupdate="CASCADE", ondelete="SET NULL"), nullable=True, index=True
    )
    plant_id: Mapped[Optional[int]] = mapped_column(
        Integer, ForeignKey("plants.id", onupdate="CASCADE", ondelete="SET NULL"), nullable=True, index=True
    )

    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False, index=True)
    last_login_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )

    role: Mapped["Role"] = relationship("Role", back_populates="users")
    department: Mapped[Optional["Department"]] = relationship("Department", back_populates="users")
    plant: Mapped[Optional["Plant"]] = relationship("Plant", back_populates="users")

    requested_tickets: Mapped[List["Ticket"]] = relationship(
        "Ticket", foreign_keys="Ticket.requester_id", back_populates="requester"
    )
    assigned_tickets: Mapped[List["Ticket"]] = relationship(
        "Ticket", foreign_keys="Ticket.assigned_to_id", back_populates="assigned_to"
    )
    comments: Mapped[List["TicketComment"]] = relationship(
        "TicketComment", foreign_keys="TicketComment.author_id", back_populates="author"
    )
    attachments: Mapped[List["TicketAttachment"]] = relationship(
        "TicketAttachment", foreign_keys="TicketAttachment.uploaded_by_id", back_populates="uploaded_by"
    )
    history_entries: Mapped[List["TicketHistory"]] = relationship(
        "TicketHistory", foreign_keys="TicketHistory.changed_by_id", back_populates="changed_by"
    )
    kb_articles: Mapped[List["KnowledgeBase"]] = relationship(
        "KnowledgeBase", foreign_keys="KnowledgeBase.author_id", back_populates="author"
    )
    notifications: Mapped[List["Notification"]] = relationship(
        "Notification", foreign_keys="Notification.recipient_id", back_populates="recipient"
    )
