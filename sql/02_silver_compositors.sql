-- 02 · silver_compositors: una fila per compositor
-- Regles de neteja:
--
-- - Wikidata pot tenir dues dates o dos llocs de naixement per a una mateixa persona. De les dates s'agafa l'any més antic; dels llocs, el més concret (per exemple Sants abans que Barcelona).
-- - La comarca surt del codi de l'Idescat del lloc de naixement. Si no en té: 90 Catalunya del Nord, 98 fora de Catalunya, 99 lloc desconegut.
-- - Si Wikidata diu que el lloc de naixement és «desconegut», no hi ha codi Q i es tracta com a lloc desconegut.
-- - Les coordenades arriben com a POINT(longitud latitud) i es parteixen en dues columnes.

CREATE OR REPLACE TABLE silver_compositors AS
WITH net AS (
  SELECT
    regexp_extract(compositor, 'Q[0-9]+$', 0)                                         AS compositor_id,
    nullif(trim(coalesce(nom_ca, nom_mul)), '')                                       AS nom,
    CASE WHEN naixement RLIKE '^[0-9]{4}-' THEN cast(substr(naixement, 1, 4) AS int) END AS any_naixement,
    CASE WHEN mort      RLIKE '^[0-9]{4}-' THEN cast(substr(mort, 1, 4)      AS int) END AS any_mort,
    sexe,
    nullif(regexp_extract(lloc_id, 'Q[0-9]+$', 0), '')                                AS lloc_id,
    lloc,
    codi_comarca,
    catalunya_nord,
    pais,
    cast(regexp_extract(coord, '^POINT[(]([-0-9.]+) ([-0-9.]+)[)]', 1) AS double)     AS lloc_lon,
    cast(regexp_extract(coord, '^POINT[(]([-0-9.]+) ([-0-9.]+)[)]', 2) AS double)     AS lloc_lat,
    viquipedia
  FROM bronze_compositors
),
ordenat AS (
  SELECT
    *,
    min(any_naixement) OVER (PARTITION BY compositor_id) AS naixement_min,
    min(any_mort)      OVER (PARTITION BY compositor_id) AS mort_min,
    row_number() OVER (
      PARTITION BY compositor_id
      ORDER BY (codi_comarca IS NULL), cast(substr(lloc_id, 2) AS bigint) DESC, pais, lloc_lon, lloc_lat
    ) AS ordre
  FROM net
)
SELECT
  compositor_id,
  coalesce(nom, concat('Sense nom (', compositor_id, ')')) AS nom,
  naixement_min AS any_naixement,
  mort_min      AS any_mort,
  CASE sexe WHEN 'masculí' THEN 'Home' WHEN 'femení' THEN 'Dona' ELSE 'No consta' END AS sexe,
  lloc     AS lloc_naixement,
  pais     AS pais_naixement,
  lloc_lat,
  lloc_lon,
  CASE WHEN codi_comarca IS NOT NULL THEN codi_comarca
       WHEN catalunya_nord = 'si'    THEN '90'
       WHEN lloc_id IS NOT NULL      THEN '98'
       ELSE '99' END AS comarca_codi,
  viquipedia AS url_viquipedia
FROM ordenat
WHERE ordre = 1
