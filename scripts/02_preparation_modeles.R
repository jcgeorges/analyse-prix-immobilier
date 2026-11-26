# 02_preparation_modeles.R
# Projet : Analyse et modélisation des prix immobiliers (Washington, États-Unis)
# Section : Découpage train/test, matrice des variables, standardisation, validation croisée
# Source : rapport_analyse_immobiliere.Rmd (blocs R 28 à 40)
#
# IMPORTANT : script issu des blocs du rapport, conservés dans leur ordre.
# Exécuter depuis la racine du dépôt avec : source("scripts/02_preparation_modeles.R")
# Les sections 02 à 04 dépendent des objets créés dans les précédentes.

# -------- Bloc R n°28 / source ligne 656 --------
data_clean$log_price <- log(data_clean$price)

# 1) Séparation train / test
set.seed(123)
train_index <- createDataPartition(data_clean$log_price, p = 0.80, list = FALSE)

train_data <- data_clean[train_index, ]
test_data  <- data_clean[-train_index, ]

train_data$country <- NULL
test_data$country  <- NULL

cat("Train n =", nrow(train_data), "\n")
cat("Test n  =", nrow(test_data), "\n")

summary(train_data$log_price)
summary(test_data$log_price)
sd(train_data$log_price)
sd(test_data$log_price)

# -------- Bloc R n°29 / source ligne 693 --------
# 2) Formule de modélisation
form <- log_price ~ sqft_living + bedrooms + bathrooms + sqft_lot + floors +
  waterfront + view + condition + sqft_above + sqft_basement + yr_built + yr_renovated +
  city

# -------- Bloc R n°30 / source ligne 706 --------
# 3) Matrice de design
X_train <- model.matrix(form, data = train_data)[, -1, drop = FALSE]
y_train <- train_data$log_price

X_test  <- model.matrix(form, data = test_data)[, -1, drop = FALSE]
y_test  <- test_data$log_price

# -------- Bloc R n°31 / source ligne 719 --------
# 4) Standardisation estimée sur le train seulement
pp <- preProcess(X_train, method = c("center", "scale"))

# -------- Bloc R n°32 / source ligne 734 --------
X_train_sc <- predict(pp, X_train)
X_test_sc  <- predict(pp, X_test)

# -------- Bloc R n°33 / source ligne 741 --------
summary(as.vector(X_train_sc[,1]))
summary(as.vector(X_test_sc[,1]))

# -------- Bloc R n°34 / source ligne 749 --------
ggplot(train_data, aes(log_price)) +
  geom_histogram(bins=40, fill="steelblue", color="white") +
  labs(title="Distribution de log_price (train)")

ggplot(test_data, aes(log_price)) +
  geom_histogram(bins=40, fill="darkorange", color="white") +
  labs(title="Distribution de log_price (test)")

# -------- Bloc R n°35 / source ligne 784 --------
cor_vars <- train_data %>%
  select(sqft_living, sqft_above, sqft_basement, bedrooms, bathrooms)

cor(cor_vars)

# -------- Bloc R n°36 / source ligne 798 --------
dim(X_train)
dim(X_test)

# -------- Bloc R n°37 / source ligne 806 --------
sum(grepl("city", colnames(X_train)))

# -------- Bloc R n°38 / source ligne 816 --------
ols_test <- lm(log_price ~ ., data = train_data)
plot(ols_test$fitted.values, resid(ols_test))

# -------- Bloc R n°39 / source ligne 872 --------
ctrl <- trainControl(
  method = "repeatedcv",
  number = 10,
  repeats = 3
)

ctrl

# -------- Bloc R n°40 / source ligne 926 --------
X_train_sc <- predict(pp, X_train)
X_test_sc  <- predict(pp, X_test)

