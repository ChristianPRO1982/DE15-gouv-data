-- Exécuter sous TRANSFORMER. Le seuil vaut 5 % des chauffeurs en poste.
SELECT COUNT(*) AS chauffeurs_en_poste,
       COUNT(CASE WHEN NULLIF(TRIM(phone), '') IS NULL THEN 1 END) AS nb_anomalies,
       (COUNT(*) * 0.05)::NUMBER(18,2) AS seuil
FROM NYC_TAXI.RAW.DRIVERS
WHERE end_date IS NULL;
