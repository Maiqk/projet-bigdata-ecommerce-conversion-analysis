# projet-bigdata-ecommerce-conversion-analysis
Projet ING4 à l’ECE — Analyse des parcours de navigation et du taux d’achat d’un site e-commerce avec SQL, DuckDB et S3

# Analyse du taux de conversion en e-commerce

## Auteurs
ZHANG YANG Lucas et LIN Mike — ECE, ING4.

## Prérequis
Un compte Onyxia, un bucket S3 personnel et le service `vscode-pyspark` avec Git, Python, DuckDB et AWS CLI. Configurer l’accès S3 depuis **Data Storage → S3 Profile Details**.

## Jeu de données
*Online Shoppers Purchasing Intention Dataset*, téléchargé le 7 décembre 2026 depuis le [UCI Machine Learning Repository](https://doi.org/10.24432/C5F88Q), sous licence CC BY 4.0. Le fichier `online_shoppers_intention.csv` contient 12 330 visites et pèse 1 072 063 octets (1,07 Mo).

## Problématique
Quels profils de visite présentent le taux d’achat le plus élevé sur le site ? Nous comparons les nouveaux visiteurs et les visiteurs déjà venus selon le nombre de pages produit consultées : 0–10, 11–30, 31–60 et 61 ou plus.

## Stockage S3
Bucket utilisé pour notre exécution : `s3://user-m-lin-ece/projet-ecommerce/`.

| Couche | Fichier | Contenu |
|---|---|---|
| Bronze | `bronze/online_shoppers_intention.csv` | CSV brut téléchargé depuis UCI |
| Silver | `silver/visites.parquet` | Type de visiteur, nombre de pages produit et achat pour les 12 330 visites |
| Gold | `gold/taux_achat_par_profil.parquet` | Nombre de visites, visites avec achat et taux d’achat pour chacun des 8 profils |

## Reproduire le projet sur Onyxia

1. Cloner le dépôt et ouvrir son dossier dans le terminal :
   ```bash
   git clone https://github.com/Maiqk/projet-bigdata-ecommerce-conversion-analysis.git
   cd projet-bigdata-ecommerce-conversion-analysis
   ```

2. Télécharger le dataset depuis le lien UCI ci-dessus, décompresser l’archive et placer le CSV dans le dossier du dépôt sur Onyxia. Déposer le fichier brut dans son bucket :
   ```bash
   export BUCKET="$KUBERNETES_NAMESPACE"
   aws s3 --profile default cp online_shoppers_intention.csv \
     "s3://$BUCKET/projet-ecommerce/bronze/online_shoppers_intention.csv"
   ```

3. Contrôler Bronze, préparer Silver, puis produire Gold. Le script `executer_sql.py` adapte les chemins S3 au bucket de l’utilisateur :
   ```bash
   python src/executer_sql.py src/controle_bronze.sql
   python src/executer_sql.py src/preparer_silver.sql
   python src/executer_sql.py src/analyse.sql
   ```
   Le tableau Gold contient 8 profils, 12 245 visites et 1 892 visites avec achat. Les 85 visites de type `Other` sont conservées en Silver et exclues de la comparaison en Gold.

4. Vérifier indépendamment un résultat à partir du CSV brut :
   ```bash
   python src/verification.py online_shoppers_intention.csv
   ```
   Pour les nouveaux visiteurs ayant consulté 31 à 60 pages produit, Python et DuckDB donnent 66 visites avec achat sur 197, soit 33,5 %.

**Relance.** Si le CSV est déjà dans Bronze, reprendre à l’étape 3. Pour refaire la vérification Python sur un nouveau service Onyxia, récupérer d’abord le CSV avec `aws s3 --profile default cp "s3://$KUBERNETES_NAMESPACE/projet-ecommerce/bronze/online_shoppers_intention.csv" .`

Les captures d’exécution sont dans `evidence/`. Les scripts `src/exploration_pages.sql` et `src/mesure_formats.sql` documentent le choix des tranches et la comparaison CSV/Parquet.