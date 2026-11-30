-- Exécuter sous ACCOUNTADMIN avec NYC_TAXI_WH pour la capture publique.
SELECT q.role_name, COUNT(DISTINCT a.query_id) AS nb_requetes
FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY a
JOIN SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY q ON q.query_id = a.query_id,
LATERAL FLATTEN(INPUT => a.base_objects_accessed) objet
WHERE a.query_start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP())
  AND objet.value:objectName::VARCHAR = 'NYC_TAXI.MARTS.DIM_DRIVER'
  AND q.query_type = 'SELECT'
GROUP BY q.role_name
ORDER BY q.role_name;
