-- Calculer le taux d'achat par type de visiteur et par tranche de pages produit.
-- Exclure les 85 visites 'Other', dont le profil n'est pas interprétable.
CREATE OR REPLACE TEMP VIEW gold AS
SELECT
    CASE VisitorType
        WHEN 'New_Visitor' THEN 'Nouveau'
        WHEN 'Returning_Visitor' THEN 'Déjà venu'
    END AS type_visiteur,
    CASE WHEN ProductRelated <= 10 THEN '0-10'
         WHEN ProductRelated <= 30 THEN '11-30'
         WHEN ProductRelated <= 60 THEN '31-60'
         ELSE '61+' END AS tranche_pages,
    COUNT(*) AS nb_visites,
    COUNT(*) FILTER (WHERE Revenue) AS nb_visites_achat,
    ROUND(100.0 * COUNT(*) FILTER (WHERE Revenue) / COUNT(*), 1) AS taux_achat_pct
FROM read_parquet('s3://user-m-lin-ece/projet-ecommerce/silver/visites.parquet')
WHERE VisitorType IN ('New_Visitor', 'Returning_Visitor')
GROUP BY ALL
ORDER BY type_visiteur DESC, MIN(ProductRelated);

-- Afficher le tableau final.
SELECT * FROM gold;

-- Exporter le tableau final dans Gold sur S3.
COPY gold TO 's3://user-m-lin-ece/projet-ecommerce/gold/taux_achat_par_profil.parquet' (FORMAT PARQUET);

-- Relire le fichier Gold depuis S3 pour vérifier le résultat.
SELECT
    COUNT(*) AS lignes_gold,
    SUM(nb_visites) AS total_visites,
    SUM(nb_visites_achat) AS total_achats
FROM read_parquet('s3://user-m-lin-ece/projet-ecommerce/gold/taux_achat_par_profil.parquet');
