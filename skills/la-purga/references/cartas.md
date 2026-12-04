# Cartas: cómo leer el pantallazo y dónde están las imágenes

## El pantallazo ("La brújula")

Ella manda una captura de su tablero "La brújula": fondo claro con marco ornamental y cartas Rider-Waite. Cada posición lleva su número romano y el nombre del mes o de la estación, así que normalmente basta con leer las etiquetas.

- **Anillo exterior (12 cartas, una por mes):**
  - I Enero a la izquierda (9 en punto).
  - Sigue en sentido antihorario hacia abajo: II Febrero abajo a la izquierda, III Marzo, IV Abril abajo en el centro, V Mayo, VI Junio abajo a la derecha.
  - VII Julio a la derecha (3 en punto).
  - Sube: VIII Agosto, IX Septiembre, X Octubre arriba en el centro, XI Noviembre, XII Diciembre arriba a la izquierda.
- **Centro (4 arcanos mayores),** separados por dos líneas doradas en cruz:
  - A Invierno: abajo a la izquierda del centro.
  - B Primavera: abajo a la derecha.
  - C Verano: arriba a la derecha.
  - D Otoño: arriba a la izquierda.

Las cartas pueden verse giradas porque siguen el ángulo de su casilla. Eso no es una carta invertida. Si alguna parece invertida respecto a su casilla, pregúntale si la lee así antes de colocarla.

Las cartas tienen el nombre en inglés al pie (KING of CUPS…). Nómbralas en español:
- Bastos (Wands)
- Copas (Cups)
- Espadas (Swords)
- Oros (Pentacles)
- Sota (Page)
- Caballero (Knight)
- Reina (Queen)
- Rey (King)
- As (Ace)

## Regla para colocar una carta en su casilla (página 6)

Toma la casilla (left, top, ancho, alto y giro de la tabla de plantilla-canva.md) y calcula:

- **Alto** = alto de la casilla: 116 en los meses, 96 en las estaciones.
- **Ancho** = alto × proporción de la imagen. Suele salir unos 71 en los meses y unos 58 en las estaciones. Para saber la proporción exacta, `get-assets` da el tamaño de la imagen.
- **left** = left de la casilla + (ancho de la casilla − ancho de la carta) / 2.
- **top** = top de la casilla.
- **Giro** = el de la casilla llevado al rango (−90, 90]: se le suma o resta 180 si hace falta. Así la carta nunca queda cabeza abajo. Por ejemplo, la casilla de Agosto (−120) da 60 y la de Octubre (−180) da 0.

Ejemplo de operación:

```json
{"type":"insert_fill","page_id":"<id pág. 6>","asset_type":"image","asset_id":"MAGzv2fbF9g",
 "alt_text":"Carta: Nueve de Bastos","width":70.6,"height":116,"left":270.7,"top":777,"rotation":90}
```

Las imágenes nuevas quedan encima de todo, así que no hace falta reordenar capas. Mira siempre la miniatura después de insertar.

**Imágenes con dos cartas.** Algunas imágenes de "Astrología" traen dos cartas juntas. Por ejemplo, MAHVLF0wGMU es la Reina y el Rey de Bastos lado a lado. En esos casos, inserta la imagen y recórtala con `crop_media`. Para el Rey de Bastos sirvió `top 0, left −92, width 163.58, height 116`. Comprueba siempre con `get-assets` (miniatura) que la imagen es la carta correcta.

## Media IDs (presentación "Astrología" DAHW2kRFMOo)

- **Pág. 26:** arcanos mayores (más los glifos de los signos).
- **Pág. 27:** cartas numeradas.
- **Pág. 28:** figuras y ases.

Cuando encuentres una carta nueva, **añádela a esta tabla** para la próxima vez.

### Arcanos mayores (los 22, verificados)

| Carta | mediaId |
|---|---|
| 0 El Loco | MAHVLAmEFP0 |
| I El Mago | MAHN4r9xoq4 |
| II La Sacerdotisa | MAG4lYqFT8A |
| III La Emperatriz | MAG4lcTuRw0 |
| IV El Emperador | MAGzv7XzE2A |
| V El Sumo Sacerdote | MAGzv3TLsCY |
| VI Los Enamorados | MAGzv7sVxDs |
| VII El Carro | MAGzv_B3nh0 |
| VIII La Fuerza | MAGzvw7Zy90 |
| IX El Ermitaño | MAGzv494dd4 |
| X La Rueda de la Fortuna | MAG4lZwH11k |
| XI La Justicia | MAGzv5EZLps |
| XII El Colgado | MAHVLBByHSQ |
| XIII La Muerte | MAGzvzkR3pg |
| XIV La Templanza | MAGzv2FCld4 |
| XV El Diablo | MAGzv0V6FSc |
| XVI La Torre | MAG4ldagq1w |
| XVII La Estrella | MAGzv8WoyXI |
| XVIII La Luna | MAGzv7thWJY |
| XIX El Sol | MAG4lYRslqk |
| XX El Juicio | MAHVLA-vATs |
| XXI El Mundo | MAG4lba_ciw |

### Arcanos menores ya usados

| Carta | mediaId | Nota |
|---|---|---|
| As de Oros | MAHVW40W0YM | |
| Ocho de Oros | MAGzwKzTuDc | |
| Cinco de Oros | MAGzwNKGbwc | |
| Sota de Oros | MAHVWshQGK4 | |
| Caballero de Oros | MAHVWoZFOUE | |
| Dos de Copas | MAGzwNJVqAA | |
| Cinco de Copas | MAGzwELMfoc | |
| Diez de Copas | MAGzwMESv3Q | |
| Rey de Copas | MAHVWlIj-MU | Proporción algo más estrecha (66 × 116) |
| Nueve de Bastos | MAGzv2fbF9g | |
| Rey de Bastos | MAHVLF0wGMU | Imagen doble (Reina + Rey): recortar |
| Caballero de Espadas | MAHVLOgKkFU | |

## Glifos de signos en imagen

También están en la pág. 26 de "Astrología" DAHW2kRFMOo. Son PNG negros que no se pueden recolorear, así que en la plantilla se usan como texto (♈︎…♓︎ en blanco).
