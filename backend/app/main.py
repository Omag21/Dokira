from pathlib import Path
from fastapi import FastAPI, Depends, Request, HTTPException
from fastapi.responses import HTMLResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.gzip import GZipMiddleware
from app.database import Base, engine, get_db, SessionLocal
from app.views import router as views_router
from app.urls import router as api_router
from app.views_medecin import router as medecin_router
from dotenv import load_dotenv
import time
import asyncio
from app.views_admin import router as admin_router 
from app.tasks import cleanup_archives_task
from app.security import hash_password
from app.models import Admin
from sqlalchemy import text
from sqlalchemy import text
import os
from app.schema import ChatRequest, ChatResponse
from app.services.ai_factory import get_ai_service

load_dotenv()

# Configurer les modèles
templates = Jinja2Templates(directory="app/templates")
# Activer le cache des templates (important pour la performance)
templates.env.cache_size = 1000 

app = FastAPI(title="Dokira 2.0", version="2.0.0")

# 1. ACTIVER LA COMPRESSION GZIP (Indispensable pour charger les gros fichiers JS/CSS)
app.add_middleware(GZipMiddleware, minimum_size=1000)

# Inclure les routeurs
app.include_router(views_router)
app.include_router(api_router, prefix="/api")
app.include_router(medecin_router)                                                                                                                                                                                                 
app.include_router(admin_router) 

# Monte le dossier static pour servir CSS, JS, images
app.mount("/static", StaticFiles(directory="app/static"), name="static")

@app.on_event("startup")
async def startup_event():
    # Lancer le nettoyage des archives en tâche de fond
    asyncio.create_task(cleanup_archives_task())

# Middleware pour mesurer le temps de chargement
@app.middleware("http")
async def add_process_time_header(request: Request, call_next):
    start_time = time.time()
    response = await call_next(request)
    process_time = time.time() - start_time
    response.headers["X-Process-Time"] = str(process_time)
    
    # Stratégie de Cache pour les fichiers statiques (images, css, js)
    if request.url.path.startswith("/static"):
        # Cache de 1 jour pour les fichiers statiques
        response.headers["Cache-Control"] = "public, max-age=86400"
    
    print(f"Request to {request.url.path} took {process_time:.3f}s")
    return response

# Fonction pour créer les tables (ne sera exécutée qu'une fois)
def create_tables():
    try:
        print("Creating database tables...")
        start = time.time()
        Base.metadata.create_all(bind=engine)
        end = time.time()
        print(f"Tables created successfully in {end-start:.3f}s")
    except Exception as e:
        print(f"Error creating tables: {e}")
        # Ne pas bloquer le démarrage si la base n'est pas accessible
        pass

# Ajoute les nouvelles colonnes partenaires si elles n'existent pas encore (simple ALTER)
def ensure_partenaire_columns():
    try:
        with engine.connect() as conn:
            conn.execute(text("ALTER TABLE partenaires ADD COLUMN IF NOT EXISTS adresse VARCHAR(500);"))
            conn.execute(text("ALTER TABLE partenaires ADD COLUMN IF NOT EXISTS specialisation VARCHAR(200);"))
            conn.execute(text("ALTER TABLE medecins ADD COLUMN IF NOT EXISTS diplome_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE medecins ADD COLUMN IF NOT EXISTS autorisation_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE medecins ADD COLUMN IF NOT EXISTS inscription_ordre_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE medecins ADD COLUMN IF NOT EXISTS carte_pro_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE admins ADD COLUMN IF NOT EXISTS diplome_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE admins ADD COLUMN IF NOT EXISTS autorisation_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE admins ADD COLUMN IF NOT EXISTS inscription_ordre_url VARCHAR(500);"))
            conn.execute(text("ALTER TABLE admins ADD COLUMN IF NOT EXISTS carte_pro_url VARCHAR(500);"))
            placeholder_doc = "/static/uploads/documents/doc_2_20260129_041602_emsi.jpg"
            conn.execute(text(f"""
UPDATE medecins SET diplome_url = COALESCE(diplome_url, '{placeholder_doc}'),
 autorisation_url = COALESCE(autorisation_url, '{placeholder_doc}'),
 inscription_ordre_url = COALESCE(inscription_ordre_url, '{placeholder_doc}'),
 carte_pro_url = COALESCE(carte_pro_url, '{placeholder_doc}');
UPDATE admins SET diplome_url = COALESCE(diplome_url, '{placeholder_doc}'),
 autorisation_url = COALESCE(autorisation_url, '{placeholder_doc}'),
 inscription_ordre_url = COALESCE(inscription_ordre_url, '{placeholder_doc}'),
 carte_pro_url = COALESCE(carte_pro_url, '{placeholder_doc}');
"""))
            conn.commit()
            print("Checked partenaires extra columns.")
    except Exception as e:
        print(f"Warning: could not ensure partenaire columns: {e}")

# Exécuter la création des tables au démarrage
create_tables()
ensure_partenaire_columns()

@app.get("/", response_class=HTMLResponse)
def index(request: Request):
    return templates.TemplateResponse("main.html", {"request": request})

@app.get("/health")
def health_check():
    return {"status": "healthy", "timestamp": time.time()}


@app.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    try:
        service = get_ai_service(request.provider)
        result = await service.generate_text(request.prompt)
        return ChatResponse(**result)

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/bootstrap-admin")
def bootstrap_admin(token: str):
    # One-time bootstrap for remote test deployments
    expected = os.getenv("ADMIN_BOOTSTRAP_TOKEN")
    if not expected or token != expected:
        return {"ok": False, "error": "unauthorized"}

    email = os.getenv("ADMIN_EMAIL")
    password = os.getenv("ADMIN_PASSWORD")
    if not email or not password:
        return {"ok": False, "error": "missing ADMIN_EMAIL or ADMIN_PASSWORD"}

    db = SessionLocal()
    try:
        existing = db.query(Admin).filter(Admin.email == email).first()
        if existing:
            return {"ok": True, "status": "already_exists", "email": email}

        admin = Admin(
            email=email,
            mot_de_passe_hash=hash_password(password),
            nom=os.getenv("ADMIN_LAST_NAME") or "ADMIN",
            prenom=os.getenv("ADMIN_FIRST_NAME") or "TEST",
            telephone=os.getenv("ADMIN_PHONE") or "000000000",
            est_actif=True,
            est_super_admin=True,
            statut_inscription="APPROUVE"
        )
        db.add(admin)
        db.commit()
        return {"ok": True, "status": "created", "email": email}
    except Exception as e:
        db.rollback()
        return {"ok": False, "error": str(e)}
    finally:
        db.close()
