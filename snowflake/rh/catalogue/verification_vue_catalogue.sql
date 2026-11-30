-- Exécuter en entier dans Snowsight pour vérifier la lecture métier.
USE SECONDARY ROLES NONE;
USE ROLE ANALYSTE;
USE WAREHOUSE NYC_TAXI_WH;

SELECT CURRENT_ROLE() AS role_actif,
       table_name,
       COUNT(*) AS nb_colonnes,
       COUNT(data_type) AS nb_types,
       COUNT(description_table) AS lignes_avec_description_table,
       COUNT(description_colonne) AS colonnes_decrites,
       COUNT(sensibilite) AS lignes_avec_sensibilite,
       COUNT(duree_conservation) AS lignes_avec_duree,
       COUNT(donnee_personnelle) AS colonnes_avec_tag_personnel
FROM NYC_TAXI.GOUVERNANCE.V_CATALOGUE
GROUP BY table_name
ORDER BY table_name;
