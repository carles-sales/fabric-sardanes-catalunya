# Sardanes de Catalunya amb Microsoft Fabric

**Qui ha fet les sardanes, d’on són els compositors i com es compten?**

Les 33.422 sardanes i els 2.472 compositors que consten a Wikidata, de la consulta a l’informe. Tot el cicle es fa a Microsoft Fabric: un pipeline que baixa quatre consultes SPARQL, una Lakehouse en tres capes amb SQL de Spark, un model en estrella en mode Direct Lake i un informe de Power BI amb sis preguntes resoltes, mapa per comarques, cercador i fitxes de compositor i de sardana.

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
| Tiratge més habitual | 33 × 77 (l’1,9% de les sardanes amb tiratge) |
| Tiratges diferents | 1.554 |
| Compositors que sumen la meitat de les sardanes | 118 (el 4,8%) |
| Any amb més estrenes | 1949 (394) |

---

## Business Problem

El catàleg de sardanes de Wikidata té més de 33.000 peces, però només s’hi pot buscar títol a títol. No es veu d’on són els compositors, quan s’ha compost més, com són els tiratges ni quines dades hi falten.

## Business Value

Qui balla o ensenya a ballar hi troba el tiratge d’una sardana en segons i veu què és un tiratge normal i com ha canviat amb els anys. Qui manté el catàleg hi veu què convé completar primer: amb el lloc de naixement de 25 compositors, el mapa passaria de cobrir el 67,6% de les sardanes al 74,8%. La pàgina «Preguntes» resumeix sis respostes amb les xifres del model.

## Solution Architecture

```mermaid
flowchart LR
    A["Wikidata<br/>4 consultes SPARQL"] --> B["Pipeline pl_sardanes<br/>ForEach + Copy"]
    B --> C["Lakehouse lh_sardanes<br/>bronze · tal com arriba"]
    C --> D["Notebook SQL de Spark<br/>silver · sardanes, compositors i autories"]
    D --> E["Gold · model en estrella<br/>fact_sardana · dim_compositor<br/>dim_comarca · dim_any"]
    E --> F["Model semàntic Direct Lake<br/>Sardanes · 99 mesures"]
    F --> G["Informe Power BI<br/>12 pàgines"]
```

El pipeline `pl_sardanes` baixa les quatre consultes a quatre taules bronze de la Lakehouse `lh_sardanes` i tot seguit executa el notebook `nb_sardanes_transformacio`, que les neteja (silver) i en fa un model en estrella (gold): el fet `fact_sardana`, amb una fila per sardana i compositor, i les dimensions `dim_compositor`, `dim_comarca` i `dim_any`. Hi ha dues taules auxiliars: `mesures`, que agrupa les 99 mesures, i `param_indicador`, que tria l’indicador del mapa. El model «Sardanes» és Direct Lake sobre OneLake.

## Technical Implementation

Microsoft Fabric (workspace Portafoli, capacitat F2) amb dades de Wikidata del desembre del 2026. El pipeline té un sol Copy dins d’un ForEach: rep la llista de consultes SPARQL com a paràmetre i en desa el resultat, tal com arriba, a les taules bronze. El notebook són 15 cel·les de SQL de Spark, les cinc últimes de comprovació. El mapa de l’informe és un mapa de formes amb els límits comarcals de l’ICGC desats dins del mateix informe. El cercador és un segmentador d’entrada de text sobre una columna de cerca feta a la capa gold, amb accents i sense, i les fitxes de compositor i de sardana s’obren amb obtenció de detalls. Les respostes de la pàgina «Preguntes» són mesures DAX que escriuen la frase amb les xifres del moment. Cap peça del projecte fa servir Python: pipeline, SQL de Spark i DAX. Tots els elements es van crear a partir de la seva definició (JSON del pipeline, notebook, TMDL del model i PBIR de l’informe) amb l’API REST de Fabric.

El codi per reproduir-ho és al repositori: el pipeline i les consultes, a [pipeline/](pipeline/); el SQL de Spark, a [sql/](sql/), i la definició del model semàntic en TMDL amb les mesures DAX, a [model/](model/).

## Decision Making

- Una fila per sardana i compositor al fet. Hi ha 33 sardanes de dos compositors: per no comptar-les dues vegades, les sardanes es compten amb `DISTINCTCOUNT` i les mitjanes de tiratge es calculen sardana a sardana.
- La comarca del compositor és al fet, no penjada de `dim_compositor`: és una estrella pura i el mapa filtra el fet directament.
- Un tiratge de 0 vol dir «no se sap» i es deixa buit (938 curts i 941 llargs).
- La data 31/12/1899 és un comodí i es deixa buida. Les dates de l’1 de gener volen dir que només se’n sap l’any: es guarda l’any.
- Si un compositor té dos llocs de naixement, s’agafa el més concret. Un lloc «desconegut» a Wikidata es tracta com a desconegut, no com a «fora de Catalunya».
- Pipeline amb les consultes com a paràmetre: per afegir-ne una només cal afegir-la a la llista.
- Mapa de formes i no Azure Maps: el servei de l’ICGC posa totes les parts d’una comarca dins d’un sol polígon. El fitxer s’ha netejat i s’ha desat dins de l’informe, que així no depèn de cap adreça externa.
- Color del mapa per quintils: cinc classes segons quantes comarques tenen un valor més petit; les empatades comparteixen classe. Amb una escala lineal, el Barcelonès (180 compositors) deixava la resta del mateix color.
- El cercador busca al títol, al compositor, a l’any i al tiratge, però no al poble ni a la comarca: «Empordà» hauria tornat les 5.874 sardanes dels compositors nascuts a l’Empordà en lloc de les 150 que ho porten al títol.
- El text de cerca hi és dues vegades, amb accents i sense, perquè el model distingeix els accents.
- A la pàgina Cerca i a les fitxes, clicar una fila no filtra els altres visuals: només serveix per obrir la fitxa.
- Enllaços a Spotify només si s’han comprovat a mà: 24.
- Terracota per als curts i blau per als llargs a tot l’informe.
- Les autories (qui ha fet què) tenen taula silver pròpia: la fan servir el fet i la dimensió de compositors, i la regla de quedar-se només amb els compositors identificats s’escriu una sola vegada.
- Mediana i meitat central (percentils 25 i 75) per dir què és un tiratge normal, i no només la mitjana: hi ha tiratges des de 8 fins a 161 compassos.
- El tram de producció, el rang i el percentil de cada compositor es calculen a la capa gold amb tot el catàleg, i no amb columnes calculades del model: així queden desats a la taula Delta i serveixen per ordenar. No canvien amb els filtres.
- Per comparar èpoques es fan servir dos períodes amb prou sardanes: 1900–1935 (1.642 amb tiratge) i segle XXI (5.329). La dècada del 1900 sola en té 168.
- Quan dues sèries no són curts i llargs, van en dos gràfics petits de costat i no en un de sol amb dos colors: el blau queda reservat per als llargs.
- La pàgina «Preguntes» no té cap xifra escrita a mà: si canvien les dades, canvien les frases.

## Results & Insights

### Preguntes

Les sis preguntes de la pàgina «Preguntes» de l’informe, amb la resposta del desembre del 2026.

| Pregunta | Resposta | Per a què serveix | Pàgina |
|---|---|---|---|
| D’on són els compositors? | 38 de les 43 comarques en tenen algun. El Barcelonès és la que en té més, 180, però per habitant guanya l’Alt Empordà: 38,3 per cada 100.000, cinc vegades més que el Barcelonès (7,6). | Comparar comarques per habitant, no en nombres absoluts. | Mapa |
| Quan se n’han estrenat més? | L’any, el 1949 (394). La dècada, la del 2000 (2.844). Dels quatre anys de la Guerra Civil només n’hi consten 131. | Situar cada sardana i cada compositor en el seu moment. | Anys |
| Qui les ha fet? | 118 compositors, el 4,8%, han fet la meitat de les sardanes, i 830, el 33,6%, només en tenen una. Qui n’ha fet més és Tomàs Gil i Membrado, amb 1.438. | Saber on es concentra el catàleg: completar les dades de pocs compositors arregla moltes sardanes. | Compositors |
| Com és un tiratge normal? | La meitat de les sardanes tenen de 29 a 35 curts i de 73 a 85 llargs. El tiratge més habitual, 33 × 77, només és l’1,9%: n’hi ha 1.554 de diferents. El 83,3% tenen curts i llargs senars. | No n’hi ha prou de saber-se un tiratge de memòria: cada sardana s’ha de comptar. | Tiratges |
| Han canviat els tiratges? | De les sardanes del 1900–1935 a les del segle XXI, els curts es mantenen (32,4 de mitjana) i els llargs passen de 76,3 a 79,8. Les sardanes amb menys de 70 llargs baixen del 28,2% al 9,9%, i els tiratges senars pugen del 73,8% al 86,5%. | Les sardanes d’ara demanen comptar més compassos i són més regulars. | Evolució |
| Què falta al catàleg? | El 67,6% de les sardanes tenen el lloc de naixement del compositor; completant-ne 25 compositors pujaria al 74,8%. Tenen tiratge el 66,7% i any d’estrena el 59,7%. | Decidir què completar primer a Wikidata. | Què falta |

![Pàgina Preguntes de l’informe](docs/02_preguntes.jpg)

### Hi ha un patró amb els anys?

Sí, n’hi ha tres, i tots apunten cap a tiratges més regulars:

- **Els llargs curts desapareixen.** De les sardanes estrenades abans del 1930, el 29,5% tenien menys de 70 compassos de llargs: tres de cada deu. De les estrenades des del 1970, el 8,8%.
- **Els curts s’acosten a 33.** Les sardanes amb 33 curts passen de l’11,0% (1900–1935) al 21,4% (segle XXI).
- **Els tiratges senars s’imposen.** A la dècada del 1920 eren el 70,7%; a la del 1990, el 89,7%.

El resultat és que una sardana de deu tirades té 588 compassos de mitjana si es va estrenar el 1900–1935 i 609 si és del segle XXI.

![Pàgina Evolució de l’informe](docs/07_evolucio.jpg)

### Com es reparteixen els compositors

| Sardanes que ha fet | Compositors | Part dels compositors | Part de les sardanes |
|---|---|---|---|
| 1 | 830 | 33,6% | 2,5% |
| De 2 a 5 | 765 | 30,9% | 6,9% |
| De 6 a 20 | 529 | 21,4% | 16,9% |
| De 21 a 100 | 291 | 11,8% | 37,5% |
| Més de 100 | 57 | 2,3% | 36,2% |

La mediana és de 3 sardanes per compositor i la mitjana, de 13,5. El 10% de compositors que n’han fet més sumen el 66,2% de les sardanes, i el 20%, el 80,9%.

### Altres resultats

- Els deu tiratges més habituals només cobreixen el 15,1% de les sardanes amb tiratge.
- 135 compositores (el 5,5%) signen 723 sardanes (el 2,2%).
- Hi ha 33 sardanes de dos compositors i 109 sense cap compositor identificat.
- Cobertura de les dades: compositor identificat, 99,7%; lloc de naixement del compositor, 67,6%; tiratge, 66,7%; any d’estrena, 59,7%; totes quatre dades, 35,8%.
- Comprovació: un recompte independent amb el CSV de Wikidata i les mateixes regles dona les mateixes xifres que el model, també per a la mediana, els trams i la comparació entre èpoques.

## Limitations

- Wikidata no és un catàleg tancat: el tiratge consta al 66,7% de les sardanes i l’any d’estrena, al 59,7%. Les conclusions per anys i per tiratges valen per a les sardanes que tenen la dada.
- El lloc és el de naixement del compositor, no on vivia ni on es va estrenar la sardana.
- Els càlculs per habitant fan servir la població actual de cada comarca, no la de l’època de cada compositor.
- El cercador busca un sol text seguit: «santa espina» troba, «morera santa» no.
- La comparació entre èpoques només compta les sardanes que tenen tiratge i any d’estrena: 16.366, el 49% del catàleg.
- El tram de cada compositor és el de tot el catàleg, encara que es filtri per comarca o per sexe.

## Future Improvements

- Publicar l’informe interactiu amb un enllaç públic.
- Afegir les interpretacions de cada sardana per saber quines es toquen més.
- Un segon mapa amb el lloc d’estrena, que tenen 10.515 sardanes.
- Ampliar els enllaços comprovats a Spotify.
- Programar el pipeline perquè s’actualitzi sol.

---

## L’informe

Dotze pàgines amb un menú lateral propi. Totes en un sol fitxer: [informe en PDF](docs/sardanes_informe.pdf). A «La cobla» s’hi arriba clicant la cobla petita del menú, i a les fitxes, amb el botó «Obre la fitxa» de les llistes.

| Pàgina | Què mostra |
|---|---|
| [Resum](docs/01_resum.jpg) | Sis xifres, estrenes per any, compositors, comarques i tiratges més habituals |
| [Preguntes](docs/02_preguntes.jpg) | Sis preguntes amb la resposta escrita amb les xifres del model i l’enllaç a la pàgina que ho demostra |
| [Mapa](docs/03_mapa.jpg) | Comarca de naixement dels compositors, amb tres indicadors: compositors, sardanes i compositors per 100.000 habitants |
| [Anys](docs/04_anys.jpg) | Estrenes per any, mitjana d’estrenes per any a cada període i compositors per dècada de naixement |
| [Compositors](docs/05_compositors.jpg) | Rànquing de compositors, compositors i sardanes per tram de producció i corba de concentració |
| [Tiratges](docs/06_tiratges.jpg) | Distribució dels curts i dels llargs, mediana i meitat central, tiratges més habituals i núvol de tiratges |
| [Evolució](docs/07_evolucio.jpg) | Com han canviat els tiratges: mitjanes per dècada, llargs per trams, tiratges senars, sardanes amb 33 curts i taula per períodes |
| [Cerca](docs/08_cerca.jpg) | Cercador per qualsevol paraula, amb la llista de compositors i la de sardanes i els enllaços |
| [Què falta](docs/09_que_falta.jpg) | Cobertura de cada dada i quins compositors convé completar primer |
| [La cobla](docs/10_la_cobla.jpg) | Els onze músics i els dotze instruments, l’ordre de les tirades i què vol dir el tiratge |
| [Fitxa del compositor](docs/11_fitxa_compositor.jpg) | On va néixer, anys, posició al rànquing, estrenes per any, tiratges i totes les seves sardanes |
| [Fitxa de la sardana](docs/12_fitxa_sardana.jpg) | Curts, llargs, any, compassos en deu tirades, el tiratge a escala i l’any d’estrena en context |

![Cerca](docs/08_cerca.jpg)

![Fitxa del compositor](docs/11_fitxa_compositor.jpg)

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
sql/01_*.sql … 15_*.sql              SQL de Spark del notebook, cel·la a cel·la i en ordre d'execució
sql/nb_sardanes_transformacio.ipynb    El mateix notebook, tal com és a Fabric
sql/README.md                          Què fa cada script
model/mesures.dax                      Les 99 mesures DAX, per carpetes
model/definition/                      Definició del model semàntic en TMDL (taules, relacions i connexió)
model/README.md                        Guia del model i de les mesures
data/comarques_cat.topo.json           Límits de les comarques (TopoJSON) per al mapa de l'informe
data/sel_spotify.csv                   Els 24 enllaços comprovats a Spotify
data/README.md                         Origen i llicència de les dades
docs/                                  Captures de les dotze pàgines, l'informe en PDF i la formació de la cobla
```

## Autor

**Carles Sales** · [carlessales.com](https://carlessales.com) · [LinkedIn](https://www.linkedin.com/in/carlessanchosales/)
