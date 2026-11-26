# Installation des dépendances nécessaires au rapport et à l'analyse
# Exécuter depuis R ou RStudio : source("installer_packages.R")
packages <- c(
  "readxl",
  "caret",
  "dplyr",
  "ggplot2",
  "pls",
  "glmnet",
  "knitr",
  "corrplot",
  "car",
  "lmtest",
  "sandwich",
  "rmarkdown"
)

manquants <- setdiff(packages, rownames(installed.packages()))
if (length(manquants) > 0) {
  install.packages(manquants, repos = "https://cloud.r-project.org")
}
