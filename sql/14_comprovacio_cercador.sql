-- 14 · Comprovació: el cercador
-- El text de cerca ha de trobar el mateix amb accents i sense, i cap fila pot quedar sense text.

SELECT
  count(*)                                                                  AS files,
  count(CASE WHEN cerca IS NULL OR cerca = '' THEN 1 END)                   AS sense_text,
  count(DISTINCT CASE WHEN cerca LIKE '%empordà%' THEN sardana_id END)      AS amb_accent,
  count(DISTINCT CASE WHEN cerca LIKE '%emporda%' THEN sardana_id END)      AS sense_accent,
  count(DISTINCT CASE WHEN cerca LIKE '%santa espina%' THEN sardana_id END) AS santa_espina
FROM fact_sardana
