import csv
import sys

visites = 0
achats = 0

with open(sys.argv[1], encoding="utf-8", newline="") as fichier:
    for ligne in csv.DictReader(fichier):
        pages = int(ligne["ProductRelated"])
        if ligne["VisitorType"] == "New_Visitor" and 31 <= pages <= 60:
            visites += 1
            if ligne["Revenue"].upper() == "TRUE":
                achats += 1

print("Profil : Nouveau, 31-60 pages")
print("Visites :", visites)
print("Visites avec achat :", achats)
print(f"Taux d'achat : {100 * achats / visites:.1f} %")