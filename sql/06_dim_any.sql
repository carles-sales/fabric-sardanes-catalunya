-- 06 · dim_any: un any per fila, amb dècada i període
-- Del primer any amb una estrena a l'últim, sense forats, perquè els gràfics per any no saltin els anys buits.

CREATE OR REPLACE TABLE dim_any AS
WITH limits AS (
  SELECT min(year(data_estrena)) AS primer, max(year(data_estrena)) AS darrer FROM silver_sardanes
),
anys AS (
  SELECT explode(sequence(primer, darrer)) AS any_estrena FROM limits
)
SELECT
  any_estrena,
  cast(floor(any_estrena / 10) * 10 AS int) AS decada,
  CASE WHEN any_estrena <  1900 THEN 'Abans del 1900'
       WHEN any_estrena <= 1935 THEN '1900-1935'
       WHEN any_estrena <= 1939 THEN 'Guerra Civil (1936-1939)'
       WHEN any_estrena <= 1975 THEN 'Dictadura (1940-1975)'
       WHEN any_estrena <= 1999 THEN '1976-1999'
       ELSE 'Segle XXI' END AS periode,
  CASE WHEN any_estrena <  1900 THEN 1
       WHEN any_estrena <= 1935 THEN 2
       WHEN any_estrena <= 1939 THEN 3
       WHEN any_estrena <= 1975 THEN 4
       WHEN any_estrena <= 1999 THEN 5
       ELSE 6 END AS periode_ordre
FROM anys
