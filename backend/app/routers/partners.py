from fastapi import APIRouter, Header, HTTPException
from ..schemas import PartnerWebhook

router = APIRouter(prefix="/partners", tags=["partners"])


@router.post("/webhook")
def partner_webhook(
    body: PartnerWebhook,
    x_api_key: str | None = Header(None),
):
    """F-17 — API partenaires (scaffold)."""
    if not x_api_key:
        raise HTTPException(401, "Clé API partenaire requise")
    return {"received": True, "event": body.event, "status": "queued"}


@router.get("/health")
def partners_health():
    return {"service": "partners-api", "version": "0.1.0-scaffold"}
