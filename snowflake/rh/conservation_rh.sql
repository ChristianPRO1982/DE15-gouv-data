-- Appliquer la règle R2 aux tables qui stockent les données des chauffeurs.
-- STAGING contient des vues. DIM_DEPOT ne stocke aucune donnée chauffeur.
USE SECONDARY ROLES NONE;
USE ROLE TRANSFORMER;
USE WAREHOUSE NYC_TAXI_WH;

ALTER TABLE NYC_TAXI.RAW.DRIVERS SET DATA_RETENTION_TIME_IN_DAYS = 1;
ALTER TABLE NYC_TAXI.RAW.DRIVER_SHIFTS SET DATA_RETENTION_TIME_IN_DAYS = 1;
ALTER TABLE NYC_TAXI.MARTS.DIM_DRIVER SET DATA_RETENTION_TIME_IN_DAYS = 1;
ALTER TABLE NYC_TAXI.MARTS.MART_DRIVER_MONTHLY SET DATA_RETENTION_TIME_IN_DAYS = 1;

-- Ce SELECT peut aussi être lancé seul avant les ALTER TABLE.
SELECT CURRENT_ROLE() AS role_actif, table_schema, table_name,
       retention_time AS jours_time_travel
FROM NYC_TAXI.INFORMATION_SCHEMA.TABLES
WHERE (table_schema = 'RAW' AND table_name IN ('DRIVERS', 'DRIVER_SHIFTS'))
   OR (table_schema = 'MARTS' AND table_name IN ('DIM_DRIVER', 'MART_DRIVER_MONTHLY'))
ORDER BY table_schema, table_name;

-- Règle R3 : aucun fichier ne doit rester sur le stage après le chargement.
LIST @NYC_TAXI.RAW.RH_STAGE;
