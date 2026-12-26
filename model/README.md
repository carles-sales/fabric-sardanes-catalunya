# Model semàntic «Sardanes»

Definició del model semàntic en format TMDL (Tabular Model Definition Language), tal com la rep l’API REST de Fabric. És un model Direct Lake sobre OneLake que llegeix les taules gold de la Lakehouse `lh_sardanes`.

| Fitxer | Contingut |
|---|---|
| [mesures.dax](mesures.dax) | Les 99 mesures DAX en un sol fitxer, per carpetes, amb la descripció i el format de cadascuna |
| [definition/tables/](definition/tables/) | Una taula per fitxer: columnes, ordenacions, carpetes i, a `mesures.tmdl`, les mesures |
| [definition/relationships.tmdl](definition/relationships.tmdl) | Les tres relacions del model en estrella |
| [definition/expressions.tmdl](definition/expressions.tmdl) | La connexió Direct Lake amb la Lakehouse |
| [definition/model.tmdl](definition/model.tmdl), [definition/database.tmdl](definition/database.tmdl), [definition.pbism](definition.pbism) | Propietats del model |

A `expressions.tmdl`, l’adreça de OneLake porta `<workspace-id>` i `<lakehouse-id>` en lloc dels identificadors reals. Per reutilitzar el model cal posar-hi els d’una Lakehouse amb les mateixes taules, que es poden crear amb el pipeline de [pipeline/](../pipeline/) i els scripts de [sql/](../sql/).

## El model

Tres relacions, totes d’un a molts des de la dimensió cap al fet: `fact_sardana[compositor_id]` amb `dim_compositor`, `fact_sardana[comarca_codi]` amb `dim_comarca` i `fact_sardana[any_estrena]` amb `dim_any`. El fet té una fila per sardana i compositor, i per això les sardanes es compten sempre amb `DISTINCTCOUNT`.

## Mesures per carpeta

| Carpeta | Mesures | Per a què |
|---|---|---|
| 01 Catàleg | 9 | Sardanes, compositors i compositores |
| 02 Tiratge | 20 | Curts, llargs, mediana, meitat central i tiratges més habituals |
| 03 Territori | 6 | Indicador, classe de color i títol del mapa |
| 04 Evolució | 13 | Estrenes per any i per dècada, i com han canviat els tiratges |
| 05 Què falta | 15 | Cobertura de cada dada i què convé completar primer |
| 06 Cerca | 2 | Títols de les llistes del cercador |
| 07 Fitxa del compositor | 5 | Dades de la fitxa d’un compositor |
| 08 Fitxa de la sardana | 11 | Dades i context de la fitxa d’una sardana |
| 09 Qualitat de dades | 3 | Controls sobre el fet |
| 10 Concentració | 9 | Com es reparteix la producció entre els compositors |
| 11 Preguntes | 6 | Les sis respostes de la pàgina Preguntes, escrites amb les xifres del model |

El model no té columnes ni taules calculades, que Direct Lake no admet: tot el que no és una mesura es calcula a la capa gold amb SQL de Spark.
