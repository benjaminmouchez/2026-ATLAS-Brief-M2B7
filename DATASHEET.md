# Datasheet for Dataset – COMPAS Récidive (Brief M2B7, scénario D)

## 1. Motivation

- **Objectif :** construire un data mart auditable pour un outil d'aide à la décision sur l'aménagement de peine sous surveillance électronique, et mesurer les biais avant tout usage.
- **Question posée :** le score de risque, ou un modèle entraîné sur ces données, traite-t-il de façon équitable les personnes selon leur origine, leur sexe et leur âge ?
- **Source :** jeu de données public « ProPublica COMPAS Recidivism » (`compas-scores-two-years`), publié par ProPublica en 2016 pour l'enquête *Machine Bias*.
- **Réalisé par :** Benjamin Mouchez, dans le cadre de la formation IA-TOS (Module 2).

## 2. Composition

- **Fichier brut :** `data/compas_raw.csv`, 7 214 lignes et 53 colonnes. Une ligne correspond à une évaluation COMPAS d'une personne. Aucun doublon de ligne ou d'identifiant.
- **Fichier assaini :** `data/donnees_assainies.parquet`, 7 033 lignes et 13 colonnes.
- **Colonnes conservées :**
  - identifiant : `id` ;
  - attributs sensibles : `sex`, `race`, `age` ;
  - accusation : `c_charge_degree` (F = crime, M = délit), `c_charge_desc` ;
  - antécédents : `priors_count`, `juv_fel_count`, `juv_misd_count`, `juv_other_count` ;
  - délai : `days_b_screening_arrest` ;
  - cible : `two_year_recid` (récidive dans les 2 ans) ;
  - score existant : `decile_score` (COMPAS, de 1 à 10).
- **Répartition après nettoyage :**
  - origine : 50,7 % afro-américains, 34,5 % caucasiens, 8,9 % hispaniques, 5,3 % autres, 0,5 % asiatiques, 0,2 % amérindiens ;
  - sexe : 80,4 % d'hommes, 19,6 % de femmes ;
  - âge : de 19 à 96 ans, âge médian de 32 ans ;
  - accusations : 4 531 crimes et 2 502 délits.
- **Cible :** 44,3 % de récidive à 2 ans. Le déséquilibre annoncé dans le brief (moins de 15 %) n'est pas observé sur ce fichier.
- **Données personnelles :** le fichier brut contient des noms, prénoms, dates de naissance et numéros de dossiers. Ces colonnes ne sont pas reprises dans le Parquet ni dans la base.
- **Groupes peu représentés :** les groupes asiatique (32 lignes brutes) et amérindien (18 lignes) sont trop petits pour en tirer des conclusions fiables.

## 3. Collecte

- **Origine :** évaluations COMPAS réalisées entre le 1er janvier 2013 et le 31 décembre 2014 dans le comté de Broward (Floride, États-Unis), croisées par ProPublica avec les casiers judiciaires publics.
- **Cible :** `two_year_recid` indique une nouvelle **arrestation** enregistrée dans les deux ans, pas une condamnation. Elle dépend donc aussi des pratiques policières, ce qui peut déjà contenir un biais.
- **Origine ethnique :** catégorie administrative américaine, sans lien avec les catégories utilisées en France.
- **Contexte :** les données ne sont pas françaises. Elles ne représentent pas la population judiciaire française.

## 4. Prétraitements

Tout le pipeline est dans `projet.ipynb` et peut être relancé.

1. **Audit des valeurs manquantes** avec `missingno` : matrice, barres et heatmap. Les manques viennent surtout des colonnes de récidive, remplies seulement en cas de récidive. `violent_recid` est entièrement vide.
2. **Sélection** de 13 colonnes et suppression des doublons.
3. **Catégories manquantes** : 29 libellés d'accusation vides remplacés par `INCONNU`.
4. **Imputation KNN** (5 voisins) sur les variables numériques normalisées, pour les 307 valeurs manquantes de `days_b_screening_arrest`. L'imputateur est ajusté sur la partie entraînement uniquement, pour éviter les fuites. Pas d'imputation par la moyenne.
5. **Isolation Forest** (`contamination="auto"`) : distribution du score analysée, seuil sur les 5 % les plus bas. 181 dossiers sont retirés : ils sont à la fois atypiques et ont plus de 30 jours d'écart entre arrestation et évaluation, comme dans le filtre de ProPublica.
6. **Variables proxies** : corrélations entre attributs sensibles et variables autorisées. `priors_count` et `age` sont les plus liés à l'origine afro-américaine (corrélations de 0,19 et −0,18).
7. **Export** en Parquet Snappy, environ 27 fois plus léger que le CSV.
8. **Ingestion** dans PostgreSQL (`iatos_risque_penale_M2B7`) en schéma en étoile : `dim_personne`, `dim_infraction`, `dim_antecedents` et `fct_evaluations`. La structure est exportée dans `schema_ddl.sql`.

## 5. Usages recommandés

**Usages adaptés :**
- formation et pédagogie sur les biais algorithmiques ;
- audit d'équité et test de méthodes de réduction des biais ;
- démonstration d'un pipeline de données auditable.

**Usages déconseillés ou interdits :**
- toute décision réelle sur une personne, notamment pour accorder ou refuser un aménagement de peine ;
- toute utilisation de `race` ou `sex` comme variable de décision ;
- toute généralisation à la population française.

## 6. Distribution

- **Licence :** données publiques ProPublica, à citer en cas de réutilisation.
- **Diffusion :** le dépôt Git ne doit pas contenir les mots de passe de `docker-compose.yml`. Le CSV brut contient des noms ; il vaut mieux ne publier que le Parquet assaini.
- **Accès à la base :** PostgreSQL local par Docker, port 5433, mot de passe demandé dans le notebook avec `getpass`.

## 7. Maintenance

- **Responsable :** Benjamin Mouchez.
- **Mise à jour :** jeu de données figé (2013-2014). Pas de mise à jour prévue.
- **Reproductibilité :** environnement géré avec `uv` (`pyproject.toml` et `uv.lock`), `random_state=42` partout. La cellule d'ingestion vide les tables avant de les remplir, et peut donc être relancée.
- **Signalement :** toute erreur ou nouveau biais trouvé doit être ajouté à cette fiche et au notebook.

## 8. Analyse d'impact éthique (AI Act)

- **Classification :** un outil d'aide à la décision judiciaire est un **système d'IA à haut risque** (AI Act, annexe III, domaine « administration de la justice »). Il demande des données de qualité et documentées, une traçabilité, un contrôle humain et une gestion des risques.

**Biais du score COMPAS existant** (seuil de risque : score ≥ 5) :
- parmi les personnes qui **n'ont pas récidivé**, 44,8 % des Afro-Américains sont classés à risque, contre 23,5 % des Caucasiens ;
- DIR Afro-Américains / Caucasiens de **1,69**, hors de la zone [0,80 ; 1,25] ;
- les moins de 25 ans ont aussi plus de faux positifs (54 % contre 33 % chez les 25-45 ans) ;
- les jeunes hommes afro-américains non récidivistes sont les plus touchés : 58,6 % classés à risque.

**Biais d'un modèle Random Forest entraîné sur les données :**
- avec `sex` et `race`, le DIR est de 1,98 pour l'origine et de 2,07 pour le sexe ;
- **sans** `sex` ni `race` (« Fairness through Unawareness »), il reste de 1,73 et 1,55, toujours en alerte ;
- le biais passe par les variables proxies, surtout `priors_count` et `age`. Supprimer les colonnes sensibles ne suffit donc pas.

**Mesures recommandées :**
- ne pas utiliser ce jeu de données pour décider de cas réels ;
- garder `race` et `sex` uniquement pour l'audit, jamais pour la prédiction ;
- tester des méthodes de réduction des biais, par exemple `ThresholdOptimizer` ou `ExponentiatedGradient` de `fairlearn` ;
- suivre en priorité l'égalité des taux de faux positifs entre groupes ;
- garder un contrôle humain sur chaque décision et informer les personnes concernées.

> Remarque : le brief associe les faux positifs à « Equal Opportunity ». En réalité, Equal Opportunity compare les taux de vrais positifs. L'écart de faux positifs a donc été mesuré en plus, sous le nom `Delta_FPR`.
