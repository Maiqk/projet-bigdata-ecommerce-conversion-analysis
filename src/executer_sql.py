# Exécuter un fichier SQL DuckDB sur Onyxia avec accès au stockage S3.
# Lancer avec : python src/executer_sql.py src/analyse.sql
import os
import re
import subprocess
import sys
import time

import duckdb

fichier_sql = sys.argv[1]

# Lire le namespace et en déduire le bucket de l'utilisateur.
namespace = open("/var/run/secrets/kubernetes.io/serviceaccount/namespace").read().strip()
bucket = os.environ.get("BUCKET", namespace)

# Afficher le namespace, la date, le fichier et le bucket pour les preuves.
print("Namespace :", namespace)
print(subprocess.run(["date"], capture_output=True, text=True).stdout.strip())
print("Fichier exécuté :", fichier_sql)
print("Bucket utilisé :", bucket)

# Connecter DuckDB au S3 d'Onyxia avec les identifiants fournis par le service.
con = duckdb.connect()
con.execute("INSTALL httpfs; LOAD httpfs;")
con.execute(
    "CREATE OR REPLACE SECRET s3_onyxia (TYPE s3, KEY_ID '{}', SECRET '{}', "
    "SESSION_TOKEN '{}', ENDPOINT '{}', REGION '{}', URL_STYLE 'path')".format(
        os.environ["AWS_ACCESS_KEY_ID"],
        os.environ["AWS_SECRET_ACCESS_KEY"],
        os.environ.get("AWS_SESSION_TOKEN", ""),
        os.environ.get("AWS_S3_ENDPOINT", "s3.seaweedfs.adm.adaltas.cloud"),
        os.environ.get("AWS_DEFAULT_REGION", "us-east-1"),
    )
)

# Remplacer le bucket écrit dans le fichier SQL par celui de l'utilisateur.
# Permettre ainsi à chacun de reproduire le pipeline dans son propre bucket.
contenu = open(fichier_sql, encoding="utf-8").read()
contenu = re.sub(r"s3://user-[a-z0-9-]+/", "s3://" + bucket + "/", contenu)

# Exécuter chaque requête du fichier.
# Afficher seulement les résultats des SELECT et leur durée d'exécution.
for requete in contenu.split(";"):
    lignes = [l for l in requete.splitlines() if l.strip() and not l.strip().startswith("--")]
    if not lignes:
        continue
    if lignes[0].strip().upper().startswith("SELECT"):
        debut = time.perf_counter()
        print(con.sql(requete))
        print("Durée : {:.0f} ms".format((time.perf_counter() - debut) * 1000))
    else:
        con.execute(requete)
