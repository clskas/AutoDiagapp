import json
from pathlib import Path

_cache: dict[str, dict] | None = None


def _seed_path() -> Path:
    return Path(__file__).resolve().parents[2] / "data" / "dtc_seed.json"


def load_dtc_db() -> dict[str, dict]:
    global _cache
    if _cache is not None:
        return _cache
    path = _seed_path()
    if not path.exists():
        return {}
    with open(path, encoding="utf-8") as f:
        rows = json.load(f)
    _cache = {f"{r['code']}:{r.get('brand', '')}": r for r in rows}
    _cache.update({r["code"]: r for r in rows})
    return _cache


def lookup(code: str, brand: str | None = None) -> dict | None:
    db = load_dtc_db()
    if brand:
        hit = db.get(f"{code}:{brand}")
        if hit:
            return hit
    return db.get(code)
