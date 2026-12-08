-- Exploration de la répartition des pages produit consultées 
-- Notre objectif est de choisir des tranches contenant assez de visites pour comparer les taux d'achat

-- 1. Répartition de ProductRelated
SELECT MIN(ProductRelated) AS minimum,
       QUANTILE_DISC(ProductRelated, 0.25) AS q1,
       MEDIAN(ProductRelated) AS mediane,
       QUANTILE_DISC(ProductRelated, 0.75) AS q3,
       MAX(ProductRelated) AS maximum
FROM read_csv_auto('online_shoppers_intention.csv');

-- 2. Nombre de visites par tranche et par type de visiteur
SELECT CASE WHEN ProductRelated <= 10 THEN '0-10'
            WHEN ProductRelated <= 30 THEN '11-30'
            WHEN ProductRelated <= 60 THEN '31-60'
            ELSE '61+' END AS tranche,
       VisitorType,
       COUNT(*) AS nb_visites
FROM read_csv_auto('online_shoppers_intention.csv')
GROUP BY ALL
ORDER BY tranche, VisitorType;

-- Tranches retenues : 0-10 (4173 visites), 11-30 (4251), 31-60 (2229), 61+ (1677)
-- Choix : bornes proches des quartiles, chaque tranche contient au moins 1600 visites.
-- Attention : seulement 64 nouveaux visiteurs dans la tranche 61+.