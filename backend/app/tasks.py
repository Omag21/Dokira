from datetime import datetime
import asyncio
from sqlalchemy.orm import Session
from app.database import SessionLocal
from app.models import ArchivePatient, ArchiveMedecin, ArchiveAdmin

async def cleanup_archives_task():
    """
    Tâche de fond qui s'exécute périodiquement pour supprimer les archives expirées (> 5 mois).
    """
    print("🚀 Démarrage du service de nettoyage des archives...")
    while True:
        try:
            # S'exécuter une fois par jour (86400 secondes)
            # Pour les tests ou la première exécution, on peut réduire si besoin
            db: Session = SessionLocal()
            now = datetime.utcnow()
            
            print(f"🧹 Nettoyage des archives expirées - {now}")
            
            # 1. Archives Patients
            expired_patients = db.query(ArchivePatient).filter(ArchivePatient.expire_le < now).all()
            for p in expired_patients:
                db.delete(p)
            
            # 2. Archives Médecins
            expired_medecins = db.query(ArchiveMedecin).filter(ArchiveMedecin.expire_le < now).all()
            for m in expired_medecins:
                db.delete(m)
                
            # 3. Archives Admins
            expired_admins = db.query(ArchiveAdmin).filter(ArchiveAdmin.expire_le < now).all()
            for a in expired_admins:
                db.delete(a)
            
            db.commit()
            db.close()
            
            print(f"✅ Nettoyage terminé. Supprimés : {len(expired_patients)} patients, {len(expired_medecins)} médecins, {len(expired_admins)} admins.")
            
        except Exception as e:
            print(f"❌ Erreur lors du nettoyage des archives : {e}")
            if 'db' in locals():
                db.rollback()
                db.close()
        
        # Attendre 24 heures avant la prochaine exécution
        await asyncio.sleep(86400)
