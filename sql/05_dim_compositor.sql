-- 05 · dim_compositor
-- Una fila per compositor, més la fila Q0 per a les sardanes que no en tenen cap d'identificat.
--
-- - Si dos compositors es diuen igual, s'hi afegeix l'any de naixement (o el codi de Wikidata) perquè el nom no es repeteixi: la fitxa de cada compositor s'obre pel nom.
-- - n_sardanes són les sardanes de cada compositor a tot el catàleg, i tram_sardanes el tram on cau (1, de 2 a 5, de 6 a 20, de 21 a 100, més de 100).
-- - rang ordena els compositors de més a menys sardanes i percentil els reparteix en cent grups iguals: el percentil 1 és l'1% que n'ha fet més. Serveixen per veure com es concentra la producció.

CREATE OR REPLACE TABLE dim_compositor AS
WITH obres AS (
  SELECT a.compositor_id, count(DISTINCT a.sardana_id) AS n_sardanes
  FROM silver_autories a
  JOIN silver_sardanes s ON s.sardana_id = a.sardana_id
  GROUP BY a.compositor_id
),
base AS (
  SELECT
    c.*,
    cast(coalesce(o.n_sardanes, 0) AS int) AS n_sardanes,
    cast(row_number() OVER (ORDER BY coalesce(o.n_sardanes, 0) DESC, c.compositor_id) AS int) AS rang,
    count(*) OVER () AS total_compositors
  FROM silver_compositors c
  LEFT JOIN obres o ON o.compositor_id = c.compositor_id
)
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
  true AS es_conegut,
  n_sardanes,
  CASE WHEN n_sardanes = 0    THEN NULL
       WHEN n_sardanes = 1    THEN '1 sardana'
       WHEN n_sardanes <= 5   THEN 'De 2 a 5'
       WHEN n_sardanes <= 20  THEN 'De 6 a 20'
       WHEN n_sardanes <= 100 THEN 'De 21 a 100'
       ELSE 'Més de 100' END AS tram_sardanes,
  CASE WHEN n_sardanes = 0    THEN NULL
       WHEN n_sardanes = 1    THEN 1
       WHEN n_sardanes <= 5   THEN 2
       WHEN n_sardanes <= 20  THEN 3
       WHEN n_sardanes <= 100 THEN 4
       ELSE 5 END AS tram_ordre,
  rang,
  cast(ceil(rang * 100.0 / total_compositors) AS int) AS percentil
FROM base
UNION ALL
SELECT 'Q0', '(Compositor desconegut)', cast(NULL AS int), cast(NULL AS int), cast(NULL AS string), cast(NULL AS int),
       'No consta', cast(NULL AS string), cast(NULL AS string), cast(NULL AS double), cast(NULL AS double), '99',
       cast(NULL AS string), cast(NULL AS string), false,
       cast(NULL AS int), cast(NULL AS string), cast(NULL AS int), cast(NULL AS int), cast(NULL AS int)
