# 04_ridge_lasso_comparaison.R
# Projet : Analyse et modélisation des prix immobiliers (Washington, États-Unis)
# Section : Ridge, Lasso, choix des pénalités et comparaison finale
# Source : rapport_analyse_immobiliere.Rmd (blocs R 81 à 95)
#
# IMPORTANT : script issu des blocs du rapport, conservés dans leur ordre.
# Exécuter depuis la racine du dépôt avec : source("scripts/04_ridge_lasso_comparaison.R")
# Les sections 02 à 04 dépendent des objets créés dans les précédentes.

# -------- Bloc R n°81 / source ligne 1859 --------
set.seed(123)

ridge_fit <- train(
  x = X_train_sc,
  y = y_train,
  method = "glmnet",
  trControl = ctrl,
  tuneGrid = expand.grid(
    alpha = 0,
    lambda = 10^seq(-4,2,length=50)
  )
)

ridge_fit

# -------- Bloc R n°82 / source ligne 1879 --------
plot(ridge_fit)

# -------- Bloc R n°83 / source ligne 1885 --------
set.seed(123)

lasso_fit <- train(
  x = X_train_sc,
  y = y_train,
  method = "glmnet",
  trControl = ctrl,
  tuneGrid = expand.grid(
    alpha = 1,
    lambda = 10^seq(-4,2,length=50)
  )
)

lasso_fit

# -------- Bloc R n°84 / source ligne 1904 --------
plot(lasso_fit)

# -------- Bloc R n°85 / source ligne 1920 --------
ridge_coef <- coef(ridge_fit$finalModel, s = ridge_fit$bestTune$lambda)

ridge_coef_df <- data.frame(
  Variable = rownames(ridge_coef),
  Coefficient = as.numeric(ridge_coef)
)

ridge_coef_df <- ridge_coef_df[order(abs(ridge_coef_df$Coefficient), decreasing = TRUE), ]

head(ridge_coef_df, 20)

# -------- Bloc R n°86 / source ligne 1937 --------
lasso_coef <- coef(lasso_fit$finalModel, s = lasso_fit$bestTune$lambda)

lasso_coef_df <- data.frame(
  Variable = rownames(lasso_coef),
  Coefficient = as.numeric(lasso_coef)
)

lasso_coef_df <- lasso_coef_df[order(abs(lasso_coef_df$Coefficient), decreasing = TRUE), ]

head(lasso_coef_df, 20)

# -------- Bloc R n°87 / source ligne 1953 --------
lasso_selected <- lasso_coef_df[lasso_coef_df$Coefficient != 0, ]

lasso_selected

# -------- Bloc R n°88 / source ligne 1961 --------
nrow(lasso_selected)

# -------- Bloc R n°89 / source ligne 1981 --------
ridge_pred <- predict(ridge_fit, newdata = X_test_sc)
lasso_pred <- predict(lasso_fit, newdata = X_test_sc)

ridge_rmse_test <- RMSE(ridge_pred, y_test)
lasso_rmse_test <- RMSE(lasso_pred, y_test)

ridge_rmse_test
lasso_rmse_test

# -------- Bloc R n°90 / source ligne 2001 --------
exp(ridge_rmse_test) - 1
exp(lasso_rmse_test) - 1

# -------- Bloc R n°91 / source ligne 2010 --------
lasso_coef <- coef(lasso_fit$finalModel, s = lasso_fit$bestTune$lambda)

lasso_coef

# -------- Bloc R n°92 / source ligne 2018 --------
sum(lasso_coef != 0)

# -------- Bloc R n°93 / source ligne 2026 --------
rmse_table_ridge_lasso <- data.frame(
  Modele = c("Ridge","Lasso"),
  RMSE_CV = c(
    min(ridge_fit$results$RMSE),
    min(lasso_fit$results$RMSE)
  ),
  RMSE_Test = c(
    ridge_rmse_test,
    lasso_rmse_test
  )
)

rmse_table_all <- rbind(rmse_table_all, rmse_table_ridge_lasso)

kable(rmse_table_all,
      digits = 3,
      caption = "Comparaison des performances des modèles")

# -------- Bloc R n°94 / source ligne 2108 --------
# nombre de variables initiales
p_total <- ncol(X_train)

# nombre de composantes
pcr_dim <- pcr_fit$bestTune$ncomp
pls_dim <- pls_fit$bestTune$ncomp

# nombre de variables sélectionnées par le Lasso
lasso_coef <- coef(lasso_fit$finalModel, s = lasso_fit$bestTune$lambda)
lasso_dim <- sum(lasso_coef != 0) - 1   # on retire l'intercept

# Ridge garde toutes les variables
ridge_dim <- p_total

# tableau final
model_comparison <- data.frame(
  Modele = c("PCR","PLS","Ridge","Lasso"),
  RMSE_CV = c(
    pcr_rmse_cv,
    pls_rmse_cv,
    min(ridge_fit$results$RMSE),
    min(lasso_fit$results$RMSE)
  ),
  RMSE_Test = c(
    pcr_rmse_test,
    pls_rmse_test,
    ridge_rmse_test,
    lasso_rmse_test
  ),
  Dimension_modele = c(
    pcr_dim,
    pls_dim,
    ridge_dim,
    lasso_dim
  )
)

kable(model_comparison,
      digits = 3,
      caption = "Comparaison synthétique des modèles")

# -------- Bloc R n°95 / source ligne 2216 --------
exp(lasso_rmse_test) - 1

