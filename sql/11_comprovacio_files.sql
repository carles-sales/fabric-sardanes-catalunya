-- 11 · Comprovació: files de cada taula
-- Les xifres esperades el desembre del 2026: 33.422 sardanes, 2.472 compositors (més Q0), 33.346 autories, 43 comarques (més 3 files) i 33.455 files al fet.

SELECT 'silver_sardanes' AS taula, count(*) AS files FROM silver_sardanes
UNION ALL SELECT 'silver_compositors', count(*) FROM silver_compositors
UNION ALL SELECT 'silver_autories', count(*) FROM silver_autories
UNION ALL SELECT 'dim_compositor', count(*) FROM dim_compositor
UNION ALL SELECT 'dim_comarca', count(*) FROM dim_comarca
UNION ALL SELECT 'dim_any', count(*) FROM dim_any
UNION ALL SELECT 'fact_sardana', count(*) FROM fact_sardana
UNION ALL SELECT 'fact_sardana (sardanes diferents)', count(DISTINCT sardana_id) FROM fact_sardana
