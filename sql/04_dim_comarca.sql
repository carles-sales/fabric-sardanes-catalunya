-- 04 · dim_comarca: les 43 comarques i tres files per al que queda fora del mapa
-- - Les 42 comarques i l'Aran, amb el codi de l'Idescat (01–43), que és el mateix que fa servir l'ICGC al mapa.
-- - El Vallès Occidental té dues capitals a Wikidata: es posen totes dues en una sola fila.
-- - Cerdanya i Val d'Aran s'escriuen com al mapa de l'ICGC (Wikidata en diu «Baixa Cerdanya» i «Vall d'Aran»).
-- - Tres files més recullen els compositors que no es poden pintar: Catalunya del Nord, fora de Catalunya i lloc desconegut.

CREATE OR REPLACE TABLE dim_comarca AS
SELECT
  codi                                                   AS comarca_codi,
  CASE codi WHEN '15' THEN 'Cerdanya' WHEN '39' THEN "Val d'Aran" ELSE min(nom) END AS comarca,
  concat_ws(' i ', sort_array(collect_set(capital)))     AS capital,
  cast(min(cast(poblacio AS double)) AS int)             AS poblacio,
  min(cast(superficie AS double))                        AS superficie_km2,
  'Comarca'                                              AS ambit,
  cast(codi AS int)                                      AS comarca_ordre
FROM bronze_comarques
GROUP BY codi
UNION ALL
SELECT * FROM VALUES
  ('90', 'Catalunya del Nord',           cast(NULL AS string), cast(NULL AS int), cast(NULL AS double), 'Fora del mapa', 90),
  ('98', 'Fora de Catalunya',            cast(NULL AS string), cast(NULL AS int), cast(NULL AS double), 'Fora del mapa', 98),
  ('99', 'Lloc desconegut',             cast(NULL AS string), cast(NULL AS int), cast(NULL AS double), 'Fora del mapa', 99)
