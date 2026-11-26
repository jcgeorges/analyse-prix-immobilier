# 03_pcr_pls.R
# Projet : Analyse et modélisation des prix immobiliers (Washington, États-Unis)
# Section : PCR et PLS, validation, analyse des composantes et graphiques
# Source : rapport_analyse_immobiliere.Rmd (blocs R 41 à 80)
#
# IMPORTANT : script issu des blocs du rapport, conservés dans leur ordre.
# Exécuter depuis la racine du dépôt avec : source("scripts/03_pcr_pls.R")
# Les sections 02 à 04 dépendent des objets créés dans les précédentes.

# -------- Bloc R n°41 / source ligne 937 --------
set.seed(123)

pcr_fit <- train(
  x = X_train_sc,
  y = y_train,
  method = "pcr",
  trControl = ctrl,
  tuneLength = 25
)

pcr_fit

# -------- Bloc R n°42 / source ligne 954 --------
plot(pcr_fit)

# -------- Bloc R n°43 / source ligne 964 --------
pcr_fit$bestTune

# -------- Bloc R n°44 / source ligne 973 --------
pcr_fit$results

# -------- Bloc R n°45 / source ligne 991 --------
# Weights des composantes principales
pcr_weights <- pcr_fit$finalModel$loading.weights

pcr_weights

# -------- Bloc R n°46 / source ligne 1000 --------
pcr_weights <- pcr_fit$finalModel$loading.weights

if (is.null(pcr_weights)) {
  cat("Les weights PCR ne sont pas directement disponibles dans finalModel.")
} else {
  pcr_weights_mat <- as.matrix(pcr_weights)

  pcr_weights_df <- data.frame(
    Variable = rownames(pcr_weights_mat),
    Weight_Comp1 = pcr_weights_mat[,1]
  )

  pcr_weights_df <- pcr_weights_df[order(abs(pcr_weights_df$Weight_Comp1), decreasing = TRUE), ]

  head(pcr_weights_df, 15)
}

# -------- Bloc R n°47 / source ligne 1024 --------
# Loadings des composantes principales
pcr_loadings <- loadings(pcr_fit$finalModel)

pcr_loadings

# -------- Bloc R n°48 / source ligne 1033 --------
pcr_loadings_mat <- as.matrix(pcr_loadings)

pcr_loadings_df <- data.frame(
  Variable = rownames(pcr_loadings_mat),
  Loading_Comp1 = pcr_loadings_mat[,1]
)

pcr_loadings_df <- pcr_loadings_df[order(abs(pcr_loadings_df$Loading_Comp1), decreasing = TRUE), ]

head(pcr_loadings_df, 15)

# -------- Bloc R n°49 / source ligne 1063 --------
# Scores des observations dans l'espace des composantes
pcr_scores <- scores(pcr_fit$finalModel)

head(pcr_scores)

# -------- Bloc R n°50 / source ligne 1072 --------
pcr_scores_df <- data.frame(
  Comp1 = pcr_scores[,1],
  Comp2 = pcr_scores[,2]
)

ggplot(pcr_scores_df, aes(x = Comp1, y = Comp2)) +
  geom_point(alpha = 0.5) +
  theme_minimal() +
  labs(
    title = "Projection des observations sur les deux premières composantes PCR",
    x = "Composante 1",
    y = "Composante 2"
  )

# -------- Bloc R n°51 / source ligne 1098 --------
pcr_loadings_mat <- as.matrix(loadings(pcr_fit$finalModel))

cor_circle <- data.frame(
  Variable = rownames(pcr_loadings_mat),
  Comp1 = pcr_loadings_mat[,1],
  Comp2 = pcr_loadings_mat[,2]
)

library(ggplot2)

ggplot(cor_circle, aes(x = Comp1, y = Comp2, label = Variable)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey70") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey70") +
  annotate("path",
           x = cos(seq(0, 2*pi, length.out = 200)),
           y = sin(seq(0, 2*pi, length.out = 200)),
           color = "grey50") +
  geom_segment(aes(xend = 0, yend = 0), alpha = 0.6) +
  geom_text(size = 3, check_overlap = TRUE) +
  coord_equal() +
  theme_minimal() +
  labs(
    title = "Projection des variables sur les deux premières composantes",
    x = "Composante 1",
    y = "Composante 2"
  )

# -------- Bloc R n°52 / source ligne 1144 --------
pcr_pred <- predict(pcr_fit, newdata = X_test_sc)

pcr_rmse_test <- RMSE(pcr_pred, y_test)

pcr_rmse_test

# -------- Bloc R n°53 / source ligne 1161 --------
exp(pcr_rmse_test) - 1

# -------- Bloc R n°54 / source ligne 1185 --------
# RMSE sur le test
pcr_rmse_test <- RMSE(pcr_pred, y_test)

# RMSE validation croisée
pcr_rmse_cv <- min(pcr_fit$results$RMSE)

pcr_rmse_test
pcr_rmse_cv

# -------- Bloc R n°55 / source ligne 1196 --------
rmse_table <- data.frame(
  Modele = "PCR",
  RMSE_CV = pcr_rmse_cv,
  RMSE_Test = pcr_rmse_test
)

kable(rmse_table,
      digits = 3,
      caption = "Performance prédictive du modèle PCR")

# -------- Bloc R n°56 / source ligne 1236 --------
var_exp <- explvar(pcr_fit$finalModel)
head(var_exp)

# -------- Bloc R n°57 / source ligne 1245 --------
var_exp_cum <- cumsum(var_exp)

plot(var_exp_cum,
     type = "b",
     pch = 19,
     xlab = "Nombre de composantes",
     ylab = "Variance expliquée cumulée (%)",
     main = "Variance expliquée cumulée par les composantes PCR")

# -------- Bloc R n°58 / source ligne 1263 --------
pcr_ncomp <- pcr_fit$bestTune$ncomp

sum(var_exp[1:pcr_ncomp])
round(sum(var_exp[1:pcr_ncomp]),2)

# -------- Bloc R n°59 / source ligne 1284 --------
pcr_ncomp <- pcr_fit$bestTune$ncomp

pcr_coef <- coef(pcr_fit$finalModel, ncomp = pcr_ncomp)
pcr_coef <- drop(pcr_coef)   # transforme l'array en vecteur/matrice

pcr_coef_df <- data.frame(
  Variable = names(pcr_coef),
  Coefficient = as.numeric(pcr_coef)
)

pcr_coef_df <- pcr_coef_df[order(abs(pcr_coef_df$Coefficient), decreasing = TRUE), ]

head(pcr_coef_df,20)

# -------- Bloc R n°60 / source ligne 1303 --------
library(ggplot2)

top_pcr <- head(pcr_coef_df, 15)

ggplot(top_pcr, aes(x = reorder(Variable, abs(Coefficient)), y = Coefficient)) +
  geom_col() +
  coord_flip() +
  theme_minimal() +
  labs(
    title = "Principaux coefficients du modèle PCR",
    x = "",
    y = "Coefficient estimé"
  )

# -------- Bloc R n°61 / source ligne 1417 --------
set.seed(123)

pls_fit <- train(
  x = X_train_sc,
  y = y_train,
  method = "pls",
  trControl = ctrl,
  tuneLength = 25
)

pls_fit

# -------- Bloc R n°62 / source ligne 1434 --------
plot(pls_fit)

# -------- Bloc R n°63 / source ligne 1447 --------
pls_fit$bestTune

# -------- Bloc R n°64 / source ligne 1460 --------
pls_fit$results

# -------- Bloc R n°65 / source ligne 1481 --------
# Weights des composantes PLS
pls_weights <- pls_fit$finalModel$loading.weights

pls_weights

# -------- Bloc R n°66 / source ligne 1490 --------
pls_weights_mat <- as.matrix(pls_weights)

pls_weights_df <- data.frame(
  Variable = rownames(pls_weights_mat),
  Weight_Comp1 = pls_weights_mat[,1]
)

pls_weights_df <- pls_weights_df[order(abs(pls_weights_df$Weight_Comp1), decreasing = TRUE), ]

head(pls_weights_df, 15)

# -------- Bloc R n°67 / source ligne 1514 --------
# Loadings des composantes PLS
pls_loadings <- loadings(pls_fit$finalModel)

pls_loadings

# -------- Bloc R n°68 / source ligne 1522 --------
pls_loadings_mat <- as.matrix(pls_loadings)

pls_loadings_df <- data.frame(
  Variable = rownames(pls_loadings_mat),
  Loading_Comp1 = pls_loadings_mat[,1]
)

pls_loadings_df <- pls_loadings_df[order(abs(pls_loadings_df$Loading_Comp1), decreasing = TRUE), ]

head(pls_loadings_df, 15)

# -------- Bloc R n°69 / source ligne 1546 --------
# Scores des observations
pls_scores <- scores(pls_fit$finalModel)

head(pls_scores)

# -------- Bloc R n°70 / source ligne 1555 --------
pls_scores_df <- data.frame(
  Comp1 = pls_scores[,1],
  Comp2 = pls_scores[,2]
)

ggplot(pls_scores_df, aes(x = Comp1, y = Comp2)) +
  geom_point(alpha = 0.5) +
  theme_minimal() +
  labs(
    title = "Projection des observations sur les deux premières composantes PLS",
    x = "Composante 1",
    y = "Composante 2"
  )

# -------- Bloc R n°71 / source ligne 1589 --------
pls_loadings_mat <- as.matrix(loadings(pls_fit$finalModel))

pls_var_proj <- data.frame(
  Variable = rownames(pls_loadings_mat),
  Comp1 = pls_loadings_mat[,1],
  Comp2 = pls_loadings_mat[,2]
)

ggplot(pls_var_proj, aes(x = Comp1, y = Comp2, label = Variable)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey70") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey70") +
  geom_segment(aes(xend = 0, yend = 0), alpha = 0.6) +
  geom_text(size = 3, check_overlap = TRUE) +
  theme_minimal() +
  labs(
    title = "Projection des variables sur les deux premières composantes PLS",
    x = "Composante 1",
    y = "Composante 2"
  )

# -------- Bloc R n°72 / source ligne 1619 --------
var_exp_pls <- explvar(pls_fit$finalModel)

head(var_exp_pls)

# -------- Bloc R n°73 / source ligne 1627 --------
var_exp_pls_cum <- cumsum(var_exp_pls)

plot(var_exp_pls_cum,
     type = "b",
     pch = 19,
     xlab = "Nombre de composantes",
     ylab = "Variance expliquée cumulée (%)",
     main = "Variance expliquée cumulée par les composantes PLS")

# -------- Bloc R n°74 / source ligne 1638 --------
pls_ncomp <- pls_fit$bestTune$ncomp

sum(var_exp_pls[1:pls_ncomp])

# -------- Bloc R n°75 / source ligne 1651 --------
pls_pred <- predict(pls_fit, newdata = X_test_sc)

pls_rmse_test <- RMSE(pls_pred, y_test)

pls_rmse_test

# -------- Bloc R n°76 / source ligne 1671 --------
exp(pls_rmse_test) - 1

# -------- Bloc R n°77 / source ligne 1682 --------
pls_rmse_cv <- min(pls_fit$results$RMSE)

rmse_table_pls <- data.frame(
  Modele = "PLS",
  RMSE_CV = pls_rmse_cv,
  RMSE_Test = pls_rmse_test
)

rmse_table_pls

# -------- Bloc R n°78 / source ligne 1694 --------
rmse_table_all <- rbind(rmse_table, rmse_table_pls)

library(knitr)

kable(rmse_table_all,
      digits = 3,
      caption = "Comparaison des performances PCR vs PLS")

# -------- Bloc R n°79 / source ligne 1720 --------
pls_ncomp <- pls_fit$bestTune$ncomp

pls_coef <- coef(pls_fit$finalModel, ncomp = pls_ncomp)
pls_coef <- drop(pls_coef)

pls_coef_df <- data.frame(
  Variable = names(pls_coef),
  Coefficient = as.numeric(pls_coef)
)

pls_coef_df <- pls_coef_df[pls_coef_df$Variable != "(Intercept)", ]
pls_coef_df <- pls_coef_df[order(abs(pls_coef_df$Coefficient), decreasing = TRUE), ]

head(pls_coef_df, 20)

# -------- Bloc R n°80 / source ligne 1741 --------
library(ggplot2)

top_pls <- head(pls_coef_df, 15)

ggplot(top_pls, aes(x = reorder(Variable, abs(Coefficient)), y = Coefficient)) +
  geom_col() +
  coord_flip() +
  theme_minimal() +
  labs(
    title = "Principaux coefficients du modèle PLS",
    x = "",
    y = "Coefficient estimé"
  )

