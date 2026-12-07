SELECT
    VisitorType AS type_visiteur,
    COUNT(*) AS nb_visites,
    COUNT(*) FILTER (WHERE Revenue) AS visites_avec_achat
FROM read_csv_auto('s3://user-m-lin-ece/projet-ecommerce/bronze/online_shoppers_intention.csv')
GROUP BY VisitorType
ORDER BY nb_visites DESC;