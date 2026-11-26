# Analyse et modélisation des prix immobiliers aux États-Unis

**Projet universitaire — Data Mining et économétrie**  
**Auteurs du rapport : Mehdi Khamassi et Jean Constantin**  
**Date indiquée dans le rapport : 6 mars 2026**

## Présentation

Cette étude analyse les déterminants du prix de vente de logements dans l'État de Washington (États-Unis), à partir d'un jeu de données de **4 600 transactions et 18 variables**. Le rapport s'intéresse aux caractéristiques structurelles (surface, chambres, salles de bains), qualitatives (état, vue) et géographiques (ville, proximité de l'eau).

La démarche combine **analyse exploratoire, économétrie et comparaison prédictive** : modèles linéaires par moindres carrés ordinaires (MCO / OLS), régression sur composantes principales (PCR), moindres carrés partiels (PLS), Ridge et Lasso.

## Méthodologie

1. Exploration statistique des prix et des caractéristiques immobilières.
2. Exclusion des observations dont le prix est nul (49 prix nuls signalés dans le rapport), puis transformation `log(price)`.
3. Régressions linéaires simples et multiples, introduction des effets de ville et diagnostics (VIF, Breusch-Pagan, erreurs standards robustes).
4. Partition entraînement/test **80/20**, encodage des variables catégorielles et standardisation estimée sur les données d'entraînement.
5. Sélection des hyperparamètres par **validation croisée répétée** (10 plis, 3 répétitions) pour les modèles PCR, PLS, Ridge et Lasso.
6. Évaluation comparative à l'aide de la **RMSE sur le logarithme du prix**.

**Attention :** le rapport conclut que Lasso donne les meilleures performances sur le jeu étudié. La reproductibilité de cette conclusion reste à vérifier en exécutant les modèles dans R avec le fichier de données maintenant disponible. Le chiffre `exp(RMSE)-1` n'est pas à interpréter comme une erreur moyenne absolue en pourcentage.

## Organisation du dépôt

```text
.
├── README.md
├── data.csv                        # Données originales : 4 600 × 18
├── verifier_donnees.R              # Contrôle rapide avant l’analyse
├── rapport_analyse_immobiliere.Rmd   # Rapport original avec blocs de code R
├── scripts/
│   ├── analyse_complete.R           # Lance les sections dans l'ordre
│   ├── 01_exploration_regressions.R
│   ├── 02_preparation_modeles.R
│   ├── 03_pcr_pls.R
│   └── 04_ridge_lasso_comparaison.R
├── installer_packages.R
├── data/README.md                  # Notes sur les données
└── .gitignore
```

## Prérequis

- R et, de préférence, RStudio ;
- le fichier **`data.csv`**, déjà présent à la racine du projet ;
- les packages R énumérés dans `installer_packages.R` ;
- pour produire le PDF du rapport avec R Markdown : une distribution LaTeX opérationnelle.

Le fichier `data.csv` a été fourni séparément avec le rapport et intégré à cette archive. Contrôles effectués : **4 600 lignes, 18 colonnes, 49 prix nuls, aucune valeur manquante, aucun doublon de ligne complète**. Les 49 observations dont le prix vaut zéro sont exclues du jeu `data_clean` avant la transformation `log(price)`, ce qui laisse **4 551 lignes**.

**Avant de rendre le dépôt public :** vérifier la provenance exacte, la licence et les conditions de redistribution du CSV ; le rapport mentionne Kaggle sans lien de licence vérifié. Si nécessaire, retirer `data.csv` du dépôt et fournir une procédure de téléchargement.

## Installation

Dans RStudio, ouvrir le dossier du dépôt et exécuter :

```r
source("installer_packages.R")
```

## Vérifier les données

```bash
Rscript verifier_donnees.R
```

Cette commande valide les colonnes attendues, les valeurs de prix et les dimensions du jeu avant l’exécution des modèles.

## Exécuter les analyses

Pour exécuter les scripts dans l'ordre depuis RStudio :

```r
source("scripts/analyse_complete.R", encoding = "UTF-8")
```

Ou, dans un terminal ouvert **à la racine du dépôt** :

```bash
Rscript scripts/analyse_complete.R
```

Pour conserver également la présentation narrative du rapport :

```r
rmarkdown::render("rapport_analyse_immobiliere.Rmd", output_format = "html_document")
```

Le rapport original est configuré pour produire un PDF par défaut. Le rendu HTML ci-dessus est proposé pour permettre une compilation sans LaTeX.

**Note :** les scripts sont des extractions de tous les blocs R du rapport et utilisent des objets créés au fil de l'exécution. Ils n'ont pas été réécrits comme une bibliothèque indépendante. Le pipeline complet nécessite notamment `data.csv` ; certaines opérations de visualisation et d'estimation peuvent demander des ajustements selon les versions des packages et les modalités présentes dans l'échantillon.

## Résultats attendus

- Statistiques et visualisations de la distribution des prix ;
- Comparaison des modèles linéaires et diagnostics économétriques ;
- Analyse des composantes PCR et PLS ;
- Coefficients et prédictions des modèles Ridge et Lasso ;
- Tableau final comparant RMSE en validation croisée et sur le test, ainsi que la dimension des modèles.

Les graphiques et tableaux sont générés par les scripts/R Markdown. Les propriétés structurelles du CSV ont été vérifiées avec Python/pandas ; **les modèles R et le rendu complet du rapport n’ont pas été exécutés dans cet environnement**, car R n’y est pas installé. Tester l’exécution sur RStudio avant publication des performances.

## Source et attribution

Le rapport universitaire fourni est intitulé **« Rapport Dataming Econometrie »** et mentionne **Mehdi Khamassi et Jean Constantin** comme auteurs. Les scripts sont extraits des blocs R de ce même document.

## Rapports et résultats

L'étude complète est disponible sous plusieurs formats :

- [Rapport PDF](rapport_analyse_immobiliere.pdf)
- [Rapport HTML](rapport_analyse_immobiliere.html)
- [Code source R Markdown](rapport_analyse_immobiliere.Rmd)

Les rapports présentent l'analyse exploratoire, les modèles
économétriques, les diagnostics statistiques et la comparaison
des méthodes PCR, PLS, Ridge et Lasso.

Pour reproduire les expériences, consulter les instructions
d'installation et d'exécution du projet.