# projet-bigdata-ecommerce-conversion-analysis
Projet ING4 à l’ECE — Analyse des parcours de navigation et du taux d’achat d’un site e-commerce avec SQL, DuckDB et S3

# Analyse du taux de conversion en e-commerce

## Auteurs
- ZHANG YANG Lucas
- LIN Mike

## Prérequis
Un compte Onyxia avec accès au stockage S3 et au service `vscode-pyspark` équipé de DuckDB.

## Jeu de données
Online Shoppers Purchasing Intention Dataset — UCI Machine Learning Repository.
Source : https://doi.org/10.24432/C5F88Q
Licence : CC BY 4.0.

## Problématique
Quels profils de visite présentent le taux d’achat le plus élevé sur le site ?
Nous définissons les profils selon deux critères : le nombre de pages produit consultées et le type de visiteur (nouveau ou déjà venu sur le site).
