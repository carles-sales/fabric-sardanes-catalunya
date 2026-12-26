-- 09 · mesures: la taula que allotja les mesures DAX
-- La taula de mesures és una taula física d'una sola fila. Així tot el model surt de taules de la Lakehouse i no depèn de cap taula calculada.

CREATE OR REPLACE TABLE mesures AS
SELECT 1 AS id
