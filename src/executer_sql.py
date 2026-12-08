# Exécuter un fichier SQL DuckDB sur Onyxia avec accès au stockage S3.
# Utilisation : python src/executer_sql.py src/analyse.sql
import os
import subprocess
import sys

import duckdb

fichier_sql = sys.argv[1]

# Afficher le namespace, la date et le fichier exécuté pour les preuves.
namespace = open("/var/run/secrets/kubernetes.io/serviceaccount/namespace").read().strip()
print("Namespace :", namespace)
print(subprocess.run(["date"], capture_output=True, text=True).stdout.strip())
print("Fichier exécuté :", fichier_sql)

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

# Exécuter chaque requête du fichier et afficher les résultats.
for requete in open(fichier_sql, encoding="utf-8").read().split(";"):
    lignes = [l for l in requete.splitlines() if l.strip() and not l.strip().startswith("--")]
    if not lignes:
        continue
    resultat = con.sql(requete)
    if resultat is not None:
        print(resultat)
