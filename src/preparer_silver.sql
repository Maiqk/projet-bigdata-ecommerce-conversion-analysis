-- Lire le CSV Bronze depuis S3.
CREATE TEMP VIEW bronze AS
SELECT *
FROM read_csv_auto('s3://user-m-lin-ece/projet-ecommerce/bronze/online_shoppers_intention.csv');

-- Compter les répétitions en comparant toutes les colonnes du CSV.
SELECT
    COUNT(*) AS lignes_bronze,
    (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM bronze)) AS lignes_distinctes,
    COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM bronze)) AS repetitions
FROM bronze;

-- Conserver toutes les visites et les trois colonnes utiles à l'analyse.
COPY (
    SELECT VisitorType, ProductRelated, Revenue
    FROM bronze
)
TO 's3://user-m-lin-ece/projet-ecommerce/silver/visites.parquet'
(FORMAT PARQUET);

-- Relire le fichier Silver depuis S3 pour vérifier le résultat.
SELECT
    COUNT(*) AS visites_silver,
    COUNT(*) FILTER (WHERE Revenue) AS visites_avec_achat,
    COUNT(*) FILTER (WHERE VisitorType = 'Other') AS visites_other
FROM read_parquet('s3://user-m-lin-ece/projet-ecommerce/silver/visites.parquet');