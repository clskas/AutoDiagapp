from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User
from ..schemas import UserCreate, UserOut, Token, FirebaseAuthRequest
from ..config import settings
from ..auth import hash_password, verify_password, create_token, get_current_user
from ..services.firebase_auth import verify_firebase_id_token, auth_provider_from_token

router = APIRouter(prefix="/auth", tags=["auth"])

VALID_ROLES = ("driver", "mechanic", "fleet", "admin")


def _normalize_role(role: str, *, allow_admin: bool = False) -> str:
    if role == "fleet_manager":
        return "fleet"
    if role == "admin":
        if not allow_admin:
            raise HTTPException(400, "Rôle invalide")
        return "admin"
    if role not in ("driver", "mechanic", "fleet"):
        raise HTTPException(400, "Rôle invalide")
    return role


@router.post("/register", response_model=UserOut)
def register(body: UserCreate, db: Session = Depends(get_db)):
    if db.query(User).filter(User.email == body.email).first():
        raise HTTPException(400, "Email déjà utilisé")
    allow_admin = settings.allow_admin_register and body.role == "admin"
    role = _normalize_role(body.role, allow_admin=allow_admin)
    user = User(
        email=body.email,
        hashed_password=hash_password(body.password),
        full_name=body.full_name,
        role=role,
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


@router.post("/login", response_model=Token)
def login(form: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == form.username).first()
    if not user or not verify_password(form.password, user.hashed_password):
        raise HTTPException(401, "Identifiants incorrects")
    if not user.is_active:
        raise HTTPException(403, "Compte suspendu")
    return Token(access_token=create_token({"sub": str(user.id)}))


@router.post("/firebase", response_model=Token)
def firebase_login(body: FirebaseAuthRequest, db: Session = Depends(get_db)):
    try:
        decoded = verify_firebase_id_token(body.id_token)
    except ValueError as e:
        raise HTTPException(401, str(e))
    except Exception:
        raise HTTPException(401, "Token Firebase invalide ou expiré")

    uid = decoded.get("uid")
    email = decoded.get("email")
    if not uid:
        raise HTTPException(400, "UID Firebase manquant")
    if not email:
        raise HTTPException(400, "Email requis — activez la partage d'email dans Firebase / le fournisseur")

    provider = auth_provider_from_token(decoded)
    display_name = body.full_name or decoded.get("name") or ""

    user = db.query(User).filter(User.firebase_uid == uid).first()
    if user is None:
        user = db.query(User).filter(User.email == email).first()
        if user is not None:
            if user.firebase_uid and user.firebase_uid != uid:
                raise HTTPException(400, "Email déjà associé à un autre compte Firebase")
            user.firebase_uid = uid
            if display_name and not user.full_name:
                user.full_name = display_name
        else:
            role = _normalize_role(body.role, allow_admin=False)
            user = User(
                email=email,
                hashed_password="",
                full_name=display_name,
                role=role,
                auth_provider=provider,
                firebase_uid=uid,
            )
            db.add(user)
    db.commit()
    db.refresh(user)
    return Token(access_token=create_token({"sub": str(user.id)}))


@router.get("/me", response_model=UserOut)
def me(user: User = Depends(get_current_user)):
    return user
