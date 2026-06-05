from datetime import datetime
from pydantic import BaseModel, Field


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class UserCreate(BaseModel):
    email: str
    password: str
    full_name: str = ""
    role: str = "driver"


class FirebaseAuthRequest(BaseModel):
    id_token: str
    role: str = "driver"
    full_name: str = ""


class UserOut(BaseModel):
    id: int
    email: str
    full_name: str
    role: str
    is_active: bool = True

    class Config:
        from_attributes = True


class AdminUserOut(BaseModel):
    id: int
    email: str
    full_name: str
    role: str
    is_active: bool
    created_at: datetime

    class Config:
        from_attributes = True


class AdminUserUpdate(BaseModel):
    role: str | None = None
    is_active: bool | None = None


class AdminDashboardOut(BaseModel):
    user_count: int
    fleet_count: int
    vehicle_count: int
    alerts_today: int
    diagnostics_count: int


class SubscriptionPlanOut(BaseModel):
    id: str
    name_fr: str
    price_eur: float
    features: list[str] | None = None
    store_product_id: str | None = None

    class Config:
        from_attributes = True


class UserSubscriptionOut(BaseModel):
    plan_id: str
    plan_name: str
    status: str
    expires_at: datetime | None = None

    class Config:
        from_attributes = True


class SubscriptionVerifyRequest(BaseModel):
    plan_id: str
    store: str = "google_play"
    receipt_token: str = "dev-stub"


class SubscriptionVerifyOut(BaseModel):
    status: str
    plan_id: str
    expires_at: datetime | None = None
    message: str = "Abonnement activé (mode développement)"


class AdminSubscriptionOut(BaseModel):
    user_id: int
    user_email: str
    plan_id: str
    status: str
    expires_at: datetime | None = None
    updated_at: datetime | None = None


class VehicleCreate(BaseModel):
    make: str
    model: str
    year: int = 2010
    plate: str = ""
    mileage: int = 0
    fleet_id: int | None = None


class VehicleOut(BaseModel):
    id: int
    make: str
    model: str
    year: int
    plate: str
    mileage: int
    health_score: int
    last_connected_at: datetime | None = None
    fleet_id: int | None = None

    class Config:
        from_attributes = True


class DtcLookupOut(BaseModel):
    code: str
    title: str
    description: str
    causes: list[str]
    recommendation: str
    severity: str
    confidence: float


class DiagnosticRequest(BaseModel):
    vehicle_id: int
    dtc_codes: list[str] = []
    sensors: dict[str, float] = {}


class DiagnosticOut(BaseModel):
    health_score: int
    severity: str
    interpretations: list[dict]
    confidence: float
    disclaimer: str = "Diagnostic indicatif — consultez un mécanicien qualifié."


class AnomalyRequest(BaseModel):
    vehicle_id: int
    series: dict[str, list[float]]


class AnomalyOut(BaseModel):
    anomalies: list[dict]
    model: str = "IsolationForest"


class PredictionRequest(BaseModel):
    vehicle_id: int
    days_of_data: int = Field(default=30, ge=7)


class PredictionOut(BaseModel):
    component: str
    probability: float
    estimated_days: int
    nature: str
    disclaimer: str = "Prédiction basée sur les données — consultez un mécanicien."


class SyncPush(BaseModel):
    items: list[dict]


class FleetVehicleSummary(BaseModel):
    id: int
    name: str
    health_score: int
    last_connection: datetime | None
    active_alerts: int
    driver: str | None = None


class CommunityStatsOut(BaseModel):
    make: str
    model: str
    region: str
    top_failures: list[dict]


class PartnerWebhook(BaseModel):
    event: str
    vehicle_plate: str
    payload: dict = {}


class CustomerCreate(BaseModel):
    full_name: str
    phone: str = ""
    email: str = ""


class CustomerOut(BaseModel):
    id: int
    full_name: str
    phone: str
    email: str

    class Config:
        from_attributes = True


class MechanicVehicleCreate(BaseModel):
    customer_id: int | None = None
    customer_name: str = ""
    make: str
    model: str
    year: int = 2010
    plate: str = ""
    mileage: int = 0


class MechanicVehicleOut(BaseModel):
    id: int
    customer_id: int | None
    customer_name: str
    make: str
    model: str
    year: int
    plate: str
    mileage: int
    health_score: int
    last_session_at: datetime | None = None

    class Config:
        from_attributes = True


class MechanicDiagnosticSave(BaseModel):
    vehicle_id: int
    dtc_codes: list[str] = []
    sensors: dict[str, float] = {}
    health_score: int = 0
    notes: str = ""


class DiagnosticSessionOut(BaseModel):
    id: int
    vehicle_id: int
    started_at: datetime
    dtc_codes: list | None
    sensor_snapshots: dict | None
    health_score: int
    notes: str

    class Config:
        from_attributes = True


class FcmTokenRegister(BaseModel):
    token: str
    platform: str = "android"


class FleetAlertOut(BaseModel):
    id: int
    vehicle_id: int
    alert_type: str
    title: str
    body: str
    severity: str
    read: bool
    created_at: datetime

    class Config:
        from_attributes = True
