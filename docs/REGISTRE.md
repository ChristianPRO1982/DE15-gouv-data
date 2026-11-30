# Registre du traitement — données du personnel

## État et méthode

**Partie 1 complétée le 3 novembre 2026**, à partir du contrat intégral, de `exemples/FICHE_JURIDIQUE.md`, de la lecture locale des deux CSV et des SQL fournis. Les données sont fictives ; les exemples ci-dessous sont des formats ou valeurs de démonstration inventées, jamais une copie d’une ligne chauffeur. Les CSV restent locaux et ignorés par Git.

**Partie 2 complétée le 30 novembre 2026** à partir des résultats et captures Snowsight. Elle documente les accès, la conservation, la qualité, l’audit et le [lignage observé du mart mensuel](lignage_mart_driver_monthly.png).

## Partie 1 — Inventaire des données personnelles (jour 1)

Une donnée décrivant l’activité d’un chauffeur identifiable reste personnelle même sans nom. `driver_id` est un identifiant indirect/pseudonyme, pas une anonymisation. Fondement : [RGPD art. 4(1) et 4(5)](https://www.cnil.fr/fr/reglement-europeen-protection-donnees/chapitre1), consulté le 3 novembre 2026.

### Taxonomie — extension autorisée le 6 novembre 2026

Le titulaire a autorisé l’ajout de `donnee_professionnelle` aux six valeurs du contrat pour couvrir les données professionnelles liées à un chauffeur identifiable. Cette adaptation est documentée ici sans modifier le contrat pédagogique. Les 18 affectations initiales et les 20 nouvelles affectations sont appliquées : le titulaire confirme le 6 novembre 2026 que tous les scripts passent et que le contrôle affiche 38 lignes, avec les compteurs de descriptions inchangés (5 tables et 28 colonnes). Le script `01_gouvernance.sql` met à jour le tag existant avec ALTER TAG, sans le recréer.

| Table | Colonnes classées `donnee_professionnelle` |
|---|---|
| RAW.DRIVERS | depot, hire_date, end_date |
| MARTS.DIM_DRIVER | depot, hire_date, end_date, is_active, tenure_years |
| RAW.DRIVER_SHIFTS | shift_date, depot, start_hour, hours_worked, trips_count, revenue_usd |
| MARTS.MART_DRIVER_MONTHLY | activity_month, depot, nb_shifts, hours_worked, trips_count, revenue_usd |

Les identifiants, noms et coordonnées conservent leurs catégories existantes. Les métadonnées techniques de fichier et de chargement restent hors du tag personnel, selon l’inventaire ci-dessous, mais sont supprimées avec la ligne. Le tag ne définit pas à lui seul les accès : au jour 2, prévoir les types texte, date, nombre et booléen et la compatibilité du dépôt avec le filtre de lignes. Les mesures d’activité doivent rester utilisables selon les besoins métier du contrat ; cette catégorie n’implique pas de les masquer toutes automatiquement.

### `drivers.csv` — 400 lignes, 10 colonnes

| Colonne | Exemple de format, non extrait | Nature dans ce contexte | Tag prévu | Usage et besoin à justifier |
|---|---|---|---|---|
| `driver_id` | `Dxxxx` | Identifiant indirect, clé de liaison | `identifiant_interne` | Tous rôles métier : compter et joindre ; pipeline : rattacher les services |
| `first_name` | prénom de démonstration | Identifiant direct avec le nom | `nom` | Paie : identifier ; responsable du dépôt : organiser le travail ; pipeline : construire `driver_name` |
| `last_name` | nom de démonstration | Identifiant direct avec le prénom | `nom` | Mêmes usages ; analyste sans accès en clair |
| `email` | `contact@domaine.example` | Identifiant direct | `email` | Paie : contact si nécessaire ; analyste et dépôt : aucun besoin établi |
| `phone` | numéro de démonstration | Identifiant direct | `telephone` | Paie et responsable du dépôt : contact opérationnel |
| `birth_date` | `AAAA-MM-JJ` | Identifiant indirect | `date_naissance` | Paie : justification RH à confirmer ; analyste : année seulement selon le contrat |
| `tlc_license_number` | format de licence TLC | Identifiant direct par rapprochement avec le registre public | `identifiant_officiel` | Paie/RH : identification professionnelle ; pipeline : contrôle d’unicité ; publicité de la licence ≠ libre accès dans l’entrepôt |
| `depot` | `Queens` | Donnée personnelle indirecte de rattachement dans cette table | `donnee_professionnelle` | Paie : affectation ; responsables : leur périmètre ; analyste : activité par dépôt ; filtre de lignes |
| `hire_date` | `AAAA-MM-JJ` | Donnée professionnelle indirecte | `donnee_professionnelle` | RH/paie : gestion du contrat ; pipeline : ancienneté et cohérence des dates ; nécessité pour les autres rôles à examiner |
| `end_date` | date ou champ vide | Donnée professionnelle indirecte | `donnee_professionnelle` | RH/paie : départ ; pipeline : statut et calcul de la purge ; vide = en poste |

### `driver_shifts.csv` — 25 951 lignes, 8 colonnes

| Colonne | Exemple de format, non extrait | Nature dans ce contexte | Tag prévu | Usage et besoin à justifier |
|---|---|---|---|---|
| `shift_id` | `Sxxxxxx` | Identifiant indirect d’un événement lié à une personne | `identifiant_interne` (aucune exception automatique de visibilité) | Pipeline : contrôle d’unicité et déduplication ; absent des MARTS fournis |
| `driver_id` | `Dxxxx` | Identifiant indirect du chauffeur | `identifiant_interne` | Pipeline : rattachement ; métier : compter/joindre sans nommer |
| `shift_date` | `AAAA-MM-JJ` | Activité professionnelle indirectement identifiante | `donnee_professionnelle` | Pipeline : mois d’activité ; paie et analyse : période de travail |
| `depot` | `Bronx` | Lieu de travail rattaché à une personne | `donnee_professionnelle` | Pipeline : regroupement ; responsables : périmètre ; analyse par dépôt |
| `start_hour` | heure entière | Horaire individuel, indirect | `donnee_professionnelle` | Organisation d’un service ; aucun usage dans les MARTS fournis, collecte à justifier |
| `hours_worked` | nombre décimal | Mesure individuelle de travail, indirecte | `donnee_professionnelle` | Paie, dépôt et analyste : volumes de travail, agrégés mensuellement |
| `trips_count` | entier | Mesure individuelle d’activité, indirecte | `donnee_professionnelle` | Dépôt et analyste : activité ; besoin paie à confirmer |
| `revenue_usd` | montant décimal | Mesure individuelle de recette, indirecte | `donnee_professionnelle` | Analyse et suivi métier ; besoin d’accès individuel à justifier |

Les heures, courses et recettes concernent un chauffeur dès lors qu’elles sont liées à `driver_id`. Les totaux mensuels par chauffeur restent personnels. Ces fichiers ne révèlent pas à première lecture de catégorie particulière de l’article 9 ; aucune telle donnée n’est nécessaire au brief.

### Colonnes techniques ajoutées au chargement

| Colonne RAW / STAGING | Nature | Usage et copies |
|---|---|---|
| `_source_file` / `source_file` | Métadonnée de fichier, pas un identifiant chauffeur par elle-même avec les noms génériques du kit ; fait partie de la ligne RH | Provenance et diagnostic du chargement ; RAW puis STAGING, pas MARTS |
| `_loaded_at` / `loaded_at` | Métadonnée de traitement, pas un identifiant chauffeur isolé ; trace associée à la ligne | Horodatage et déduplication ; RAW puis STAGING, pas MARTS |

Ne pas placer de nom de personne dans les noms de fichiers. Supprimer ces métadonnées avec la ligne chauffeur/service concernée. Les journaux techniques peuvent par ailleurs identifier les utilisateurs Snowflake ; ils ont une finalité et une durée à documenter séparément.

### Où cette donnée est-elle copiée ?

Tous les objets ci-dessous sont dans la base `NYC_TAXI`. Les vues STAGING ne constituent pas une copie matérialisée dans les scripts fournis. Les CSV locaux et le stage sont également dans le périmètre de conservation, même s’ils ne figurent pas dans le graphe SQL.

| Origine | RAW → STAGING | MARTS et transformation |
|---|---|---|
| `drivers.driver_id` | `RAW.DRIVERS.driver_id` → `STAGING.STG_RH__DRIVERS.driver_id` | `DIM_DRIVER.driver_id` ; jointure avec les services pour `MART_DRIVER_MONTHLY.driver_name` |
| `drivers.first_name`, `last_name` | Colonnes homonymes de RAW.DRIVERS puis STG_RH__DRIVERS | `DIM_DRIVER.first_name`, `last_name` ; concaténation prénom + espace + nom dans `MART_DRIVER_MONTHLY.driver_name` |
| `drivers.email` | `RAW.DRIVERS.email` → `STG_RH__DRIVERS.email` (espaces externes retirés, minuscules) | `DIM_DRIVER.email` |
| `drivers.phone` | `RAW.DRIVERS.phone` → `STG_RH__DRIVERS.phone` (espaces externes retirés, vide transformé en NULL) | `DIM_DRIVER.phone` |
| `drivers.birth_date` | Colonnes homonymes RAW et STAGING, date | `DIM_DRIVER.birth_date` ; année visible pour l’analyste à implémenter ultérieurement |
| `drivers.tlc_license_number` | Colonnes homonymes RAW et STAGING | `DIM_DRIVER.tlc_license_number` |
| `drivers.depot` | RAW puis STAGING (`INITCAP(TRIM(...))`) | `DIM_DRIVER.depot` ; le dépôt mensuel provient des services, pas de cette colonne |
| `drivers.hire_date` | Colonnes homonymes RAW et STAGING | `DIM_DRIVER.hire_date` et `tenure_years` (ancienneté calculée) |
| `drivers.end_date` | Colonnes homonymes RAW et STAGING | `DIM_DRIVER.end_date`, `is_active` (`end_date IS NULL`), `tenure_years` (date de fin ou date courante) |
| `driver_shifts.shift_id` | `RAW.DRIVER_SHIFTS.shift_id` → `STAGING.STG_RH__DRIVER_SHIFTS.shift_id` ; une ligne retenue par identifiant | Non conservé individuellement ; `nb_shifts` compte les services après déduplication |
| `driver_shifts.driver_id` | Colonnes homonymes RAW et STAGING | `MART_DRIVER_MONTHLY.driver_id` ; clé de jointure avec DIM_DRIVER |
| `driver_shifts.shift_date` | Colonnes homonymes RAW et STAGING | `MART_DRIVER_MONTHLY.activity_month`, premier jour du mois |
| `driver_shifts.depot` | RAW puis STAGING (`INITCAP(TRIM(...))`) | `MART_DRIVER_MONTHLY.depot`, regroupement par dépôt du service |
| `driver_shifts.start_hour` | Colonnes homonymes RAW et STAGING | Non repris dans les MARTS fournis |
| `driver_shifts.hours_worked` | Colonnes homonymes RAW et STAGING | `MART_DRIVER_MONTHLY.hours_worked`, somme mensuelle par chauffeur et dépôt, arrondie à une décimale |
| `driver_shifts.trips_count` | Colonnes homonymes RAW et STAGING | `MART_DRIVER_MONTHLY.trips_count`, somme mensuelle par chauffeur et dépôt |
| `driver_shifts.revenue_usd` | Colonnes homonymes RAW et STAGING | `MART_DRIVER_MONTHLY.revenue_usd`, somme mensuelle par chauffeur et dépôt, arrondie à deux décimales |
| Métadonnées des deux RAW | `_source_file` → `source_file`, `_loaded_at` → `loaded_at` dans la vue correspondante | Non reprises dans MARTS |

`MARTS.DIM_DEPOT` est un référentiel indépendant de trois garages (`depot`, `quartier`, `ouvert_en`, `nb_places`), sans chauffeur : aucune donnée personnelle dans ce référentiel. Le même nom de colonne `depot` est personnel dans une ligne chauffeur et non personnel dans ce référentiel.

```mermaid
flowchart LR
  D[drivers.csv local] --> S[Stage temporaire]
  H[driver_shifts.csv local] --> S
  S --> RD[RAW.DRIVERS]
  S --> RS[RAW.DRIVER_SHIFTS]
  RD --> VD[STAGING.STG_RH__DRIVERS]
  RS --> VS[STAGING.STG_RH__DRIVER_SHIFTS]
  VD --> DD[MARTS.DIM_DRIVER]
  DD --> MM[MARTS.MART_DRIVER_MONTHLY]
  VS --> MM
```

Sources du lignage : `snowflake/rh/chargement_rh_1_preparer.sql`, `chargement_rh_2_copier.sql`, les deux fichiers `staging/`, `marts/dim_driver.sql`, `marts/mart_driver_monthly.sql` et `marts/dim_depot.sql`. Vérifier plus tard le Lineage Snowsight et les dépendances réellement déployées.

### Constats de lecture locale — pas des résultats Snowflake

Comptages réalisés le 3 novembre 2026 avec le lecteur CSV Python, sans écrire ni modifier les données sources :

| Mesure brute | Résultat |
|---|---:|
| Chauffeurs / colonnes du CSV | 400 / 10 |
| Services / colonnes du CSV | 25 951 / 8 |
| Chauffeurs en poste (`end_date` vide) | 290 |
| Actifs sans téléphone après retrait des espaces | 12 |
| Lignes moins licences distinctes (mesure du modèle fourni) | 4 |
| E-mails ne contenant pas `@` | 7 |
| Dépôts chauffeur différents exactement de Bronx/Brooklyn/Queens | 9 |
| Services dont le chauffeur est absent de drivers.csv | 25 |
| Lignes de service en surplus par identifiant | 18 |
| Services de plus de 16 heures | 14 |

Le seuil téléphone serait **14,5** pour 290 actifs : 12 manques ne dépassent pas 5 %, mais restent à traiter. Les 25 services orphelins ne dépassent pas le seuil bloquant de 50. Ces constats décrivent les fichiers avant purge ; les mesures de qualité sur RAW pourront changer après purge ou nouveau chargement. La mesure de licences compte les occurrences en surplus, pas le nombre de groupes de licences dupliquées.

### Ce qui a surpris et décisions à reprendre

- La licence est publique mais identifie toujours une personne ; elle ne doit pas être rendue visible à tous par défaut.
- `driver_name`, `is_active`, `tenure_years` et les agrégats mensuels restent personnels. Le nom peut fuiter dans la table mensuelle même si DIM_DRIVER est protégée.
- `start_hour` n’alimente aucun MART fourni ; sa nécessité doit être justifiée. Les données des anciens chauffeurs ne devraient pas rester accessibles au même titre que celles des actifs sans justification.
- Les services et leurs mesures doivent être couverts par la purge ; supprimer seulement le chauffeur laisserait des données d’activité identifiables et créerait des orphelins supplémentaires. Ne pas supprimer les orphelins préexistants pour masquer une anomalie.

---

## Partie 2 — Fiche de registre (jour 3)

Le registre des activités de traitement décrit ce qu'une organisation fait des données personnelles qu'elle détient. Cette fiche en est une version réduite, limitée à ce qu'un Data Engineer peut renseigner et prouver. La trame complète est celle de la CNIL (lien dans les ressources).

Chaque réponse de la colonne de droite doit pouvoir être vérifiée dans l'entrepôt : indiquez la requête ou le fichier qui le prouve.

### Le traitement

| Rubrique | Réponse |
|---|---|
| Nom du traitement | Gestion du personnel chauffeur et suivi de l’activité taxi. |
| Finalité : à quoi servent ces données | Préparer la paie, permettre aux responsables de suivre et contacter les chauffeurs de leur dépôt, et analyser les services, heures, courses et recettes. |
| Personnes concernées | Chauffeurs en poste et anciens chauffeurs des dépôts du Bronx, de Brooklyn et de Queens. Le jeu du brief représente des personnes fictives. |
| Service responsable des données | Hudson Cab Europe est le responsable du traitement dans le scénario du brief. Les RH fournissent les données et l’équipe data exploite l’entrepôt. [Note de veille](VEILLE.md) |

### Les données

| Catégorie de données | Colonnes concernées | Tables où elles se trouvent |
|---|---|---|
| Identité et identifiants | Prénom, nom, date de naissance, licence TLC, `driver_id`, nom calculé `driver_name`. | `RAW.DRIVERS`, `MARTS.DIM_DRIVER` et, pour `driver_id` ou `driver_name`, `RAW.DRIVER_SHIFTS` et `MARTS.MART_DRIVER_MONTHLY`. Les vues STAGING exposent les colonnes de leurs sources. |
| Coordonnées | `email`, `phone`. | `RAW.DRIVERS`, `STAGING.STG_RH__DRIVERS`, `MARTS.DIM_DRIVER`. |
| Vie professionnelle | Dépôt, dates de contrat, statut et ancienneté, identifiant et horaires de service, heures, courses et recettes, période et mesures mensuelles. | Les deux tables RAW, leurs vues STAGING et les deux tables MARTS RH, selon l’[inventaire des copies](#où-cette-donnée-est-elle-copiée-). |

### Qui y accède

| Rôle | Ce qu'il voit | Pourquoi il en a besoin | Preuve (requête ou test) |
|---|---|---|---|
| `RH_PAIE` | Tous les dépôts et valeurs MARTS en clair. | Préparer la paie et identifier les chauffeurs. | [Tests d’accès](ACCES.md) |
| `RESP_DEPOT_QUEENS`, `RESP_DEPOT_BRONX` | Lignes de leur dépôt, avec prénom, nom et téléphone en clair. E-mail et licence masqués, date de naissance nulle. | Suivre et contacter les chauffeurs du dépôt. | [Tests d’accès](ACCES.md) et `04_acces_depot.sql`. |
| `ANALYSTE` | Tous les dépôts dans MARTS. Identité et coordonnées masquées, année de naissance conservée, `driver_id` disponible. | Analyser et joindre les données d’activité. | [Tests d’accès](ACCES.md) et `verification_vue_catalogue.sql`. |
| `TRANSFORMER` | Sources, vues et tables RH en clair pour le traitement. | Charger, purger, mesurer et reconstruire les données. | [Synthèse des tests](../snowflake/gouvernance/05_tests_acces_synthese.sql) et [graphe](graphe_taches_rh.png). |
| `GOUVERNANCE` | Métadonnées et règles de gouvernance. Les lectures des tables RH sont refusées. | Administrer les politiques, tags et correspondances. | [Tests d’accès](ACCES.md) |
| `ACCOUNTADMIN`, `SYSADMIN` | Zéro ligne dans les deux MARTS RH. La lecture héritée de RAW et STAGING masque les valeurs personnelles. | Administration et vérification des protections. | [Synthèse des tests](../snowflake/gouvernance/05_tests_acces_synthese.sql) |

### Combien de temps

| Règle | Comment elle est appliquée | Preuve |
|---|---|---|
| R1 : suppression 5 ans après la fin du contrat | Une transaction supprime les services et les copies MARTS avant les chauffeurs RAW. Les vues STAGING reflètent l’état courant des sources. | Le 30 novembre 2026, [purge_rh.sql](../snowflake/rh/purge_rh.sql) a supprimé 46 lignes de `RAW.DRIVERS` et 46 de `MARTS.DIM_DRIVER`. Aucun service ni mensuel ne correspondait à ces chauffeurs. [verification_apres_purge.sql](../snowflake/rh/verification_apres_purge.sql) a confirmé zéro ligne correspondante dans les quatre tables courantes, immédiatement après purge puis après reconstruction par `T_TABLES`. |
| R2 : pas de restauration au-delà de 1 jour | `DATA_RETENTION_TIME_IN_DAYS = 1` sur les quatre tables qui stockent des données chauffeur. | Le 30 novembre 2026, le contrôle dans [conservation_rh.sql](../snowflake/rh/conservation_rh.sql) a confirmé un jour sur les quatre tables. La requête historique a retrouvé les 46 chauffeurs purgés pendant cette fenêtre. |
| R3 : pas de fichier sur le stage | Le chargement utilise `PURGE = TRUE` pour retirer les CSV après copie. | Le 30 novembre 2026, `LIST @NYC_TAXI.RAW.RH_STAGE` a renvoyé zéro ligne. [conservation_rh.sql](../snowflake/rh/conservation_rh.sql) |

Après la purge, les rôles habilités peuvent accéder aux données historiques via **Time Travel** pendant un jour. Pour ces tables permanentes, Snowflake conserve ensuite les données historiques pendant **sept jours de Fail-safe** pour une récupération exceptionnelle par Snowflake. Le cycle nominal est de **huit jours** après la purge. Une requête Time Travel encore en cours peut retarder le passage en Fail-safe. Ce délai décrit le cycle Snowflake des tables concernées. Les éventuels clones, exports et fichiers locaux suivent leur propre cycle. [Time Travel](https://docs.snowflake.com/en/user-guide/data-time-travel) · [Fail-safe](https://docs.snowflake.com/en/user-guide/data-failsafe)

### Comment on le contrôle

La [capture du lignage de `MART_DRIVER_MONTHLY`](lignage_mart_driver_monthly.png) montre ses deux entrées directes dans Snowsight, `MARTS.DIM_DRIVER` et `STAGING.STG_RH__DRIVER_SHIFTS`. Le mart associe le nom issu de la dimension aux mesures d’activité calculées à partir des services.

| Question | Réponse | Preuve |
|---|---|---|
| Peut-on dire qui a lu ces données la semaine dernière ? | L’audit relie les `SELECT` sur `DIM_DRIVER` au compte utilisateur et au rôle primaire sur sept jours. L’historique enregistre aussi les requêtes qui renvoient zéro ligne sous la politique d’accès. Les résultats nominatifs servent à l’audit interne. | Le 30 novembre 2026, [`06_audit.sql`](../snowflake/gouvernance/06_audit.sql) a renvoyé 23 requêtes sur sept rôles. La [capture publique](audit_dim_driver.png) montre les 38 requêtes agrégées sur sept rôles au moment du second relevé. |
| Sait-on quand une donnée est fausse ? | Trois contrôles mesurent les anomalies sur RAW. `T_QUALITE` enregistre tous les résultats et arrête la reconstruction si `service_rattache` dépasse le seuil. L’essai à 24 a conservé l’alerte de 25 services orphelins puis bloqué `T_TABLES`. | [Journal qualité](qualite_resultats.png), [scripts de contrôle](../snowflake/rh/controles/) et [historique du graphe](../snowflake/rh/verification_taches_rh.sql). |
| Que se passe-t-il si le rôle des outils est compromis ? | `TRANSFORMER` peut lire en clair et modifier les tables qu’il possède. Ce rôle doit être réservé aux opérations de chargement et de transformation ainsi qu’aux essais habilités. | [Droits d’installation](../snowflake/00_installation.sql) et [tests d’accès](../snowflake/gouvernance/05_tests_acces_synthese.sql). |

| Règle | Énoncé | Seuil | Gravité | Mesure manuelle après purge |
|---|---|---:|---|---|
| `licence_unique` | Une licence TLC appartient à un seul chauffeur. Le calcul fourni compte les lignes au-delà du nombre de licences distinctes non nulles. | 0 | Avertissement | 4, seuil dépassé. |
| `service_rattache` | Chaque service a un chauffeur connu dans `RAW.DRIVERS`. | 50 | Bloquant au-delà du seuil | 25, seuil respecté. |
| `telephone_renseigne` | Chaque chauffeur en poste a un téléphone renseigné. Les valeurs nulles, vides ou composées d’espaces comptent comme anomalies. | 5 % de l’effectif en poste, convertis en nombre au moment de la mesure | Avertissement | 12 anomalies sur 290 chauffeurs en poste, seuil de 14,50 respecté. |

### Limites connues

Le délai de conservation de cinq ans suit le contrat pédagogique. Les durées applicables à chaque finalité restent à arbitrer avec le DPO ou le conseil juridique. Les mesures de qualité couvrent trois règles du contrat. L’audit fourni porte sur les requêtes `SELECT` ciblant `DIM_DRIVER` sur sept jours.

Le chargement actuel ajoute des lignes dans RAW. Un fichier complet peut réintroduire des chauffeurs expirés ou plusieurs versions du même identifiant. Avant une remise en service de ce type d’import, charger les deux fichiers dans des tables de réception, contrôler l’unicité de `driver_id`, écarter ensemble les chauffeurs expirés et leurs services, puis publier les deux sources validées avant reconstruction. Ce flux reste à implémenter.
