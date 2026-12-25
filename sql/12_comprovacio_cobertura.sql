-- 12 · Comprovació: quantes sardanes tenen cada dada
-- La cobertura que es veu a la pàgina «Què falta» de l'informe.

SELECT
  count(DISTINCT sardana_id)                                   AS sardanes,
  count(DISTINCT CASE WHEN te_compositor THEN sardana_id END)  AS amb_compositor,
  count(DISTINCT CASE WHEN te_tiratge    THEN sardana_id END)  AS amb_tiratge,
  count(DISTINCT CASE WHEN te_any        THEN sardana_id END)  AS amb_any,
  count(DISTINCT CASE WHEN te_lloc       THEN sardana_id END)  AS amb_lloc,
  count(DISTINCT CASE WHEN te_tot        THEN sardana_id END)  AS amb_tot
FROM fact_sardana
