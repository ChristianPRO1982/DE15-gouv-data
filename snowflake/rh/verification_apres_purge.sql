-- Exécuter avec TRANSFORMER dans la fenêtre Time Travel, puis après T_TABLES.
-- Avant de lancer le SELECT, remplacer les deux chaînes entre chevrons par
-- repere_avant_purge et date_de_reference du résultat de la purge initiale.
-- Conserver les guillemets simples et retirer les chevrons.
WITH chauffeurs_purges AS (
  SELECT DISTINCT driver_id
  FROM NYC_TAXI.RAW.DRIVERS AT (STATEMENT => '<repere_avant_purge>')
  WHERE DATEADD(year, 5, end_date) < '<date_de_reference>'::DATE
),
copies_courantes AS (
  SELECT 'RAW.DRIVERS' AS objet, driver_id FROM NYC_TAXI.RAW.DRIVERS
  UNION ALL
  SELECT 'RAW.DRIVER_SHIFTS', driver_id FROM NYC_TAXI.RAW.DRIVER_SHIFTS
  UNION ALL
  SELECT 'MARTS.DIM_DRIVER', driver_id FROM NYC_TAXI.MARTS.DIM_DRIVER
  UNION ALL
  SELECT 'MARTS.MART_DRIVER_MONTHLY', driver_id FROM NYC_TAXI.MARTS.MART_DRIVER_MONTHLY
)
SELECT CURRENT_ROLE() AS role_actif,
       (SELECT COUNT(*) FROM chauffeurs_purges) AS chauffeurs_dans_time_travel,
       COUNT(CASE WHEN c.objet = 'RAW.DRIVERS' THEN 1 END) AS raw_drivers_restants,
       COUNT(CASE WHEN c.objet = 'RAW.DRIVER_SHIFTS' THEN 1 END) AS raw_services_restants,
       COUNT(CASE WHEN c.objet = 'MARTS.DIM_DRIVER' THEN 1 END) AS dim_driver_restants,
       COUNT(CASE WHEN c.objet = 'MARTS.MART_DRIVER_MONTHLY' THEN 1 END) AS mensuels_restants
FROM chauffeurs_purges h
JOIN copies_courantes c ON c.driver_id = h.driver_id;
