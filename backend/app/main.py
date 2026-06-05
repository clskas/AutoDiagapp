from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .config import settings
from .database import engine, Base, migrate_schema
from .routers import auth, vehicles, dtc, diagnostics, ml, fleet, sync, community, partners, mechanic, notifications

Base.metadata.create_all(bind=engine)
migrate_schema()

app = FastAPI(
    title=settings.app_name,
    description="API AutoDiag — diagnostic OBD-II, flotte, IA prédictive",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[settings.cors_origins] if settings.cors_origins != "*" else ["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

api = FastAPI()
prefix = "/api/v1"

app.include_router(auth.router, prefix=f"{prefix}")
app.include_router(vehicles.router, prefix=f"{prefix}")
app.include_router(dtc.router, prefix=f"{prefix}")
app.include_router(diagnostics.router, prefix=f"{prefix}")
app.include_router(ml.router, prefix=f"{prefix}")
app.include_router(fleet.router, prefix=f"{prefix}")
app.include_router(sync.router, prefix=f"{prefix}")
app.include_router(community.router, prefix=f"{prefix}")
app.include_router(partners.router, prefix=f"{prefix}")
app.include_router(mechanic.router, prefix=f"{prefix}")
app.include_router(notifications.router, prefix=f"{prefix}")


@app.get("/")
def root():
    return {"app": settings.app_name, "docs": "/docs", "api": "/api/v1"}


@app.get("/health")
def health():
    return {
        "status": "ok",
        "version": app.version,
        "firebase_auth": True,
    }
