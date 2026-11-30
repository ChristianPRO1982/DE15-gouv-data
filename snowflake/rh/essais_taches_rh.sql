-- Exécuter chaque commande séparément avec TRANSFORMER.
-- Essai 1 : lancer après activation du graphe, au seuil normal de 50.
EXECUTE TASK NYC_TAXI.MARTS.T_PURGE;

-- Essai 2 : après la fin de l’essai 1, suspendre la racine avant d’abaisser le seuil.
ALTER TASK NYC_TAXI.MARTS.T_PURGE SUSPEND;

-- Seuil temporaire de 24 pour bloquer sur les 25 services orphelins mesurés.
ALTER TASK NYC_TAXI.MARTS.T_PURGE SET CONFIG = '{"seuil_service_rattache":24}';

-- Réactiver le graphe avec cette configuration avant le lancement manuel.
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('NYC_TAXI.MARTS.T_PURGE') AS activation_graphe;

-- Lancer l’essai bloquant au seuil de 24.
EXECUTE TASK NYC_TAXI.MARTS.T_PURGE;

-- Essai 3 : après vérification du blocage et du journal, suspendre la racine.
ALTER TASK NYC_TAXI.MARTS.T_PURGE SUSPEND;

-- Rétablir le seuil contractuel avant la réactivation du graphe.
ALTER TASK NYC_TAXI.MARTS.T_PURGE SET CONFIG = '{"seuil_service_rattache":50}';

-- Réactiver le graphe au seuil contractuel avant le dernier essai manuel.
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('NYC_TAXI.MARTS.T_PURGE') AS activation_graphe;

-- Lancer le dernier essai au seuil contractuel de 50.
EXECUTE TASK NYC_TAXI.MARTS.T_PURGE;

-- Après confirmation de la réussite des trois tâches, arrêter la planification.
ALTER TASK NYC_TAXI.MARTS.T_PURGE SUSPEND;
