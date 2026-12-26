-- 10 · param_indicador: què pinta el mapa
-- El selector del mapa tria entre compositors, sardanes i compositors per 100.000 habitants.

CREATE OR REPLACE TABLE param_indicador AS
SELECT * FROM VALUES
  (1, 'Compositors'),
  (2, 'Sardanes'),
  (3, 'Per 100.000 habitants')
AS t(indicador_ordre, indicador)
