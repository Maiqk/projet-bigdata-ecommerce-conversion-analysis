# Analyse du taux de conversion en e-commerce

**Auteurs :** ZHANG YANG Lucas et LIN Mike — ECE, ING4.

## Prérequis
Onyxia avec le service `vscode-pyspark`, Git, Python avec le module `duckdb`, DuckDB CLI et AWS CLI. Configurer l’accès S3 depuis **Data Storage → S3 Profile Details**.

## Jeu de données
[Online Shoppers Purchasing Intention — UCI](https://doi.org/10.24432/C5F88Q), licence **CC BY 4.0**, téléchargé le **07/12/2026**. Fichier `online_shoppers_intention.csv` : **12 330 visites**, **1 072 063 octets (1,07 Mo)**.

## Problématique
Quels profils de visite présentent le taux d’achat le plus élevé ? Les profils combinent le type de visiteur (nouveau ou déjà venu) et le nombre de pages produit consultées (0–10, 11–30, 31–60, 61+).

## Stockage S3
Préfixe de notre exécution : `s3://user-m-lin-ece/projet-ecommerce/`.
- **Bronze :** `bronze/online_shoppers_intention.csv` — données brutes.
- **Silver :** `silver/visites.parquet` — trois colonnes utiles, 12 330 visites.
- **Gold :** `gold/taux_achat_par_profil.parquet` — huit profils, hors catégorie `Other`.
- **Mesures :** `mesures/visites_completes.parquet` — données complètes pour comparer les formats.

## Reproduction
**1. Cloner le dépôt :**
```bash
git clone https://github.com/Maiqk/projet-bigdata-ecommerce-conversion-analysis.git
cd projet-bigdata-ecommerce-conversion-analysis
```

**2. Télécharger et décompresser le dataset depuis le lien UCI ci-dessus.** Placer le CSV à la racine du dépôt, puis l’envoyer sur S3 :
```bash
export BUCKET="$(cat /var/run/secrets/kubernetes.io/serviceaccount/namespace)"
aws s3 --profile default cp online_shoppers_intention.csv "s3://$BUCKET/projet-ecommerce/bronze/online_shoppers_intention.csv"
```

**3. Exécuter le pipeline et les analyses complémentaires :**
```bash
python src/executer_sql.py src/controle_bronze.sql
python src/executer_sql.py src/preparer_silver.sql
python src/executer_sql.py src/exploration_pages.sql
python src/executer_sql.py src/analyse.sql
python src/executer_sql.py src/mesure_formats.sql
```
Le lanceur adapte les chemins au bucket de l’utilisateur. Gold doit contenir **8 profils, 12 245 visites et 1 892 visites avec achat**.

**4. Vérifier indépendamment un résultat :**
```bash
python src/verification.py online_shoppers_intention.csv
```
Résultat attendu : **66 visites avec achat sur 197, soit 33,5 %**, pour les nouveaux visiteurs ayant consulté 31 à 60 pages produit.

**Relance :** si Bronze existe déjà, définir `BUCKET` comme à l’étape 2 puis reprendre à l’étape 3. Si le CSV local manque pour la vérification :
```bash
aws s3 --profile default cp "s3://$BUCKET/projet-ecommerce/bronze/online_shoppers_intention.csv" .
```
Les preuves d’exécution numérotées sont disponibles dans `evidence/`.
