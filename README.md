# Sardanes de Catalunya amb Microsoft Fabric

**Qui ha fet les sardanes, d’on són els compositors i com es compten?**

Les 33.422 sardanes i els 2.472 compositors que consten a Wikidata, de la consulta a l’informe. Tot el cicle es fa a Microsoft Fabric: un pipeline que baixa quatre consultes SPARQL, una Lakehouse en tres capes amb SQL de Spark, un model en estrella en mode Direct Lake i un informe de Power BI amb mapa per comarques, cercador i fitxes de compositor i de sardana.

![Microsoft Fabric](https://img.shields.io/badge/Microsoft%20Fabric-117865?style=for-the-badge)
![Data Pipeline](https://img.shields.io/badge/Data%20Pipeline-0078D4?style=for-the-badge)
![Spark SQL](https://img.shields.io/badge/Spark%20SQL-E25A1C?style=for-the-badge)
![Direct Lake](https://img.shields.io/badge/Direct%20Lake-512BD4?style=for-the-badge)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge)
![DAX](https://img.shields.io/badge/DAX-FE7E02?style=for-the-badge)
![Wikidata](https://img.shields.io/badge/Wikidata-c8451f?style=for-the-badge)

![Pàgina Resum de l’informe](docs/01_resum.jpg)

## Xifres clau · desembre 2026

| Indicador | Valor |
|---|---|
| Sardanes | 33.422 |
| Compositors | 2.472 |
| Comarques amb algun compositor | 38 de 43 |
| Sardanes amb tiratge | 22.298 (66,7%) |
| Sardanes amb any d’estrena | 19.960 (59,7%) |
| Tiratge més habitual | 33 × 77 |
| Any amb més estrenes | 1949 (394) |

---

## Business Problem

El catàleg de sardanes de Wikidata té més de 33.000 peces, però només s’hi pot buscar títol a títol. No es veu d’on són els compositors, quan s’ha compost més, com són els tiratges ni quines dades hi falten.

## Business Value

Qui balla o ensenya a ballar hi troba el tiratge d’una sardana en segons i veu quins tiratges són els habituals. Qui manté el catàleg hi veu què convé completar primer: amb el lloc de naixement de 25 compositors, el mapa passaria de cobrir el 67,6% de les sardanes al 74,8%.

## Solution Architecture

```mermaid
flowchart LR
    A["Wikidata<br/>4 consultes SPARQL"] --> B["Pipeline pl_sardanes<br/>ForEach + Copy"]
    B --> C["Lakehouse lh_sardanes<br/>bronze · tal com arriba"]
    C --> D["Notebook SQL de Spark<br/>silver · una fila per entitat"]
    D --> E["Gold · model en estrella<br/>fact_sardana · dim_compositor<br/>dim_comarca · dim_any"]
    E --> F["Model semàntic Direct Lake<br/>Sardanes · 61 mesures"]
    F --> G["Informe Power BI<br/>10 pàgines"]
```

El pipeline `pl_sardanes` baixa les quatre consultes a quatre taules bronze de la Lakehouse `lh_sardanes` i tot seguit executa el notebook `nb_sardanes_transformacio`, que les neteja (silver) i en fa un model en estrella (gold): el fet `fact_sardana`, amb una fila per sardana i compositor, i les dimensions `dim_compositor`, `dim_comarca` i `dim_any`. Hi ha dues taules auxiliars: `mesures`, que agrupa les 61 mesures, i `param_indicador`, que tria l’indicador del mapa. El model «Sardanes» és Direct Lake sobre OneLake.

## Technical Implementation

Microsoft Fabric (workspace Portafoli, capacitat F2) amb dades de Wikidata del desembre del 2026. El pipeline té un sol Copy dins d’un ForEach: rep la llista de consultes SPARQL com a paràmetre i en desa el resultat, tal com arriba, a les taules bronze. El notebook són 13 cel·les de SQL de Spark, les tres últimes de comprovació. El mapa de l’informe és un mapa de formes amb els límits comarcals de l’ICGC desats dins del mateix informe. El cercador és un segmentador d’entrada de text sobre una columna de cerca feta a la capa gold, amb accents i sense, i les fitxes de compositor i de sardana s’obren amb obtenció de detalls. Cap peça del projecte fa servir Python: pipeline, SQL de Spark i DAX. Tots els elements es van crear a partir de la seva definició (JSON del pipeline, notebook, TMDL del model i PBIR de l’informe) amb l’API REST de Fabric.

El codi per reproduir-ho és al repositori: el pipeline i les consultes, a [pipeline/](pipeline/); el SQL de Spark, a [sql/](sql/), i la definició del model semàntic en TMDL amb les mesures DAX, a [model/](model/).

## Decision Making

- Una fila per sardana i compositor al fet. Hi ha 33 sardanes de dos compositors: per no comptar-les dues vegades, les sardanes es compten amb `DISTINCTCOUNT` i les mitjanes de tiratge es calculen sardana a sardana.
- La comarca del compositor és al fet, no penjada de `dim_compositor`: és una estrella pura i el mapa filtra el fet directament.
- Un tiratge de 0 vol dir «no se sap» i es deixa buit (938 curts i 941 llargs).
- La data 31/12/1899 és un comodí i es deixa buida. Les dates de l’1 de gener volen dir que només se’n sap l’any: es guarda l’any.
- Si un compositor té dos llocs de naixement, s’agafa el més concret. Un lloc «desconegut» a Wikidata es tracta com a desconegut, no com a «fora de Catalunya».
- Pipeline amb les consultes com a paràmetre: per afegir-ne una només cal afegir-la a la llista.
- Mapa de formes i no Azure Maps: el servei de l’ICGC posa totes les parts d’una comarca dins d’un sol polígon. El fitxer s’ha netejat i s’ha desat dins de l’informe, que així no depèn de cap adreça externa.
- Color del mapa per quintils, cinc grups amb el mateix nombre de comarques. Amb una escala lineal, el Barcelonès (180 compositors) deixava la resta del mateix color.
- El cercador busca al títol, al compositor, a l’any i al tiratge, però no al poble ni a la comarca: «Empordà» hauria tornat les 5.874 sardanes dels compositors nascuts a l’Empordà en lloc de les 150 que ho porten al títol.
- El text de cerca hi és dues vegades, amb accents i sense, perquè el model distingeix els accents.
- A la pàgina Cerca i a les fitxes, clicar una fila no filtra els altres visuals: només serveix per obrir la fitxa.
- Enllaços a Spotify només si s’han comprovat a mà: 24.
- Terracota per als curts i blau per als llargs a tot l’informe.

## Results & Insights

### Preguntes

| Pregunta | Resposta (desembre del 2026) | Per a què serveix |
|---|---|---|
| D’on són els compositors? | 38 de les 43 comarques en tenen algun. El Barcelonès en té 180, l’Alt Empordà 57 i el Baix Empordà 49. Per 100.000 habitants, l’Alt Empordà en dona 38,3 i el Barcelonès 7,6. | Mirar el mapa per habitant, no en nombres absoluts. |
| Quan se n’han estrenat més? | El 1949, amb 394 estrenes. El 1938 n’hi consten 17. | Situar cada sardana i cada compositor en el seu moment. |
| Com són els tiratges? | El més habitual és 33 × 77 (413 sardanes). El 83,3% tenen els curts i els llargs senars. | Saber quins tiratges es trobarà més sovint qui balla. |
| Han canviat amb els anys? | Els llargs han passat de 73,9 compassos de mitjana a la dècada del 1900 a 80,7 a la del 2020. Els curts es mantenen al voltant de 32. | Entendre per què les sardanes noves es fan més llargues de ballar. |
| Qui n’ha fet més? | Tomàs Gil i Membrado, amb 1.438, gairebé el triple que el segon. | Veure com es concentra la producció en pocs compositors. |
| Què falta al catàleg? | El 67,6% de les sardanes tenen el lloc de naixement del compositor. Completant-ne 25 compositors pujaria al 74,8%. | Decidir què completar primer a Wikidata. |

### Altres resultats

- 135 compositores (el 5,5%) signen 723 sardanes (el 2,2%).
- Hi ha 33 sardanes de dos compositors i 109 sense cap compositor identificat.
- Cobertura de les dades: compositor identificat, 99,7%; lloc de naixement del compositor, 67,6%; tiratge, 66,7%; any d’estrena, 59,7%; totes quatre dades, 35,8%.
- Comprovació: un recompte independent amb el CSV de Wikidata i les mateixes regles dona les mateixes xifres que el model.

## Limitations

- Wikidata no és un catàleg tancat: el tiratge consta al 66,7% de les sardanes i l’any d’estrena, al 59,7%. Les conclusions per anys i per tiratges valen per a les sardanes que tenen la dada.
- El lloc és el de naixement del compositor, no on vivia ni on es va estrenar la sardana.
- Els càlculs per habitant fan servir la població actual de cada comarca, no la de l’època de cada compositor.
- El cercador busca un sol text seguit: «santa espina» troba, «morera santa» no.

## Future Improvements

- Publicar l’informe interactiu amb un enllaç públic.
- Afegir les interpretacions de cada sardana per saber quines es toquen més.
- Un segon mapa amb el lloc d’estrena, que tenen 10.515 sardanes.
- Ampliar els enllaços comprovats a Spotify.
- Programar el pipeline perquè s’actualitzi sol.

---

## L’informe

Deu pàgines amb un menú lateral propi. A «La cobla» s’hi arriba clicant la cobla petita del menú, i a les fitxes, amb el botó «Obre la fitxa» de les llistes.

| Pàgina | Què mostra |
|---|---|
| [Resum](docs/01_resum.jpg) | Sis xifres, estrenes per any, compositors, comarques i tiratges més habituals |
| [Mapa](docs/03_mapa.jpg) | Comarca de naixement dels compositors, amb tres indicadors: compositors, sardanes i compositors per 100.000 habitants |
| Anys | Estrenes per any i com han canviat els tiratges per dècada |
| Compositors | Rànquing de compositors, com es concentra la producció i dècada de naixement |
| Tiratges | Distribució dels curts i dels llargs, estadística i tiratges més habituals |
| [Cerca](docs/07_cerca.jpg) | Cercador per qualsevol paraula, amb la llista de compositors i la de sardanes i els enllaços |
| Què falta | Cobertura de cada dada i quins compositors convé completar primer |
| [La cobla](docs/09_la_cobla.jpg) | Els onze músics i els dotze instruments, l’ordre de les tirades i què vol dir el tiratge |
| [Fitxa del compositor](docs/10_fitxa_compositor.jpg) | On va néixer, anys, posició al rànquing, estrenes per any, tiratges i totes les seves sardanes |
| Fitxa de la sardana | Curts, llargs, any, compassos en deu tirades, el tiratge a escala i l’any d’estrena en context |

![Cerca](docs/07_cerca.jpg)

![Fitxa del compositor](docs/10_fitxa_compositor.jpg)

## La cobla

Els pictogrames de l’informe són dibuix propi. La formació és la d’una cobla: onze músics i dotze instruments.

![La formació d’una cobla](docs/cobla_formacio.svg)

## Dades i llicències

- **Sardanes i compositors:** [Wikidata](https://www.wikidata.org), llicència CC0. Les dades de les sardanes hi són gràcies al WikiProject Sardanes, que hi va carregar els catàlegs de [Boig per la sardana](https://boig.sardanista.cat) i de [Músics per la cobla](https://www.musicsperlacobla.cat).
- **Límits de les comarques** (`data/comarques_cat.topo.json`): Institut Cartogràfic i Geològic de Catalunya (ICGC), llicència CC BY 4.0, escala 1:1.000.000. Detalls a [data/README.md](data/README.md).
- **Spotify:** 24 enllaços comprovats a mà (`data/sel_spotify.csv`). No s’hi ha fet servir cap API.

## Contingut del repositori

```
README.md                              Aquest document
pipeline/pl_sardanes.json              Definició del pipeline: ForEach, Copy i notebook
pipeline/sparql/                       Les quatre consultes SPARQL i els prefixos
pipeline/README.md                     Com funciona el pipeline i què baixa cada consulta
sql/01_*.sql … 13_*.sql              SQL de Spark del notebook, cel·la a cel·la i en ordre d'execució
sql/nb_sardanes_transformacio.ipynb    El mateix notebook, tal com és a Fabric
sql/README.md                          Què fa cada script
model/mesures.dax                      Les 61 mesures DAX, per carpetes
model/definition/                      Definició del model semàntic en TMDL (taules, relacions i connexió)
model/README.md                        Guia del model i de les mesures
data/comarques_cat.topo.json           Límits de les comarques (TopoJSON) per al mapa de l'informe
data/sel_spotify.csv                   Els 24 enllaços comprovats a Spotify
data/README.md                         Origen i llicència de les dades
docs/                                  Captures de l'informe i la formació de la cobla
```

## Autor

**Carles Sales** · [carlessales.com](https://carlessales.com) · [LinkedIn](https://www.linkedin.com/in/carlessanchosales/)
