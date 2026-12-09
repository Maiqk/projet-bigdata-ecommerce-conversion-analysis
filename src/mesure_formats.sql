-- Convertir le CSV Bronze complet en Parquet pour comparer les deux formats à contenu égal.
COPY (
    SELECT *
    FROM read_csv_auto('s3://user-m-lin-ece/projet-ecommerce/bronze/online_shoppers_intention.csv')
)
TO 's3://user-m-lin-ece/projet-ecommerce/mesures/visites_completes.parquet'
(FORMAT PARQUET);

-- Comparer la taille des fichiers stockés sur S3.
SELECT
    regexp_extract(filename, 'projet-ecommerce/(.*)', 1) AS fichier,
    ROUND(size / 1024, 1) AS taille_kio
FROM read_blob('s3://user-m-lin-ece/projet-ecommerce/**')
ORDER BY fichier;

-- Mesurer le temps de la même agrégation sur le CSV.
SELECT VisitorType, COUNT(*) AS visites, COUNT(*) FILTER (WHERE Revenue) AS achats
FROM read_csv_auto('s3://user-m-lin-ece/projet-ecommerce/bronze/online_shoppers_intention.csv')
GROUP BY ALL
ORDER BY VisitorType;

-- Mesurer le temps de la même agrégation sur le Parquet.
SELECT VisitorType, COUNT(*) AS visites, COUNT(*) FILTER (WHERE Revenue) AS achats
FROM read_parquet('s3://user-m-lin-ece/projet-ecommerce/mesures/visites_completes.parquet')
GROUP BY ALL
ORDER BY VisitorType;
