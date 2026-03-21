import sys
import os
# Ajouter le dossier parent au path pour importer app
sys.path.append(os.path.join(os.getcwd(), 'backend'))

from sqlalchemy.orm import Session
from backend.app.database import SessionLocal, engine
from backend.app.models import Admin, Base
from backend.app.security import hash_password

def create_admin():
    db = SessionLocal()
    try:
        email = "gedeonakoubouangokelele@gmail.com"
        # Vérifier si l'admin existe déjà
        existing_admin = db.query(Admin).filter(Admin.email == email).first()
        if existing_admin:
            print(f"L'administrateur avec l'email {email} existe déjà.")
            return

        new_admin = Admin(
            email=email,
            mot_de_passe_hash=hash_password("gedeon@123"),
            nom="AKOUBOUANGOKELELE",
            prenom="Gedeon",
            telephone="077000000",
            est_actif=True,
            est_super_admin=True,
            statut_inscription="APPROUVÉ"
        )
        db.add(new_admin)
        db.commit()
        print(f"Administrateur {email} créé avec succès.")
    except Exception as e:
        import traceback
        traceback.print_exc()
        print(f"Erreur lors de la création de l'administrateur : {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    create_admin()
