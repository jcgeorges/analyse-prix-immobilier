# 01_exploration_regressions.R
# Projet : Analyse et modélisation des prix immobiliers (Washington, États-Unis)
# Section : Analyse exploratoire, transformation du prix, MCO, diagnostics et écarts-types robustes
# Source : rapport_analyse_immobiliere.Rmd (blocs R 2 à 27)
#
# IMPORTANT : script issu des blocs du rapport, conservés dans leur ordre.
# Exécuter depuis la racine du dépôt avec : source("scripts/01_exploration_regressions.R")
# Les sections 02 à 04 dépendent des objets créés dans les précédentes.

# -------- Bloc R n°2 / source ligne 19 --------
# Packages nécessaires
library(readxl) 
library(caret)
library(dplyr)
library(ggplot2)
library(pls)
library(glmnet)
library(knitr)

# -------- Bloc R n°3 / source ligne 30 --------
data <- read.csv("data.csv")

data[c("waterfront","view","condition","city","country")] <- 
  lapply(data[c("waterfront","view","condition","city","country")], as.factor)

data_clean <- data[data$price > 0, ]

# -------- Bloc R n°4 / source ligne 39 --------
summary(data_clean$price)
dim(data_clean)

# -------- Bloc R n°5 / source ligne 200 --------
summary(data$price)
sd(data$price)

# -------- Bloc R n°6 / source ligne 230 --------
sum(data$price == 0) # il y a 49
# donnees sans les valeurs nulles dans price
data_clean <- data[data$price > 0, ]

# -------- Bloc R n°7 / source ligne 236 --------
# visualisation
library(ggplot2)

ggplot(data, aes(x = price)) +
  geom_histogram(bins = 50) +
  theme_minimal()

ggplot(data, aes(y = price)) +
  geom_boxplot() +
  theme_minimal()

# -------- Bloc R n°8 / source ligne 259 --------
# on prend le log des prix
data_clean$log_price <- log(data_clean$price)

ggplot(data_clean, aes(x = log_price)) +
  geom_histogram(bins = 50) +
  theme_minimal()

# -------- Bloc R n°9 / source ligne 290 --------
summary(data$sqft_living)
sd(data$sqft_living)
 
ggplot(data, aes(x = sqft_living)) +
   geom_histogram(bins = 50) +
   theme_minimal()
# relation entre log_price et sqft-living
ggplot(data, aes(x = sqft_living, y = log(price))) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm") +
  theme_minimal()
# calcul de correlation
cor(data_clean$sqft_living, data_clean$log_price)

# -------- Bloc R n°10 / source ligne 317 --------
summary(data_clean$bedrooms)
sd(data_clean$bedrooms)

cor(data_clean$bedrooms, data_clean$log_price)

# graphique
ggplot(data_clean, aes(x = bedrooms, y = log_price)) +
  geom_boxplot() +
  theme_minimal()

# -------- Bloc R n°11 / source ligne 344 --------
summary(data_clean$bathrooms)
sd(data_clean$bathrooms)
cor(data_clean$bathrooms, data_clean$log_price)
#graphique
ggplot(data_clean, aes(x = bathrooms, y = log_price)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm") +
  theme_minimal()

# -------- Bloc R n°12 / source ligne 368 --------
table(data_clean$waterfront)

ggplot(data_clean, aes(x = waterfront, y = log_price)) +
  geom_boxplot() +
  theme_minimal()

# -------- Bloc R n°13 / source ligne 376 --------
#On peut estimer l’écart moyen en log :
tapply(data_clean$log_price, data_clean$waterfront, mean)
# augmentation approximative en % du prix

diff_means <- diff(tapply(data_clean$log_price, data_clean$waterfront,mean)) 
exp(diff_means) - 1

# -------- Bloc R n°14 / source ligne 386 --------
library(corrplot)

# -------- Bloc R n°15 / source ligne 410 --------
data_corr_num <- data_clean[, c(
  "log_price",
  "sqft_living",
  "bedrooms",
  "bathrooms",
  "sqft_lot",
  "floors",
  "sqft_above",
  "sqft_basement",
  "yr_built",
  "yr_renovated"
)]

cor_matrix <- cor(data_corr_num, use = "complete.obs")
round(cor_matrix, 2)

# -------- Bloc R n°16 / source ligne 430 --------
corrplot(cor_matrix, method = "color", type = "upper", tl.cex = 0.7)

# -------- Bloc R n°17 / source ligne 486 --------

model1 <- lm(log_price ~ sqft_living, data = data_clean)
summary(model1)

# -------- Bloc R n°18 / source ligne 509 --------
model2 <- lm(log_price ~ sqft_living + bathrooms + bedrooms, data = data_clean) 
summary(model2)

# -------- Bloc R n°19 / source ligne 547 --------
model3 <- lm(log_price ~ sqft_living + bathrooms + bedrooms +
waterfront + floors + yr_built, data = data_clean) 
summary(model3)

# -------- Bloc R n°20 / source ligne 568 --------
model4 <- lm(log_price ~ sqft_living + bathrooms + bedrooms +
waterfront + floors + yr_built + view + condition, data = data_clean)

summary(model4)

# -------- Bloc R n°21 / source ligne 589 --------
model5 <- lm(log_price ~ sqft_living + bathrooms + bedrooms +
               waterfront + floors + yr_built + view + condition +
               factor(city),
             data = data_clean)
summary(model5)

# -------- Bloc R n°22 / source ligne 599 --------
library(car)

# -------- Bloc R n°23 / source ligne 615 --------
vif(model5)

# -------- Bloc R n°24 / source ligne 625 --------
library(lmtest)

# -------- Bloc R n°25 / source ligne 629 --------
bptest(model5) # il y a presence d'heteroscedasticite

# -------- Bloc R n°26 / source ligne 635 --------
library(sandwich) 
library(lmtest)

# -------- Bloc R n°27 / source ligne 640 --------
coeftest(model5, vcov = vcovHC(model5, type = "HC1"))

