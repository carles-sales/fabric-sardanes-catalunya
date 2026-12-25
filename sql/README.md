# SQL de Spark: de bronze a gold

Les 13 cel·les del notebook `nb_sardanes_transformacio`, una per fitxer i en ordre d’execució. Són SQL de Spark i s’executen des d’un notebook de Fabric amb `lh_sardanes` com a Lakehouse predeterminada, per això els noms de taula no porten prefix. [nb_sardanes_transformacio.ipynb](nb_sardanes_transformacio.ipynb) és el mateix notebook tal com és a Fabric, amb l’explicació de cada cel·la.

## Abans dels scripts

Quan comencen, la Lakehouse ja té les quatre taules bronze que hi deixa el pipeline ([../pipeline/](../pipeline/)): `bronze_sardanes`, `bronze_autories`, `bronze_compositors` i `bronze_comarques`. Totes les columnes són text, tal com arriben de Wikidata.

## Ordre d’execució

| Script | Què fa |
|---|---|
| [01_silver_sardanes.sql](01_silver_sardanes.sql) | Neteja les sardanes: una fila per sardana, tiratges 0 i dates comodí com a buits |
| [02_silver_compositors.sql](02_silver_compositors.sql) | Neteja els compositors: una fila per compositor, amb el lloc de naixement més concret i la seva comarca |
| [03_dim_comarca.sql](03_dim_comarca.sql) | Les 42 comarques i l’Aran, més tres files per al que queda fora del mapa |
| [04_dim_compositor.sql](04_dim_compositor.sql) | Dimensió de compositors, amb la fila `Q0` per a les sardanes sense compositor identificat |
| [05_dim_any.sql](05_dim_any.sql) | Un any per fila, del 1860 al 2026, amb dècada i període |
| [06_sel_spotify.sql](06_sel_spotify.sql) | Els 24 enllaços comprovats a Spotify |
| [07_fact_sardana.sql](07_fact_sardana.sql) | El fet: una fila per sardana i compositor, amb el text de cerca i els enllaços |
| [08_mesures.sql](08_mesures.sql) | La taula que allotja les mesures DAX |
| [09_param_indicador.sql](09_param_indicador.sql) | El paràmetre que tria què pinta el mapa |
| [10_comprovacio_files.sql](10_comprovacio_files.sql) | Comprovació: files de cada taula |
| [11_comprovacio_claus.sql](11_comprovacio_claus.sql) | Comprovació: claus sense parella (han de ser 0) |
| [12_comprovacio_cobertura.sql](12_comprovacio_cobertura.sql) | Comprovació: quantes sardanes tenen cada dada |
| [13_comprovacio_cercador.sql](13_comprovacio_cercador.sql) | Comprovació: el cercador troba el mateix amb accents i sense |

## Les tres capes

- **Bronze:** el que torna cada consulta, sense tocar.
- **Silver:** una fila per sardana i una per compositor, amb els tipus de dada correctes i les regles de neteja aplicades.
- **Gold:** el model en estrella que llegeix el model semàntic, més les taules auxiliars.

## Comprovació

Les últimes cel·les no creen res: comproven el resultat. Les xifres del desembre del 2026 són 33.422 sardanes, 2.472 compositors, 33.455 files al fet i cap clau sense parella. A més, un recompte independent fet amb el CSV de Wikidata i les mateixes regles dona les mateixes xifres que el model.
