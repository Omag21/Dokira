"""
Migration: Corriger le type de colonne groupe_sanguin
------------------------------------------------------
Problème : La colonne groupe_sanguin est un ENUM PostgreSQL avec des valeurs
           comme A_POSITIF, A_NEGATIF... mais la DB stocke parfois A+, A-...
Solution  : Convertir la colonne en VARCHAR et normaliser toutes les données
            pour utiliser le format Python (A+, A-, B+, etc.)

EXÉCUTION :
  cd "c:\\Users\\Omag\\Desktop\\Dokira_test\\Dokira 2.0\\backend"
  python fix_groupe_sanguin.py
"""
import sys
import os
from dotenv import load_dotenv
from urllib.parse import quote_plus
from sqlalchemy import create_engine, text

load_dotenv()

# ── Construction de la DATABASE_URL ────────────────────────────────────────
def build_url():
    env_url = os.getenv("DATABASE_URL")
    if env_url and "@" in env_url:
        if not env_url.startswith("postgresql+psycopg://"):
            env_url = env_url.replace("postgresql://", "postgresql+psycopg://", 1)
        return env_url

    user     = os.getenv("DB_USER")     or os.getenv("POSTGRES_USER")     or "postgres"
    password = os.getenv("DB_PASSWORD") or os.getenv("POSTGRES_PASSWORD") or ""
    host     = os.getenv("DB_HOST")     or "localhost"
    port     = os.getenv("DB_PORT")     or "5432"
    db_name  = os.getenv("DB_NAME")     or os.getenv("POSTGRES_DB")       or "dokira"

    return f"postgresql+psycopg://{user}:{quote_plus(password)}@{host}:{port}/{db_name}"

DATABASE_URL = build_url()
print(f"[INFO] Connexion à la base de données…")

try:
    engine = create_engine(DATABASE_URL, echo=False)
    with engine.connect() as conn:
        conn.execute(text("SELECT 1"))
    print("[OK] Connexion réussie.\n")
except Exception as e:
    print(f"[ERREUR] Impossible de se connecter : {e}")
    sys.exit(1)

# ── Mapping : format key-name → format valeur Python  ──────────────────────
ENUM_KEY_TO_DISPLAY = {
    "A_POSITIF":  "A+",
    "A_NEGATIF":  "A-",
    "B_POSITIF":  "B+",
    "B_NEGATIF":  "B-",
    "AB_POSITIF": "AB+",
    "AB_NEGATIF": "AB-",
    "O_POSITIF":  "O+",
    "O_NEGATIF":  "O-",
}

# ── Actions sur les colonnes ────────────────────────────────────────────────
TABLES = ["patients", "dossiers_medicaux"]

def run_migration():
    with engine.begin() as conn:

        # ─── 1) Vérifier l'état actuel des colonnes ─────────────────────────
        print("=== Étape 1 : Vérification des types de colonnes actuels ===")
        for table in TABLES:
            row = conn.execute(text(
                """
                SELECT data_type, udt_name
                FROM information_schema.columns
                WHERE table_name = :tbl AND column_name = 'groupe_sanguin'
                """), {"tbl": table}).fetchone()
            if row:
                print(f"  [{table}.groupe_sanguin] → type: {row.data_type}, udt: {row.udt_name}")
            else:
                print(f"  [{table}] colonne groupe_sanguin NON TROUVÉE")

        # ─── 2) Convertir les colonnes ENUM → VARCHAR ─────────────────────────
        print("\n=== Étape 2 : Conversion ENUM → VARCHAR(20) ===")
        for table in TABLES:
            try:
                conn.execute(text(
                    f"ALTER TABLE {table} "
                    f"ALTER COLUMN groupe_sanguin TYPE VARCHAR(20) "
                    f"USING groupe_sanguin::text"
                ))
                print(f"  [{table}] ✅ Colonne convertie en VARCHAR(20)")
            except Exception as e:
                print(f"  [{table}] ⚠️  {e} (peut-être déjà VARCHAR, on continue)")

        # ─── 3) Normaliser les données existantes ────────────────────────────
        print("\n=== Étape 3 : Normalisation des données ===")
        for table in TABLES:
            nb_total = 0
            for key, display in ENUM_KEY_TO_DISPLAY.items():
                result = conn.execute(text(
                    f"UPDATE {table} SET groupe_sanguin = :display "
                    f"WHERE groupe_sanguin = :key"
                ), {"display": display, "key": key})
                if result.rowcount > 0:
                    print(f"  [{table}] {key} → {display} : {result.rowcount} ligne(s) mise(s) à jour")
                    nb_total += result.rowcount
            if nb_total == 0:
                print(f"  [{table}] Aucune donnée à normaliser (déjà correct)")

        # ─── 4) Supprimer l'ancien type enum PostgreSQL ──────────────────────
        print("\n=== Étape 4 : Suppression de l'ancien type enum PostgreSQL ===")
        try:
            conn.execute(text("DROP TYPE IF EXISTS groupesanguin"))
            print("  [OK] Type 'groupesanguin' supprimé (ou inexistant)")
        except Exception as e:
            print(f"  [⚠️] Impossible de supprimer le type : {e}")

        # ─── 5) Vérification finale ──────────────────────────────────────────
        print("\n=== Étape 5 : Vérification finale ===")
        for table in TABLES:
            rows = conn.execute(text(
                f"SELECT groupe_sanguin, COUNT(*) as nb "
                f"FROM {table} "
                f"WHERE groupe_sanguin IS NOT NULL "
                f"GROUP BY groupe_sanguin"
            )).fetchall()
            if rows:
                print(f"  [{table}] Valeurs présentes :")
                for r in rows:
                    print(f"    → '{r.groupe_sanguin}' : {r.nb} ligne(s)")
            else:
                print(f"  [{table}] Aucun groupe sanguin renseigné")

    print("\n✅ Migration terminée avec succès !")
    print("   Redémarrez le serveur FastAPI pour que les changements prennent effet.")

if __name__ == "__main__":
    run_migration()
