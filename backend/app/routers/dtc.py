from fastapi import APIRouter, Query
from ..schemas import DtcLookupOut
from ..services.dtc_loader import lookup, load_dtc_db

router = APIRouter(prefix="/dtc", tags=["dtc"])


@router.get("/lookup/{code}", response_model=DtcLookupOut)
def dtc_lookup(code: str, brand: str | None = Query(None)):
    row = lookup(code.upper(), brand)
    if not row:
        return DtcLookupOut(
            code=code.upper(),
            title=f"Code {code}",
            description="Code non trouvé dans la base locale",
            causes=["Diagnostic manuel requis"],
            recommendation="Consultez un mécanicien",
            severity="o",
            confidence=0.5,
        )
    return DtcLookupOut(
        code=row["code"],
        title=row["title"],
        description=row["description"],
        causes=row.get("causes", []),
        recommendation=row.get("recommendation", ""),
        severity=row.get("severity", "o"),
        confidence=row.get("confidence", 0.75),
    )


@router.get("/count")
def dtc_count():
    return {"count": len(load_dtc_db())}
