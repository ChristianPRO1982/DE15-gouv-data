-- Installer sous TRANSFORMER après purge_rh.sql.
-- Suspendre la racine et attendre la fin de tout essai avant de modifier le graphe.
CREATE OR REPLACE TASK NYC_TAXI.MARTS.T_PURGE
  WAREHOUSE = NYC_TAXI_WH
  SCHEDULE = 'USING CRON 0 7 * * * Europe/Paris'
  CONFIG = '{"seuil_service_rattache": 50}'
AS
  CALL NYC_TAXI.MARTS.PURGER_RH();
