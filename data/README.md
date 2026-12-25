# Dades de suport

## Límits de les comarques

`comarques_cat.topo.json` conté els límits de les 42 comarques de Catalunya i de l’Aran en TopoJSON (coordenades WGS84). És la capa que pinta el mapa de l’informe: va desada dins del mateix informe i la propietat `name` de cada comarca s’enllaça amb `dim_comarca[comarca]`.

- **Font:** Institut Cartogràfic i Geològic de Catalunya (ICGC), [divisions administratives](https://www.icgc.cat/ca/Geoinformacio-i-mapes/Dades-i-productes/Bases-cartografiques/Divisions-administratives), comarques a escala 1:1.000.000. Llicència CC BY 4.0.
- **Canvis:** el servei posa totes les parts d’una comarca dins d’un sol polígon. S’han separat els contorns dels forats, s’han tret els illots més petits, s’ha simplificat la línia i s’ha convertit a TopoJSON (84 KB). Les propietats són `name` (nom de la comarca) i `codi` (codi oficial de dues xifres).

## Enllaços a Spotify

`sel_spotify.csv` té els 24 enllaços que surten a l’informe. Un enllaç només hi entra si s’ha comprovat a mà: o bé el títol és únic al catàleg i l’interpreta una cobla, o bé el disc és d’aquell compositor. Si hi ha més d’una sardana amb el mateix títol i el disc no diu de qui és, no s’hi posa.

| Columna | Què és |
|---|---|
| `sardana_id` | Codi de la sardana a Wikidata |
| `titol` | Títol de la sardana |
| `url_spotify` | Adreça de la pista |
| `criteri` | Per què es dona per bona |
