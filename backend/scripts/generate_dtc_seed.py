"""Generate 5000+ DTC entries for Toyota, Peugeot, Renault, VW, Honda."""
import json
import random
from pathlib import Path

BRANDS = ["Toyota", "Peugeot", "Renault", "Volkswagen", "Honda"]
SYSTEMS = {
    "P0": "Moteur / transmission",
    "P1": "Moteur / transmission (manufacturer)",
    "P2": "Moteur / transmission (manufacturer)",
    "P3": "Moteur / transmission (manufacturer)",
    "C0": "Châssis / ABS",
    "B0": "Habitacle / airbag",
    "U0": "Réseau / communication",
}

CAUSES = [
    "Capteur défectueux ou câblage oxydé",
    "Fuite ou obstruction circuit",
    "Usure normale du composant",
    "Mélange air/carburant incorrect",
    "Problème électrique intermittent",
]
ACTIONS = [
    "Consultez un mécanicien qualifié",
    "Vérifier le composant concerné",
    "Réparation possible en garage",
    "Entretien préventif recommandé",
]


def severity_for(code: str) -> str:
    n = int(code[-2:], 16) if len(code) >= 4 else 0
    if n >= 12:
        return "r"
    if n >= 8:
        return "o"
    return "g"


def make_entry(code: str, brand: str, idx: int) -> dict:
    sys_key = code[:2]
    system = SYSTEMS.get(sys_key, "Système véhicule")
    sev = severity_for(code)
    return {
        "code": code,
        "brand": brand,
        "title": f"{system} — anomalie {code}",
        "description": f"Code {code} détecté sur {brand}. {system}. Référence locale #{idx}.",
        "causes": CAUSES[:3],
        "recommendation": random.choice(ACTIONS),
        "severity": sev,
        "confidence": round(0.72 + random.random() * 0.23, 2),
    }


def generate() -> list[dict]:
    entries = []
    idx = 0
    prefixes = ["P0", "P1", "P2", "C0", "B0", "U0"]
    per_brand = 1050
    for brand in BRANDS:
        count = 0
        for pfx in prefixes:
            for i in range(256):
                if count >= per_brand:
                    break
                hex_part = f"{i:02X}"
                code = f"{pfx}{hex_part}"
                entries.append(make_entry(code, brand, idx))
                idx += 1
                count += 1
    return entries


def main():
    out_dir = Path(__file__).resolve().parents[1] / "data"
    out_dir.mkdir(parents=True, exist_ok=True)
    data = generate()
    path = out_dir / "dtc_seed.json"
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    print(f"Wrote {len(data)} DTC entries to {path}")
    mobile_assets = Path(__file__).resolve().parents[2] / "auto_diag" / "assets" / "data"
    mobile_assets.mkdir(parents=True, exist_ok=True)
    mobile_path = mobile_assets / "dtc_seed.json"
    with open(mobile_path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    print(f"Copied to {mobile_path}")


if __name__ == "__main__":
    main()
