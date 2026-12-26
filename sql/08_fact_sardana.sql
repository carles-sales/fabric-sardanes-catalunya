-- 08 · fact_sardana: una fila per sardana i compositor
-- - Gra: una fila per sardana i compositor. Hi ha 33 sardanes fetes per dos compositors, que surten dues vegades: per això les sardanes es compten amb DISTINCTCOUNT.
-- - Les sardanes sense cap compositor identificat s'assignen a Q0.
-- - La comarca és la del lloc de naixement del compositor.
-- - Les dates de l'1 de gener volen dir que només se'n sap l'any: es guarda l'any i la data es deixa buida.
-- - llargs_tram agrupa els llargs en quatre trams (menys de 70, de 70 a 79, de 80 a 89, 90 o més) per veure com han canviat amb els anys.
-- - titol_ordre és el títol en minúscules i sense les cometes o els parèntesis del començament: serveix per ordenar la llista alfabèticament.
-- - cerca és el text on busca el cercador de l'informe: títol, compositor, any d'estrena i tiratge (33x77), en minúscules. Hi és dues vegades, amb accents i sense, perquè «Empordà» i «emporda» trobin el mateix. El poble i la comarca no hi són: omplirien els resultats amb totes les sardanes dels compositors que hi van néixer.

CREATE OR REPLACE TABLE fact_sardana AS
WITH recompte AS (
  SELECT sardana_id, count(*) AS n_compositors FROM silver_autories GROUP BY sardana_id
),
fet AS (
  SELECT
    s.sardana_id,
    coalesce(a.compositor_id, 'Q0')  AS compositor_id,
    coalesce(c.comarca_codi, '99')   AS comarca_codi,
    year(s.data_estrena)             AS any_estrena,
    s.titol,
    coalesce(nullif(lower(regexp_replace(s.titol, '^[^0-9A-Za-zÀ-ÿ]+', '')), ''), lower(s.titol)) AS titol_ordre,
    s.curts,
    s.llargs,
    CASE WHEN s.curts IS NOT NULL AND s.llargs IS NOT NULL
         THEN concat(s.curts, ' × ', s.llargs) END AS tiratge,
    CASE WHEN s.llargs IS NULL THEN NULL
         WHEN s.llargs < 70 THEN 'Menys de 70'
         WHEN s.llargs < 80 THEN 'De 70 a 79'
         WHEN s.llargs < 90 THEN 'De 80 a 89'
         ELSE '90 o més' END         AS llargs_tram,
    CASE WHEN s.llargs IS NULL THEN NULL
         WHEN s.llargs < 70 THEN 1
         WHEN s.llargs < 80 THEN 2
         WHEN s.llargs < 90 THEN 3
         ELSE 4 END                  AS llargs_tram_ordre,
    CASE WHEN month(s.data_estrena) = 1 AND day(s.data_estrena) = 1 THEN NULL
         ELSE s.data_estrena END     AS data_estrena,
    coalesce(r.n_compositors, 0)     AS n_compositors,
    (a.compositor_id IS NOT NULL)                       AS te_compositor,
    (s.curts IS NOT NULL AND s.llargs IS NOT NULL)      AS te_tiratge,
    (s.data_estrena IS NOT NULL)                        AS te_any,
    (coalesce(c.comarca_codi, '99') <> '99')            AS te_lloc,
    (a.compositor_id IS NOT NULL AND s.curts IS NOT NULL AND s.llargs IS NOT NULL
     AND s.data_estrena IS NOT NULL AND coalesce(c.comarca_codi, '99') <> '99') AS te_tot,
    concat('https://www.wikidata.org/wiki/', s.sardana_id) AS url_wikidata,
    CASE WHEN s.id_boig IS NOT NULL
         THEN concat('https://boig.sardanista.cat/llistat.asp?idsardana=', s.id_boig) END AS url_boig,
    CASE WHEN s.id_mpc IS NOT NULL
         THEN concat('https://www.musicsperlacobla.cat/obra.php?codi=', s.id_mpc) END     AS url_mpc,
    sp.url_spotify,
    CASE WHEN sp.url_spotify IS NOT NULL THEN 'Amb enllaç' ELSE 'Sense enllaç' END AS spotify,
    lower(translate(concat_ws(' | ',
        s.titol,
        c.nom,
        cast(year(s.data_estrena) AS string),
        CASE WHEN s.curts IS NOT NULL AND s.llargs IS NOT NULL THEN concat(s.curts, 'x', s.llargs) END
      ), '’', "'")) AS text_cerca
  FROM silver_sardanes s
  LEFT JOIN silver_autories    a  ON a.sardana_id    = s.sardana_id
  LEFT JOIN recompte           r  ON r.sardana_id    = s.sardana_id
  LEFT JOIN silver_compositors c  ON c.compositor_id = a.compositor_id
  LEFT JOIN sel_spotify        sp ON sp.sardana_id   = s.sardana_id
)
SELECT
  sardana_id, compositor_id, comarca_codi, any_estrena, titol, titol_ordre, curts, llargs, tiratge, llargs_tram, llargs_tram_ordre,
  data_estrena, n_compositors,
  te_compositor, te_tiratge, te_any, te_lloc, te_tot, url_wikidata, url_boig, url_mpc, url_spotify, spotify,
  concat(text_cerca, ' | ', translate(text_cerca, 'àáâäèéêëìíîïòóôöùúûüçñ·', 'aaaaeeeeiiiioooouuuucn')) AS cerca
FROM fet
