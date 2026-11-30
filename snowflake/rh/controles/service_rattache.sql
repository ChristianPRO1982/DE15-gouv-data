-- Exécuter sous TRANSFORMER. Chaque service doit avoir un chauffeur connu.
-- Un résultat strictement supérieur à 50 bloque la reconstruction.
SELECT COUNT(*) AS nb_anomalies
FROM NYC_TAXI.RAW.DRIVER_SHIFTS s
WHERE NOT EXISTS (
  SELECT 1
  FROM NYC_TAXI.RAW.DRIVERS d
  WHERE d.driver_id = s.driver_id
);
