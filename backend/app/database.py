import logging

from sqlalchemy import create_engine, inspect, text
from sqlalchemy.orm import sessionmaker, DeclarativeBase
from .config import settings

logger = logging.getLogger(__name__)

connect_args = {"check_same_thread": False} if settings.database_url.startswith("sqlite") else {}
engine = create_engine(settings.database_url, connect_args=connect_args)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class Base(DeclarativeBase):
    pass


def _sqlite_add_column_if_missing(table: str, column: str, ddl: str) -> None:
    inspector = inspect(engine)
    if table not in inspector.get_table_names():
        return
    existing = {col["name"] for col in inspector.get_columns(table)}
    if column in existing:
        return
    with engine.begin() as conn:
        conn.execute(text(f"ALTER TABLE {table} ADD COLUMN {ddl}"))
    logger.info("SQLite migration: added %s.%s", table, column)


def migrate_schema() -> None:
    """Add new columns on existing SQLite DBs (create_all does not alter tables)."""
    if not settings.database_url.startswith("sqlite"):
        return
    _sqlite_add_column_if_missing("users", "auth_provider", "auth_provider VARCHAR(16) DEFAULT 'email'")
    _sqlite_add_column_if_missing("users", "firebase_uid", "firebase_uid VARCHAR(128)")
    # hashed_password was NOT NULL; SQLite cannot drop NOT NULL — new social users use empty string fallback.


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
