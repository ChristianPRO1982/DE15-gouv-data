-- Exécuter sous TRANSFORMER après la création des trois tâches dans taches_rh.sql.
-- Active la racine et ses deux dépendances pour la planification quotidienne.
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('NYC_TAXI.MARTS.T_PURGE') AS activation_graphe;
