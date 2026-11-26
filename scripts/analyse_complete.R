# Analyse et modélisation des prix immobiliers — exécution complète
# Exécuter depuis la racine du dépôt avec : Rscript scripts/analyse_complete.R
# Nécessite data.csv (à placer à la racine du dépôt) et les packages du projet.
# Les scripts sont ordonnés conformément aux blocs du rapport original.
# La génération de tous les graphiques en mode Rscript peut nécessiter un périphérique graphique :
# préférer RStudio / le R Markdown pour les visualisations interactives.

source("scripts/01_exploration_regressions.R", encoding="UTF-8")
source("scripts/02_preparation_modeles.R", encoding="UTF-8")
source("scripts/03_pcr_pls.R", encoding="UTF-8")
source("scripts/04_ridge_lasso_comparaison.R", encoding="UTF-8")
