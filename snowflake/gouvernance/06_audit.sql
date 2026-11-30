-- Exécuter sous ACCOUNTADMIN avec NYC_TAXI_WH.
-- ACCESS_HISTORY peut avoir jusqu’à trois heures de retard.
-- Le résultat nominatif est destiné à l’audit interne.
WITH lectures_dim_driver AS (
  SELECT DISTINCT a.query_id, a.query_start_time, a.user_name
  FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY a,
       LATERAL FLATTEN(INPUT => a.base_objects_accessed) objet
  WHERE a.query_start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP())
    AND objet.value:objectName::VARCHAR = 'NYC_TAXI.MARTS.DIM_DRIVER'
)
SELECT a.query_start_time, a.user_name, q.role_name, a.query_id
FROM lectures_dim_driver a
JOIN SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY q ON q.query_id = a.query_id
WHERE q.query_type = 'SELECT'
ORDER BY a.query_start_time DESC, a.query_id;
