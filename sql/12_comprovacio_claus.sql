-- 12 · Comprovació: claus sense parella
-- Cap fila del fet pot quedar sense compositor, comarca o any a les dimensions. Totes tres xifres han de ser 0.

SELECT
  (SELECT count(*) FROM fact_sardana f LEFT ANTI JOIN dim_compositor d ON d.compositor_id = f.compositor_id) AS sense_compositor,
  (SELECT count(*) FROM fact_sardana f LEFT ANTI JOIN dim_comarca    d ON d.comarca_codi  = f.comarca_codi)  AS sense_comarca,
  (SELECT count(*) FROM fact_sardana f LEFT ANTI JOIN dim_any        d ON d.any_estrena   = f.any_estrena
    WHERE f.any_estrena IS NOT NULL)                                                                         AS sense_any
