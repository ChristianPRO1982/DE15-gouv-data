-- Exécuter avec TRANSFORMER et NYC_TAXI_WH après les fiches de catalogue.
-- Les droits métier sur les futures vues sont définis dans 02_roles_metier.sql.
CREATE OR REPLACE VIEW NYC_TAXI.GOUVERNANCE.V_CATALOGUE AS
WITH tags AS (
  SELECT object_schema, object_name, column_name, tag_database, tag_schema, tag_name, tag_value
  FROM TABLE(NYC_TAXI.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS('NYC_TAXI.MARTS.DIM_DRIVER', 'TABLE'))
  UNION ALL
  SELECT object_schema, object_name, column_name, tag_database, tag_schema, tag_name, tag_value
  FROM TABLE(NYC_TAXI.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS('NYC_TAXI.MARTS.MART_DRIVER_MONTHLY', 'TABLE'))
  UNION ALL
  SELECT object_schema, object_name, column_name, tag_database, tag_schema, tag_name, tag_value
  FROM TABLE(NYC_TAXI.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS('NYC_TAXI.MARTS.DIM_DEPOT', 'TABLE'))
)
SELECT c.table_name,
       c.ordinal_position,
       c.column_name,
       c.data_type,
       t.comment AS description_table,
       c.comment AS description_colonne,
       MAX(IFF(g.tag_name = 'SENSIBILITE', g.tag_value, NULL)) AS sensibilite,
       MAX(IFF(g.tag_name = 'DUREE_CONSERVATION', g.tag_value, NULL)) AS duree_conservation,
       MAX(IFF(g.tag_name = 'DONNEE_PERSONNELLE', g.tag_value, NULL)) AS donnee_personnelle
FROM NYC_TAXI.INFORMATION_SCHEMA.COLUMNS c
JOIN NYC_TAXI.INFORMATION_SCHEMA.TABLES t
  ON t.table_catalog = c.table_catalog
 AND t.table_schema = c.table_schema
 AND t.table_name = c.table_name
LEFT JOIN tags g
  ON g.object_schema = c.table_schema
 AND g.object_name = c.table_name
 AND g.column_name = c.column_name
 AND g.tag_database = 'NYC_TAXI'
 AND g.tag_schema = 'GOUVERNANCE'
WHERE c.table_schema = 'MARTS'
  AND c.table_name IN ('DIM_DRIVER', 'MART_DRIVER_MONTHLY', 'DIM_DEPOT')
GROUP BY c.table_name, c.ordinal_position, c.column_name, c.data_type, t.comment, c.comment;
