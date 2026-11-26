# Vérification des données avant de lancer les modèles.
# À exécuter depuis la racine du projet : Rscript verifier_donnees.R
chemin <- "data.csv"
if (!file.exists(chemin)) stop("Fichier data.csv introuvable à la racine du projet")
immobilier <- read.csv(chemin, stringsAsFactors = FALSE)
colonnes <- c("date", "price", "bedrooms", "bathrooms", "sqft_living", "sqft_lot", "floors", "waterfront", "view", "condition", "sqft_above", "sqft_basement", "yr_built", "yr_renovated", "street", "city", "statezip", "country")
manquantes <- setdiff(colonnes, names(immobilier))
if (length(manquantes) > 0) stop(paste("Colonnes manquantes :", paste(manquantes, collapse = ", ")))
if (nrow(immobilier) != 4600L) warning("Le nombre de lignes diffère des 4600 attendues")
if (anyNA(immobilier)) warning("Certaines valeurs sont manquantes")
prix_nuls <- sum(immobilier$price == 0, na.rm = TRUE)
prix_positifs <- sum(immobilier$price > 0, na.rm = TRUE)
cat("Observations :", nrow(immobilier), "\n")
cat("Variables :", ncol(immobilier), "\n")
cat("Prix nuls :", prix_nuls, "\n")
cat("Prix positifs :", prix_positifs, "\n")
cat("Doublons exacts :", sum(duplicated(immobilier)), "\n")
cat("Contrôle des colonnes : OK\n")
