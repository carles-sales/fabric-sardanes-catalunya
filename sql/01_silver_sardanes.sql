-- 01 · silver_sardanes: una fila per sardana
-- Regles de neteja:
--
-- - L'identificador és el codi Q de Wikidata (Q115962879), sense l'adreça.
-- - El títol és l'etiqueta en català i, si no n'hi ha, la multilingüe.
-- - Un tiratge de 0 vol dir «no se sap»: es deixa buit.
-- - La data 31/12/1899 és un comodí: es deixa buida.
-- - Si una sardana surt dues vegades (dos identificadors externs), se'n fa una sola fila.

CREATE OR REPLACE TABLE silver_sardanes AS
WITH net AS (
  SELECT
    regexp_extract(sardana, 'Q[0-9]+$', 0)                                            AS sardana_id,
    nullif(trim(coalesce(titol_ca, titol_mul)), '')                                   AS titol,
    CASE WHEN cast(curts  AS double) > 0 THEN cast(cast(curts  AS double) AS int) END AS curts,
    CASE WHEN cast(llargs AS double) > 0 THEN cast(cast(llargs AS double) AS int) END AS llargs,
    CASE WHEN estrena RLIKE '^[0-9]{4}-[0-9]{2}-[0-9]{2}' AND estrena NOT LIKE '1899-12-31%'
         THEN to_date(substr(estrena, 1, 10)) END                                     AS data_estrena,
    id_boig,
    id_mpc
  FROM bronze_sardanes
)
SELECT
  sardana_id,
  coalesce(min(titol), '(sense títol)') AS titol,
  min(curts)        AS curts,
  min(llargs)       AS llargs,
  min(data_estrena) AS data_estrena,
  min(id_boig)      AS id_boig,
  min(id_mpc)       AS id_mpc
FROM net
GROUP BY sardana_id
