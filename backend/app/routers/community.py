from fastapi import APIRouter, Query
from ..schemas import CommunityStatsOut

router = APIRouter(prefix="/community", tags=["community"])


@router.get("/breakdowns", response_model=CommunityStatsOut)
def breakdown_stats(
    make: str = Query("Toyota"),
    model: str = Query("Corolla"),
    region: str = Query("Afrique subsaharienne"),
):
    return CommunityStatsOut(
        make=make,
        model=model,
        region=region,
        top_failures=[
            {"code": "P0420", "title": "Catalyseur", "frequency": 0.18},
            {"code": "P0135", "title": "Sonde O2", "frequency": 0.14},
            {"code": "P0171", "title": "Mélange pauvre", "frequency": 0.11},
            {"code": "P0300", "title": "Ratés moteur", "frequency": 0.09},
        ],
    )
