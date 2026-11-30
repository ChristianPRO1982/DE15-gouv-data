-- Installer sous TRANSFORMER après purge_rh.sql.
-- Suspendre la racine et attendre la fin de tout essai avant de modifier le graphe.
CREATE OR REPLACE TASK NYC_TAXI.MARTS.T_PURGE
  WAREHOUSE = NYC_TAXI_WH
  SCHEDULE = 'USING CRON 0 7 * * * Europe/Paris'
  CONFIG = '{"seuil_service_rattache": 50}'
AS
  CALL NYC_TAXI.MARTS.PURGER_RH();

CREATE OR REPLACE TASK NYC_TAXI.MARTS.T_QUALITE
  WAREHOUSE = NYC_TAXI_WH
  AFTER NYC_TAXI.MARTS.T_PURGE
AS
EXECUTE IMMEDIATE $$
DECLARE
  mesure_utc TIMESTAMP_NTZ DEFAULT CONVERT_TIMEZONE('UTC', CURRENT_TIMESTAMP())::TIMESTAMP_NTZ;
  seuil_service NUMBER(18,2) DEFAULT
    COALESCE(SYSTEM$GET_TASK_GRAPH_CONFIG('seuil_service_rattache')::NUMBER(18,2), 50);
  services_sans_chauffeur NUMBER;
  seuil_bloquant_depasse EXCEPTION (-20001, 'Seuil service_rattache dépassé');
BEGIN
  SELECT COUNT(*) INTO :services_sans_chauffeur
  FROM NYC_TAXI.RAW.DRIVER_SHIFTS s
  WHERE NOT EXISTS (SELECT 1 FROM NYC_TAXI.RAW.DRIVERS d WHERE d.driver_id = s.driver_id);

  BEGIN
    BEGIN TRANSACTION;

    INSERT INTO NYC_TAXI.GOUVERNANCE.QUALITE_RESULTATS
      (regle, mesure_le, nb_anomalies, seuil, statut)
    WITH mesures AS (
      SELECT 'licence_unique' AS regle,
             COUNT(*) - COUNT(DISTINCT tlc_license_number) AS nb_anomalies,
             0::NUMBER(18,2) AS seuil
      FROM NYC_TAXI.RAW.DRIVERS
      UNION ALL
      SELECT 'telephone_renseigne',
             COUNT(CASE WHEN NULLIF(TRIM(phone), '') IS NULL THEN 1 END),
             (COUNT(*) * 0.05)::NUMBER(18,2)
      FROM NYC_TAXI.RAW.DRIVERS
      WHERE end_date IS NULL
      UNION ALL
      SELECT 'service_rattache', :services_sans_chauffeur, :seuil_service
    )
    SELECT regle, :mesure_utc, nb_anomalies, seuil,
           IFF(nb_anomalies > seuil, 'ALERTE', 'OK')
    FROM mesures;

    COMMIT;
  EXCEPTION
    WHEN OTHER THEN
      ROLLBACK;
      RAISE;
  END;

  -- Conserver la mesure dans le journal avant de bloquer T_TABLES.
  IF (services_sans_chauffeur > seuil_service) THEN
    RAISE seuil_bloquant_depasse;
  END IF;
END;
$$;
