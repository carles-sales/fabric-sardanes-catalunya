-- 04 · dim_compositor
-- Una fila per compositor, més la fila Q0 per a les sardanes que no en tenen cap d'identificat.
--
-- Si dos compositors es diuen igual, s'hi afegeix l'any de naixement (o el codi de Wikidata) perquè el nom no es repeteixi: la fitxa de cada compositor s'obre pel nom.

CREATE OR REPLACE TABLE dim_compositor AS
SELECT
  compositor_id,
  CASE WHEN count(*) OVER (PARTITION BY nom) = 1 THEN nom
       WHEN any_naixement IS NOT NULL AND count(*) OVER (PARTITION BY nom, any_naixement) = 1
            THEN concat(nom, ' (', any_naixement, ')')
       ELSE concat(nom, ' (', compositor_id, ')') END AS compositor,
  any_naixement,
  any_mort,
  CASE WHEN any_naixement IS NOT NULL
       THEN concat(any_naixement, '–', coalesce(cast(any_mort AS string), '')) END AS anys_vida,
  cast(floor(any_naixement / 10) * 10 AS int) AS decada_naixement,
  sexe,
  lloc_naixement,
  pais_naixement,
  lloc_lat,
  lloc_lon,
  comarca_codi,
  concat('https://www.wikidata.org/wiki/', compositor_id) AS url_wikidata,
  url_viquipedia,
  true AS es_conegut
FROM silver_compositors
UNION ALL
SELECT 'Q0', '(Compositor desconegut)', cast(NULL AS int), cast(NULL AS int), cast(NULL AS string), cast(NULL AS int),
       'No consta', cast(NULL AS string), cast(NULL AS string), cast(NULL AS double), cast(NULL AS double), '99',
       cast(NULL AS string), cast(NULL AS string), false
