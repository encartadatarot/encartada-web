# Plantilla de Canva de "La purga"

## Diseños

| Qué | Diseño | Notas |
|---|---|---|
| Plantilla (sesión de la clienta modelo (MC)) | **DAHbKQS_nEs** "Post astrología", páginas **30–36** | 1080×1350. No editarla: copiar las páginas. La 37 (cita de Crowley) NO va en el PDF. |
| Cartas y glifos de signos | **DAHW2kRFMOo** "Astrología" (34 págs.) | Págs. 26–28: arcanos mayores, numeradas, figuras y ases. Solo lectura. |
| Colores de planetas | **DAHbRn42DWY** "Astrología" (11 págs.), diap. 9 | Hay dos diseños con el mismo nombre. |

## Las 7 páginas del PDF (orden de la copia)

| Copia | Original | Contenido | ¿Personal? |
|---|---|---|---|
| 1 | 30 | Portada "La purga · El triángulo pitagórico de fuego" | No (tema de la temporada) |
| 2 | 31 | "Este diciembre los tres planetas de la sabiduría…" | No |
| 3 | 32 | Anuncio: "Lectura de tarot + astrología · 16 cartas · 105 minutos" | No |
| 4 | 33 | **"Tu purga 2026"**: carta natal + triángulo del día de la consulta | **Sí** |
| 5 | 34 | "La purga por fuego calcina la materia…" | No |
| 6 | 35 | **"Tu 2027"**: la tirada con los tránsitos personales mes a mes | **Sí** |
| 7 | 36 | Cita del *Timeo* de Platón | No |

## Cómo trabajar con la API de Canva (lecciones de la primera sesión)

### Flujo de edición

- **Transacciones.** `read-design` con `open_transaction: true` (pide `thumbnails` para ver el "antes"). Luego `edit-design` con `finalize: keep_open` y las operaciones, y después `edit-design` con `finalize: commit` sin operaciones. `page_index` empieza en 1.
- **Commit inmediato.** Haz commit en cuanto la miniatura se vea bien: las transacciones caducan.
- **Respuestas largas.** Si la respuesta de edit-design pasa de 25k tokens se trunca, pero la miniatura llega igual. read-design guarda el exceso en un archivo: resúmelo con `scripts/resumen_pagina.rb`.
- **IDs de elementos.** No se sabe si `copy-design` conserva los IDs. Compruébalo leyendo un ID de la tabla de abajo con `filter.element_ids`. Si no existe, identifica cada elemento por su contenido: texto, color, tamaño o mediaId. El resumen de una línea por elemento ayuda.

### Texto

- **Fuentes.** `add_text` no puede elegir fuente (sale la sans por defecto, YACgEZ1cb1Q) y además sale en negro. **Reutiliza los textos que ya existen** con `replace_text` o `find_and_replace_text` para conservar las fuentes:
  - YAFcflKubjs: gótica de los títulos
  - YAFdJhX-538: serif del texto
  - YAFdJtfMD6Y: serif semibold de los encabezados

  Si no queda otra que crear texto nuevo, aplícale `format_text` y avísale de que cambie la fuente a mano.
- **Formato por partes.** `format_text` se aplica al elemento entero. Para conservar la cursiva de una sola palabra (*leonina*, *ariana*, *sagitariana*), usa `find_and_replace_text` solo sobre esa palabra.
- **Glifos.** Como texto: carácter + U+FE0E para que no salgan como emoji (♌︎, ♄︎).

### Formas e imágenes

- **Formas.** Los trazos sin relleno (`insert_shape` con solo `stroke`) **no se ven**. Las líneas son rectángulos rellenos y girados, y las rayitas son polígonos rellenos.
- **Giro.** Canva gira cada elemento sobre su centro. La rotación va de −180 a 180.
- **Posición de elementos girados.** `position_element` coloca la *caja exterior* (bounding box) del elemento ya girado, aunque `read-design` devuelva el top/left sin girar. Gira primero y luego posiciona con: ancho_caja = w·|cos θ| + h·|sin θ|, alto_caja = w·|sin θ| + h·|cos θ|, top = centro_y − alto_caja/2, left = centro_x − ancho_caja/2. Las cúspides y el eje del MC tienen el centro en (540, 790).
- **Anillos de rayitas.** Basta con girarlos (`rotate_element`) Asc_nuevo − Asc_MC (127.16°) grados; no hace falta `replace_shape`.
- **Imágenes PNG.** No se pueden recolorear ("not_permitted").

## Página 4 · "Tu purga" (carta natal + triángulo)

### Geometría

- Centro (540, 790).
- Disco exterior r 340, rueda r 300, anillo interior r 245, círculo central r 70.
- Ángulo en pantalla θ = 180° + (λ − ASC), en sentido antihorario: el ASC queda a la izquierda.

`ruby efemerides.rb rueda --natal natal.json --utc <consulta> --rayitas` devuelve todo calculado.

### Elementos

Los IDs son los de la clienta modelo (MC), en DAHbKQS_nEs pág. 33 (id PBXwYmyymlgsm3Lc):

| Elemento | ID (MC) | Cómo actualizarlo |
|---|---|---|
| Título "Tu purga 2026" | (gótico, negro, 96) | Año de la temporada si cambia |
| Subtítulo | LBk0Lxck6CpdqB5Y | "Carta natal y triángulo pitagórico del <fecha consulta>" |
| Línea de datos (rojo) | LB1RTD48qN2zX3gh | "<Nombre> <inicial>. <d mmm aaaa>  ·  <h:mm>  ·  <Ciudad>  ·  Asc <g>° <Signo>  ·  carta diurna/nocturna" |
| Centro "Señor / del año / SATURNO" | LBh5wytK49p9q0wv | Señor del año en la fecha de la consulta, en mayúsculas |
| Cúspides (6 rect. blancos 600×8) | LB7HW5X1Dz5Sphnr, LBCGhkWD0YKxLkKq, LBlcPsL55F8qbJ9g, LBlKtDv5qKgS1FpH, LBnZ2flRgN54jW06, LBD6VVmngT8Rl2DD | `rotate_element` con `cuspides_rotacion` (left 240, top 786) |
| Eje ASC–DSC (dorado 640×8) | LBHnwTyvRl6PfHXX | Siempre rotación 0 |
| Eje MC–IC (dorado 640×8) | LBbY9XMT4Vyby0tF | `rotate_element` con `eje_mc_rotacion` |
| Etiquetas "ASC" / "MC" | LBJyqmGz9Lrbq06N / LB2fsD5krzSjJZ1p | ASC fija a la izquierda (246, 768). MC junto al extremo superior del eje MC |
| Glifos de signos (12, blancos, 24) | ♌︎ LBHJ6BHmzClRFmkL · ♍︎ LBlyg8Y3cm0bsljB · ♎︎ LBWngs1hxDzj6yq5 · ♏︎ LBzb2Mth9ZSy7MHS · ♐︎ LBxz92pjmVFyv230 · ♑︎ LBT46S1983lNmd8T · ♒︎ LBWD9VxW320cNpQ5 · ♓︎ LBLRn7B1n7QhQLNW · ♈︎ LB5f7ZqDpX7tHyMl · ♉︎ LB3QLmvLvZnsM1xZ · ♊︎ LBgYsXcnPgTd5JGb · ♋︎ LBWWszrtHcr4yPQw | `position_element` con `signos` |
| Numerales I–XII (blanco, 14) | I LBGjYd70gN5qYBdr · II LBScz62QcFtGzk1y · III LBFQr9Qrn7nZWLjw · IV LBrQHwVVNCmKchsw · V LB98RglQhfnCbNLB · VI LBZKnTGqF4mWCds9 · VII LBVhYBxJ2DP1s0cg · VIII LBxNrY0Wx4bkw1BC · IX LBVwnx02nxLXxSVl · X LBbXMpDXcKQBLlty · XI LBFnSXtvjj1Vv27v · XII LBXpxT6gn6FpH4cC | `position_element` con `numerales` |
| Glifos natales (24, color del planeta) | ☉︎ LB91bL5C5kW0Qjk2 · ☿︎ LB2WGg1WzJXZltNk · ♀︎ LBsXkLlq3Wm7N26k · ☽︎ LBXGj638TdTwPDRT · ♂︎ LB1kSlMg4FgC1xFB · ♃︎ LBk4DxCHgnnq2dWx · ♄︎ LB0SSWKMhQ2StBkR · ⊗︎ LB7Tp8SkSm0tR6zg | `position_element` con `natales` (r 212). Si dos se solapan, sepáralos a lo largo del radio (r 175–240) |
| Rayitas de grados / de decanos | LBrk746PmSFGv72L / LBVyCX0qVR8ZMJlX | `replace_shape` con `rayitas.grados` / `rayitas.decanos`, viewBox 600×600 |
| Líneas del triángulo (rojo #e1432f, opacidad 0.9) | LBvjLJSg27xVWbTV, LB2SgjKSbTj1Fl1N, LB3wnhKnC9Vd33W7 | Para cada línea de `triangulo`: `replace_shape` (path y view_box), `resize_element` (width × 8), `position_element` y `rotate_element` |
| Puntos del triángulo (12 px rojo) | LBpVXRPZSdv42kNz, LBxD6NkMk8bpy4PH, LBRBS3f8jJbJBDXS | `punto_left` / `punto_top` |
| Glifos de tránsito (28 bold) | ♃︎ LBcykHlZPFRr3ddK · ♄︎ LBsQy7tCHLWGRjBS · ☉︎ LBJgdfGYPNxYtKpM | `glifo_left` / `glifo_top` |
| Grados del tránsito (blanco bold 18) | ♃ LB84P3dWN6P5vxMf · ♄ LB0ZBJ17mnQcq78t · ☉ LB4NClVDlmJ89wnk | Texto `etiqueta` y posición `etiqueta_left` / `etiqueta_top`. Ella los ajustó a mano: si caen sobre un recuadro, muévelos un poco |
| Recuadro del triángulo (borde rojo) | caja LB3TGWD5qJ2VLT2L · encabezado LB1dn0qQJt0hZqwr · texto LBtvDHF1R6yxBC1s | Ver textos abajo |
| Recuadro de Saturno (borde blanco) | caja LBhxnJP3wyD3T2vQ · LB6rl1fbdNDcl8rQ · LBML8sb72Z36k2sx | |
| Recuadro de Júpiter (borde #a781ee) | caja LBDy8Cd2tbvsn6WF · LB2WwhJpKQ5HJnvf · LBy02vhgrqgxwwD2 | |
| Recuadro del Sol (borde #e0ac57) | caja LBmm3RmTbPbkdBPD · LB6mK4lK8sPJcMGZ · LBp0plvhRJ9qzZ9W | |

### Textos de los recuadros (sesión modelo, MC)

- **Encabezado del triángulo:** "TRIÁNGULO PITAGÓRICO · 4 DIC 2026"
- **Texto del triángulo:** "Día de la consulta. Júpiter, Saturno y el Sol están en signos de fuego, el mismo elemento de tu Ascendente Leo." (quita esta última parte si su Ascendente no es de fuego), y después: "Se forma un armónico triángulo pitagórico entre Aries, Leo y Sagitario en tus casas IX, I y V."
- **Encabezado de cada planeta:** "♄︎ SATURNO Rx · 7°58′ ARIES · CASA IX"
- **Texto de cada planeta:** "Saturno insiste en la limitación *ariana* a tu casa IX: viajes largos y trascendentales, estudios, creencias y maestros." Puede llevar una segunda línea con su tránsito clave del año ("Va rumbo a tu Saturno natal: retorno el 12 abr 2027.").
- **Verbos:** Júpiter "trae la expansión", Saturno "insiste en la limitación", el Sol "despierta la visión y la comprensión".
- **Temas de cada casa:** ver criterios-y-textos.md.

Ajusta la altura de cada caja al texto: más o menos la altura del texto + 45 px.

## Página 6 · "Tu <año>" (la tirada)

### Textos generales

| Elemento | ID (MC, pág. 35, id PBpt11CgL5sH6ymX) | Contenido |
|---|---|---|
| Título "Tu 2027" | LBtWJGRzHRw09fbS | "Tu <año>" |
| Subtítulo (blanco, 42) | LBvfmkBdDfbm7G4D | "<Nombre> <inicial>. · Tu tirada y tus tránsitos del <año>" |
| Franja (caja LBvt4HfmlSRDCDKl) | texto LBtNTwb3L74qm0kB (rojo bold 22,7) | Línea 1: "Señor del año: <planeta>  ·  <tránsito de fondo del año>". Línea 2: "★ <fecha> · <evento>   ★ …" (las 3 fechas más fuertes) |

### Cajas de meses

Encabezado en semibold de 17, en el color de la estación. Texto en serif blanco de 18,3.

| Mes | Caja | Encabezado | Texto |
|---|---|---|---|
| I Enero | LBNjdjn7K5LyrtX0 | LBsWcJbv5FwX5v5l | LBjFqMs3yLwny7VG |
| II Febrero | LB7XSNY71kzWNQSK | LBR6mN2K2DLLGbXk | LBlv3n2ZxFrQ2Rjv |
| III Marzo | LB22Nn0QxShYkpTP | LBkXLpVvMMMztPZP | LBq54qltqjNcrynS |
| IV Abril | LBVy9F5bbTKdGXDg | LBNXzNBtvtczHmbN | LBBYYqPLHPFXjTl9 |
| V Mayo | LBZNVfPqLJcjwW2J | LBhmqKvRX80z3MTN | LBzDjQYwBtXPDMKn |
| VI Junio | LBqYH5ndJlvtffsw | LBSS1XkZG7MYtFGs | LB6mWzb6ctYzTmqH |
| VII Julio | LBsC00NVbxVm5zns | LBBBzYHvq43lXChy | LB1qq9x7ptPBy2XB |
| VIII Agosto | LBfZgY91Hn6kmV4h | LBqQ4W84xtRjKp4b | LBCcG3mwVK42xxD3 |
| IX Septiembre | LB5F6cMM8YBlVddG | LB6FBGmCDz4prHQY | LBVhK87J1yttlCx9 |
| X Octubre | LBxfc3yvZSd8GWd8 | LBCjv13dX44zWf6X | LBPv25lBfstf7Gt5 |
| XI Noviembre | LBbtl6Q3fLgcFDf5 | LBMl9jmcZjQ5fynP | LBW2RH4ZMTDkMnCh |
| XII Diciembre | LBTwLQTXk0TbBsMh | LBBTYD1YpVl15wKb | LBWNf1WkTLbNTzVM |

- **Colores por estación** (encabezados, nombres de mes en minúscula alrededor de la rueda, nombres de estación):

  | Estación | Meses | Encabezado | Relleno de casilla |
  |---|---|---|---|
  | Invierno | ene–mar | #a9b6c8 | #a9b6c8 |
  | Primavera | abr–jun | #e0ac57 | #e3cf95 |
  | Verano | jul–sep | #bb7659 | #e39b85 |
  | Otoño | oct–dic | #9ea868 | #a9c7a1 |

- **Meses más fuertes** (3–5, los que tienen ★):
  - Caja con borde de 3 #e1432f (`update_stroke_properties`).
  - Su casilla de carta con borde de 6 #e1432f.
  - En los demás meses, quita el borde de la caja (weight 0) y deja la casilla con borde de 1 #1a1a1a.
- **Estilo del texto de cada mes:**
  - Viñetas "• " y "★ " para lo importante, sin numerar y sin fechas.
  - Segunda persona ("tu Luna", "tu casa 2").
  - Unos 18 caracteres por línea, cortando con saltos de línea. Ejemplo: "★ Eclipse solar\nsobre tu Júpiter\n• Marte Rx entra\nen tu casa 1".
  - Las mayúsculas solo para retornos de Saturno o Júpiter ("★ RETORNO DE SATURNO").
- **Altura de las cajas.** Ajústala al texto (altura del texto + ~45 px) sin que se pisen entre sí ni con la rueda.

### Casillas de cartas

Ver el esquema en cartas.md.

| Posición | Casilla | left, top | Giro | Tamaño |
|---|---|---|---|---|
| I Enero | LBRCWCszfkYfSjMY | 264, 777 | 90 | 84×116 |
| II Febrero | LBt2YYy3yp8mcPXn | 288, 890 | 60 | |
| III Marzo | LBwyp32Q0SvR1Vws | 370, 972 | 30 | |
| IV Abril | LB7dQrb3fnl4LPnl | 495, 1001 | 0 | |
| V Mayo | LBWWSwTL7z7PtGBc | 604, 971 | −30 | |
| VI Junio | LBBr3xN183DHYKPZ | 687, 890 | −60 | |
| VII Julio | LBxKcrLVxtl646GR | 721, 772 | −90 | |
| VIII Agosto | LBFjjxhk4J5RMK5j | 690, 659 | −120 | |
| IX Septiembre | LBZVj4Tqyc8l9DB4 | 607, 574 | −150 | |
| X Octubre | LBvxnPMrrMLtNhPG | 487, 539 | −180 | |
| XI Noviembre | LBsDW08xrRXWGlsR | 370, 572 | 150 | |
| XII Diciembre | LBXYX5YFCdytJ6Rf | 293, 659 | 120 | |
| A Invierno | LBDcfstMF3mcvKtL | 412, 830 | 60 | 70×96 |
| B Primavera | LBzHCttC89BR7WGS | 541, 864 | −30 | |
| C Verano | LB7rjlR93jhMWBC7 | 576, 735 | −120 | |
| D Otoño | LB86FYSv4SpwnHCZ | 446, 700 | 150 | |

### Las cartas de la clienta modelo (MC) en la copia

Son 16 imágenes (`rect` con mediaId) encima de las casillas. Hay que borrarlas en la copia de cada persona nueva (`delete_element`):

- Meses, de enero a diciembre: LBfWdrpf9Nbp7wKB, LB5kdXLB3JbxJVs3, LBsKGMR5LrGjBD7g, LBJwy93xrbtDNKwW, LBXkqSDlJsFjz1Bp, LBNzWLQxp2zhtPbx, LBBmt1xSFBhQqHHd, LB19bShvMDdGvqWf, LBFxlvjDLXFgCdkx, LBJtV9n8d963FYMP, LBxtbCpKH96VfyDC, LBPjcDnJt8hvLNd7.
- Estaciones, A–D: LB47H0LMJff8QCNN, LBhNmv5NMk7GyNjt, LB1kSmsc0Kjr21ch, LBqjnXhYdtysfbDk.

Si los IDs cambiaron con la copia, reconócelas así: son los elementos `rect` con mediaId que quedan encima de una casilla.
