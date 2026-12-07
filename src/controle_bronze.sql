-- Compter les visites et les achats pour chaque type de visiteur.
SELECT
    VisitorType AS type_visiteur,
    COUNT(*) AS nb_visites,
    COUNT(*) FILTER (WHERE Revenue) AS visites_avec_achat
FROM read_csv_auto('s3://user-m-lin-ece/projet-ecommerce/bronze/online_shoppers_intention.csv')
GROUP BY VisitorType
ORDER BY nb_visites DESC;

-- Vérifier les valeurs manquantes et repérer les nombres de pages négatifs.
SELECT
    COUNT(*) AS nb_visites,
    COUNT(*) FILTER (
        WHERE VisitorType IS NULL OR trim(VisitorType) = ''
    ) AS type_manquant,
    COUNT(*) FILTER (WHERE ProductRelated IS NULL) AS pages_manquantes,
    COUNT(*) FILTER (WHERE ProductRelated < 0) AS pages_negatives,
    COUNT(*) FILTER (WHERE Revenue IS NULL) AS achat_manquant
FROM read_csv_auto('s3://user-m-lin-ece/projet-ecommerce/bronze/online_shoppers_intention.csv');