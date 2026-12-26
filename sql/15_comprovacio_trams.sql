-- 15 · Comprovació: trams i concentració dels compositors
-- Cada compositor ha de caure en un sol tram i el rang ha d'anar de l'1 al nombre de compositors, sense repetir-se. Xifres esperades el desembre del 2026: 830 compositors amb una sola sardana i 57 amb més de cent.

SELECT
  tram_ordre,
  tram_sardanes,
  count(*)                AS compositors,
  sum(n_sardanes)         AS autories,
  min(rang)               AS rang_minim,
  max(rang)               AS rang_maxim,
  count(DISTINCT rang)    AS rangs_diferents
FROM dim_compositor
WHERE es_conegut
GROUP BY tram_ordre, tram_sardanes
ORDER BY tram_ordre
