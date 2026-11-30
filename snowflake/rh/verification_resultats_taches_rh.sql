-- Exécuter en entier après la fin de l’essai, avant le lancement suivant.
USE SECONDARY ROLES NONE;
USE ROLE TRANSFORMER;
USE WAREHOUSE NYC_TAXI_WH;

WITH volumes AS (
  SELECT
    (SELECT COUNT(*) FROM NYC_TAXI.RAW.DRIVERS) AS chauffeurs_raw,
    (SELECT COUNT(*) FROM NYC_TAXI.RAW.DRIVER_SHIFTS) AS services_raw,
    (SELECT COUNT(*) FROM NYC_TAXI.MARTS.DIM_DRIVER) AS chauffeurs_marts,
    (SELECT COUNT(*) FROM NYC_TAXI.MARTS.MART_DRIVER_MONTHLY) AS lignes_mensuelles
)
SELECT CURRENT_ROLE() AS role_actif,
       q.mesure_le AS mesure_utc, q.regle, q.nb_anomalies, q.seuil, q.statut,
       v.chauffeurs_raw, v.services_raw, v.chauffeurs_marts, v.lignes_mensuelles
FROM NYC_TAXI.GOUVERNANCE.QUALITE_RESULTATS q
CROSS JOIN volumes v
WHERE q.mesure_le = (SELECT MAX(mesure_le) FROM NYC_TAXI.GOUVERNANCE.QUALITE_RESULTATS)
ORDER BY q.regle;
