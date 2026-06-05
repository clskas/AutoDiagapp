#!/usr/bin/env python3
"""Create the first admin user (CLI). Usage:
  cd backend
  py -3 scripts/create_admin.py admin@example.com SecurePass123 "Admin AutoDiag"
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.auth import hash_password
from app.database import SessionLocal
from app.models import User


def main() -> None:
    parser = argparse.ArgumentParser(description="Créer un compte administrateur AutoDiag")
    parser.add_argument("email", help="Email admin")
    parser.add_argument("password", help="Mot de passe")
    parser.add_argument("full_name", nargs="?", default="Administrateur", help="Nom complet")
    args = parser.parse_args()

    db = SessionLocal()
    try:
        existing = db.query(User).filter(User.email == args.email).first()
        if existing:
            if existing.role == "admin":
                print(f"Compte admin déjà existant : {args.email}")
                return
            existing.role = "admin"
            existing.is_active = True
            if args.password:
                existing.hashed_password = hash_password(args.password)
            db.commit()
            print(f"Compte promu admin : {args.email}")
            return

        user = User(
            email=args.email,
            hashed_password=hash_password(args.password),
            full_name=args.full_name,
            role="admin",
            is_active=True,
        )
        db.add(user)
        db.commit()
        print(f"Admin créé : {args.email}")
    finally:
        db.close()


if __name__ == "__main__":
    main()
