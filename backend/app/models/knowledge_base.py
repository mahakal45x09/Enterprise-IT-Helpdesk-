from datetime import datetime
from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base

if TYPE_CHECKING:
    from app.models.ticket import Ticket, TicketCategory
    from app.models.user import User


class KnowledgeBaseCategory(Base):
    __tablename__ = "knowledge_base_categories"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    slug: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    articles: Mapped[List["KnowledgeBase"]] = relationship(
        "KnowledgeBase", back_populates="kb_category"
    )


class KnowledgeBase(Base):
    __tablename__ = "knowledge_base"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    title: Mapped[str] = mapped_column(String(200), nullable=False)
    slug: Mapped[str] = mapped_column(String(220), unique=True, nullable=False)
    kb_category_id: Mapped[int] = mapped_column(
        Integer,
        ForeignKey("knowledge_base_categories.id", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )
    ticket_category_id: Mapped[Optional[int]] = mapped_column(
        Integer,
        ForeignKey("ticket_categories.id", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    author_id: Mapped[int] = mapped_column(
        Integer,
        ForeignKey("users.id", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    symptoms: Mapped[str] = mapped_column(Text, nullable=False)
    resolution_steps: Mapped[str] = mapped_column(Text, nullable=False)
    tags: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    is_published: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False, index=True)
    view_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )

    kb_category: Mapped["KnowledgeBaseCategory"] = relationship(
        "KnowledgeBaseCategory", back_populates="articles"
    )
    ticket_category: Mapped[Optional["TicketCategory"]] = relationship(
        "TicketCategory", back_populates="kb_articles"
    )
    author: Mapped["User"] = relationship(
        "User", foreign_keys=[author_id], back_populates="kb_articles"
    )
    linked_tickets: Mapped[List["Ticket"]] = relationship(
        "Ticket", back_populates="linked_kb"
    )
