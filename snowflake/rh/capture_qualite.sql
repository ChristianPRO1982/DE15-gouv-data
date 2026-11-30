-- Afficher les dernières mesures pour la capture de QUALITE_RESULTATS.
SELECT mesure_le AS mesure_utc, regle, nb_anomalies, seuil, statut
FROM NYC_TAXI.GOUVERNANCE.QUALITE_RESULTATS
WHERE mesure_le = (SELECT MAX(mesure_le) FROM NYC_TAXI.GOUVERNANCE.QUALITE_RESULTATS)
ORDER BY regle;
