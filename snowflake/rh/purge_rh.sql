-- Installer avec TRANSFORMER. La création de la procédure ne supprime aucune ligne.
-- Pour une purge manuelle, vérifier le périmètre et la rétention Time Travel,
-- puis lancer CALL NYC_TAXI.MARTS.PURGER_RH() hors chargement RH et hors graphe.
CREATE OR REPLACE PROCEDURE NYC_TAXI.MARTS.PURGER_RH()
RETURNS OBJECT
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
  jour_reference DATE DEFAULT CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP())::DATE;
  repere_avant_purge VARCHAR;
  chauffeurs_avant_purge NUMBER;
  services_supprimes NUMBER;
  mensuels_supprimes NUMBER;
  dimensions_supprimees NUMBER;
  chauffeurs_supprimes NUMBER;
BEGIN
  BEGIN TRANSACTION;

  SELECT COUNT(*) INTO :chauffeurs_avant_purge
  FROM NYC_TAXI.RAW.DRIVERS
  WHERE DATEADD(year, 5, end_date) < :jour_reference;
  repere_avant_purge := SQLID;

  DELETE FROM NYC_TAXI.RAW.DRIVER_SHIFTS s
  USING NYC_TAXI.RAW.DRIVERS d
  WHERE s.driver_id = d.driver_id
    AND DATEADD(year, 5, d.end_date) < :jour_reference;
  services_supprimes := SQLROWCOUNT;

  DELETE FROM NYC_TAXI.MARTS.MART_DRIVER_MONTHLY m
  USING NYC_TAXI.RAW.DRIVERS d
  WHERE m.driver_id = d.driver_id
    AND DATEADD(year, 5, d.end_date) < :jour_reference;
  mensuels_supprimes := SQLROWCOUNT;

  DELETE FROM NYC_TAXI.MARTS.DIM_DRIVER m
  USING NYC_TAXI.RAW.DRIVERS d
  WHERE m.driver_id = d.driver_id
    AND DATEADD(year, 5, d.end_date) < :jour_reference;
  dimensions_supprimees := SQLROWCOUNT;

  -- Supprimer la source des identifiants en dernier. STAGING lit RAW via des vues.
  DELETE FROM NYC_TAXI.RAW.DRIVERS
  WHERE DATEADD(year, 5, end_date) < :jour_reference;
  chauffeurs_supprimes := SQLROWCOUNT;

  COMMIT;
  RETURN OBJECT_CONSTRUCT(
    'date_de_reference', jour_reference,
    'repere_avant_purge', repere_avant_purge,
    'raw_drivers_avant_purge', chauffeurs_avant_purge,
    'raw_driver_shifts', services_supprimes,
    'mart_driver_monthly', mensuels_supprimes,
    'dim_driver', dimensions_supprimees,
    'raw_drivers', chauffeurs_supprimes
  );
EXCEPTION
  WHEN OTHER THEN
    ROLLBACK;
    RAISE;
END;
$$;
