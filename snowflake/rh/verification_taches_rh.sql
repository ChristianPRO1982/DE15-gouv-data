-- Exécuter sous TRANSFORMER. Comparer les tâches du même GRAPH_RUN_GROUP_ID.
-- Inclure les tâches en attente et afficher l’origine du déclenchement.
SELECT CURRENT_ROLE() AS role_actif, h.graph_run_group_id,
       h.name, h.state, h.scheduled_from, h.scheduled_time,
       h.completed_time, h.error_code, h.error_message
FROM TABLE(NYC_TAXI.INFORMATION_SCHEMA.TASK_HISTORY(
  DATABASE_NAME => 'NYC_TAXI',
  SCHEMA_NAME => 'MARTS',
  RESULT_LIMIT => 50
)) h
WHERE h.name IN ('T_PURGE', 'T_QUALITE', 'T_TABLES')
ORDER BY h.scheduled_time DESC, h.name;
