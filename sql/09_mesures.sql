-- 09 · mesures: la taula que allotja les mesures DAX
-- Direct Lake no admet taules calculades, així que la taula de mesures és una taula física d'una sola fila.

CREATE OR REPLACE TABLE mesures AS
SELECT 1 AS id
