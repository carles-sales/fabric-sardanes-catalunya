-- 03 · silver_autories: una fila per sardana i compositor
-- Qui ha fet cada sardana. Wikidata dona una fila per sardana i compositor.
--
-- - Es queden només els compositors identificats (els que tenen codi Q). Quan Wikidata diu «compositor desconegut» no hi ha codi i la fila es descarta: aquelles sardanes aniran al compositor Q0.
-- - DISTINCT treu les parelles repetides.

CREATE OR REPLACE TABLE silver_autories AS
SELECT DISTINCT
  regexp_extract(sardana, 'Q[0-9]+$', 0)    AS sardana_id,
  regexp_extract(compositor, 'Q[0-9]+$', 0) AS compositor_id
FROM bronze_autories
WHERE compositor LIKE 'http://www.wikidata.org/entity/Q%'
