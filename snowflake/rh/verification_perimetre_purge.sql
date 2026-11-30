-- Requête de lecture seule. Utiliser TRANSFORMER et NYC_TAXI_WH.
WITH reference AS (
  SELECT CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP())::DATE AS jour
),
candidats AS (
  SELECT DISTINCT d.driver_id
  FROM NYC_TAXI.RAW.DRIVERS d
  CROSS JOIN reference r
  WHERE DATEADD(year, 5, d.end_date) < r.jour
)
SELECT CURRENT_ROLE() AS role_actif, r.jour AS date_de_reference,
       (SELECT COUNT(*) FROM candidats) AS chauffeurs_a_purger,
       (SELECT COUNT(*) FROM NYC_TAXI.RAW.DRIVER_SHIFTS s
        JOIN candidats c ON s.driver_id = c.driver_id) AS services_a_purger,
       (SELECT COUNT(*) FROM NYC_TAXI.MARTS.DIM_DRIVER d
        JOIN candidats c ON d.driver_id = c.driver_id) AS dimensions_a_purger,
       (SELECT COUNT(*) FROM NYC_TAXI.MARTS.MART_DRIVER_MONTHLY m
        JOIN candidats c ON m.driver_id = c.driver_id) AS mensuels_a_purger
FROM reference r;
