-- Exécuter en entier dans Snowsight pour compter les chauffeurs avant la purge.
USE SECONDARY ROLES NONE;
USE ROLE TRANSFORMER;
USE WAREHOUSE NYC_TAXI_WH;

WITH reference AS (
  SELECT CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP())::DATE AS jour
),
comptage AS (
  SELECT
    COUNT(*) AS lignes_raw,
    COUNT(d.end_date) AS lignes_avec_date_de_fin,
    COUNT(DISTINCT CASE
      WHEN DATEADD(year, 5, d.end_date) < r.jour THEN d.driver_id
    END) AS chauffeurs_a_purger
  FROM NYC_TAXI.RAW.DRIVERS d
  CROSS JOIN reference r
)
SELECT CURRENT_ROLE() AS role_actif, r.jour AS date_de_reference,
       c.lignes_raw, c.lignes_avec_date_de_fin, c.chauffeurs_a_purger
FROM reference r
CROSS JOIN comptage c;
