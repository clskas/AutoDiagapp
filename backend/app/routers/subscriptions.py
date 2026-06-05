from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from ..auth import get_current_user
from ..database import get_db
from ..models import User, SubscriptionPlan, UserSubscription
from ..schemas import (
    SubscriptionPlanOut,
    UserSubscriptionOut,
    SubscriptionVerifyRequest,
    SubscriptionVerifyOut,
)

router = APIRouter(prefix="/subscriptions", tags=["subscriptions"])

VALID_PLANS = ("free", "pro", "fleet")


def _get_or_create_subscription(db: Session, user_id: int) -> UserSubscription:
    sub = db.query(UserSubscription).filter(UserSubscription.user_id == user_id).first()
    if sub is None:
        sub = UserSubscription(user_id=user_id, plan_id="free", status="active")
        db.add(sub)
        db.commit()
        db.refresh(sub)
    return sub


def _subscription_out(db: Session, sub: UserSubscription) -> UserSubscriptionOut:
    plan = db.get(SubscriptionPlan, sub.plan_id)
    return UserSubscriptionOut(
        plan_id=sub.plan_id,
        plan_name=plan.name_fr if plan else sub.plan_id,
        status=sub.status,
        expires_at=sub.expires_at,
    )


@router.get("/plans", response_model=list[SubscriptionPlanOut])
def list_plans(db: Session = Depends(get_db)):
    return db.query(SubscriptionPlan).order_by(SubscriptionPlan.price_eur).all()


@router.get("/me", response_model=UserSubscriptionOut)
def my_subscription(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    sub = _get_or_create_subscription(db, user.id)
    if sub.expires_at and sub.expires_at < datetime.utcnow() and sub.status == "active":
        sub.status = "expired"
        db.commit()
        db.refresh(sub)
    return _subscription_out(db, sub)


@router.post("/verify", response_model=SubscriptionVerifyOut)
def verify_purchase(
    body: SubscriptionVerifyRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if body.plan_id not in VALID_PLANS:
        raise HTTPException(400, "Plan invalide")
    if body.plan_id == "free":
        raise HTTPException(400, "Le plan gratuit ne nécessite pas de vérification")

    plan = db.get(SubscriptionPlan, body.plan_id)
    if plan is None:
        raise HTTPException(404, "Plan introuvable")

    sub = _get_or_create_subscription(db, user.id)
    expires = datetime.utcnow() + timedelta(days=30)
    sub.plan_id = body.plan_id
    sub.status = "active"
    sub.expires_at = expires
    sub.store_receipt = body.receipt_token
    sub.updated_at = datetime.utcnow()
    db.commit()

    return SubscriptionVerifyOut(
        status="active",
        plan_id=sub.plan_id,
        expires_at=sub.expires_at,
        message="Abonnement activé (validation stub — mode développement)",
    )
