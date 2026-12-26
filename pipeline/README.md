# Pipeline `pl_sardanes`

Baixa les dades de Wikidata a la Lakehouse `lh_sardanes` i després executa el notebook de transformació. És un pipeline de Data Factory a Microsoft Fabric i una execució completa triga uns cinc minuts.

## Com funciona

1. **Per cada consulta** (ForEach, d’una en una). Recorre el paràmetre `consultes`, una llista de parelles `taula` i `sparql`.
2. **Copia de Wikidata a bronze** (Copy, dins del ForEach). L’origen és una connexió HTTP anònima a `https://query-next.wikidata.org`, i l’adreça relativa es construeix amb l’expressió `@concat('/sparql?query=', encodeUriComponent(concat(pipeline().parameters.prefixos, item().sparql)))`. La resposta arriba en CSV i es desa, sobreescrivint, a la taula `@item().taula` de la Lakehouse. Tot entra com a text, tal com arriba.
3. **Transforma a silver i gold** (Notebook). Executa `nb_sardanes_transformacio`, el SQL de Spark de [../sql/](../sql/).

Per afegir una consulta nova només cal afegir-la a la llista del paràmetre `consultes`: el Copy és el mateix per a totes.

## Consultes

| Consulta | Taula bronze | Què torna | Files (desembre del 2026) |
|---|---|---|---|
| [01_bronze_sardanes.rq](sparql/01_bronze_sardanes.rq) | `bronze_sardanes` | Una fila per sardana: títol, curts, llargs, data d’estrena i identificadors de Boig per la sardana i de Músics per la cobla | 33.424 |
| [02_bronze_autories.rq](sparql/02_bronze_autories.rq) | `bronze_autories` | Una fila per sardana i compositor | 33.452 |
| [03_bronze_compositors.rq](sparql/03_bronze_compositors.rq) | `bronze_compositors` | Els compositors: nom, naixement, mort, sexe, lloc de naixement, comarca i article de la Viquipèdia | 2.520 |
| [04_bronze_comarques.rq](sparql/04_bronze_comarques.rq) | `bronze_comarques` | Les comarques de Catalunya: codi, nom, població, superfície i capital | 44 |

[00_prefixos.rq](sparql/00_prefixos.rq) són els prefixos comuns, que el pipeline posa davant de cada consulta. Una sardana, a Wikidata, és un element amb «forma de l’obra creativa» (P7937) igual a «sardana» (Q1413570). El tiratge és la propietat P11200, amb un qualificador que diu si són els curts o els llargs.

## Abans d’executar-lo

A `pl_sardanes.json`, els identificadors reals s’han canviat per `<workspace-id>`, `<lakehouse-id>`, `<connection-id>` i `<notebook-id>`. Cal posar-hi els de la teva àrea de treball, crear la connexió HTTP anònima a `https://query-next.wikidata.org` i tenir el notebook creat.
