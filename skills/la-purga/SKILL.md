---
name: la-purga
description: Prepara y completa la sesión de tarot + astrología "La purga" de Encartada (tirada de fin y comienzo de año, 16 cartas, con tránsitos helenísticos). Pide los datos natales de la persona, calcula su carta y los tránsitos más relevantes del año que empieza, prepara su copia de la plantilla en Canva (la de la clienta modelo (MC)) y, al final de la sesión, con el pantallazo de las cartas que salieron, coloca las cartas y deja listo el PDF. Úsalo siempre que se hable de "La purga", de preparar o cerrar una sesión de tirada anual, de "la sesión de [nombre]" con datos de nacimiento para el año que viene, o de un pantallazo con las cartas de una tirada para completar el PDF, aunque no se nombre el skill.
---

# La purga · sesión de tarot + astrología

"La purga" es la lectura de fin y comienzo de año de la usuaria (tarotista, trabaja en español).
Se sacan 16 cartas:
- 4 arcanos mayores, uno por estación: A Invierno, B Primavera, C Verano, D Otoño.
- 1 carta por mes, de I Enero a XII Diciembre.

Cada carta se interpreta junto con los tránsitos helenísticos que tocan la carta natal de la persona.
El entregable es un PDF de 7 páginas hecho en Canva, igual al de la clienta modelo (MC) (4 dic 2026).

Responde siempre en español, con frases cortas y sin jerga técnica.

## Reglas fijas de la usuaria

Vienen de correcciones que hizo, así que no se negocian.

- **Solo los siete planetas visibles.** Sol, Luna, Mercurio, Venus, Marte, Júpiter y Saturno. Nada de Urano, Neptuno, Plutón, Quirón ni asteroides. Trabaja en un marco helenístico tradicional.
- **Guarda siempre en Canva.** Haz commit de cada diapositiva en cuanto compruebes la miniatura, sin pedir aprobación. Las transacciones caducan mientras esperas y ya se perdió trabajo así ("GUARDA SIEMPRE para no tener que rehacer"). Pregunta solo antes de borrar páginas o contenido que no sea de la copia de esta persona.
- **Colores fijos de planetas,** sacados de su presentación "Astrología" (DAHbRn42DWY, diapositiva 9):
  - Sol #fece1b
  - Luna #b1afaf
  - Mercurio #44b36d
  - Venus #d495c1
  - Marte #ff3131
  - Júpiter #a781ee
  - Saturno #ffffff
  - Signos y Fortuna en blanco.
- **No toques lo que ella cambió a mano.** Respeta fuentes, colores y posiciones que haya ajustado; nunca los reviertas.
- **Datos personales.** No guardes en memoria los datos de nacimiento de las personas. Usa solo nombre y apellido inicial ("Ana M.").

## Fase 1 · Pedir los datos natales

Pide, en un solo mensaje:
- nombre (y la inicial del apellido)
- fecha de nacimiento
- hora de nacimiento, lo más exacta posible
- ciudad y país
- fecha de la sesión, si no es hoy

Con eso:

1. **Busca coordenadas y zona horaria.** Necesitas las coordenadas de la ciudad (lat/lon con 2 decimales) y su zona horaria IANA (por ejemplo America/Bogota o Europe/Madrid). Si la hora es dudosa, dilo: el Ascendente cambia de signo cada ~2 h y sin él no hay casas.
2. **Calcula la carta** con el script incluido:
   ```bash
   cd ~/.claude/skills/la-purga/scripts && export LANG=en_US.UTF-8
   ruby efemerides.rb natal --fecha 1990-01-15 --hora 08:30 --tz America/Bogota \
     --lat 4.71 --lon -74.07 --nombre "Ana M." > <scratchpad>/natal.json
   ```
   Guarda el JSON en el scratchpad, no en el skill.
3. **Muéstrale un resumen corto** para que lo compare con su software:
   - Ascendente y MC
   - los siete planetas con signo, grado y casa (signo entero)
   - secta (diurna o nocturna)
   - Fortuna y Espíritu
   - señor del año por profección

El script usa los elementos orbitales de Schlyter. Para la clienta modelo (MC) coincide con su carta con un margen de 1′, y para las fechas de 2027 acierta con un margen de minutos a pocas horas. Basta para grados y fechas, no para horas al minuto.

## Fase 2 · Tránsitos del año y preparación en Canva

El año de la tirada es el que empieza: si la sesión es en diciembre, el siguiente; si es en enero, el mismo.

### 2a. Calcular y ordenar los tránsitos

```bash
ruby efemerides.rb tránsitos --natal <scratchpad>/natal.json --anio 2027 > <scratchpad>/transitos.txt
ruby efemerides.rb posiciones --utc 2026-12-04T17:00 --natal <scratchpad>/natal.json   # cielo del día de la consulta
```

**Qué calcula el script.** Todo en UTC:
- Generales:
  - ingresos de signo, con la casa de signo entero
  - estaciones Rx/directo
  - lunaciones y eclipses
  - aspectos entre planetas en tránsito
- Personales:
  - retornos de Sol, Venus, Marte, Júpiter y Saturno
  - aspectos de Saturno, Júpiter y Marte a los puntos natales
  - paso del Sol y de Venus por ASC, MC y luminarias
  - estaciones y lunaciones a menos de 3° de un punto natal
- La profección del año.

**Eclipses.** Contrasta los eclipses con NASA o EclipseWise (búsqueda web): el script solo dice "posible eclipse" y estima el tipo.

**Orden de relevancia.** Ordena de mayor a menor con los criterios de [references/criterios-y-textos.md](references/criterios-y-textos.md). En resumen, pesan más:
- los retornos, sobre todo los de Saturno y Júpiter
- lo que pasa por las casas angulares (I, X, VII, IV)
- los eclipses sobre ejes o luminarias
- el señor del año

**Entrega en el chat:**
1. Una lista ordenada de unos 15 tránsitos, con fecha, una línea de lectura y ★ en los más fuertes.
2. Un resumen mes a mes: lo que irá en cada caja de la diapositiva.

### 2b. Preparar su copia de la plantilla en Canva

La plantilla son las páginas **30–36** de "Post astrología" (**DAHbKQS_nEs**), que llevan los datos de la clienta modelo (MC). Nunca edites esas páginas: haz siempre una copia.

1. **Copia las páginas.** `copy-design` de DAHbKQS_nEs con `page_numbers: [30,31,32,33,34,35,36]`. Luego renombra la copia "La purga · <Nombre> <año>" con `update_title`.
2. **Actualiza la diapositiva 4** ("Tu purga", carta natal + triángulo del día de la consulta) con la geometría de:
   ```bash
   ruby efemerides.rb rueda --natal <scratchpad>/natal.json --utc <día de la consulta>T<hora>Z --rayitas
   ```
   Commit al terminar.
3. **Actualiza la diapositiva 6** ("Tu <año>", la tirada):
   - subtítulo con su nombre
   - franja dorada con el señor del año y las 3 fechas clave
   - 12 cajas de meses
   - marcos rojos en los meses más fuertes

   **Borra las 16 cartas de la clienta modelo (MC)** de esta copia: las casillas quedan de color, listas para las cartas nuevas. Commit.
4. **Revisa las demás diapositivas** (1, 2, 3, 5 y 7) por si tienen algo personal o del año anterior. Si el tema de la temporada cambió, pregunta: el triángulo de fuego de 2026 solo vale mientras el Sol esté en signo de fuego.

Todos los detalles están en [references/plantilla-canva.md](references/plantilla-canva.md): qué elemento es cuál, coordenadas y trucos de la API de Canva. Léelo antes de editar.

**Cierre de la fase 2.** Dale el enlace de edición de la copia y dile que queda lista para la sesión. Recuérdale que al final te mande el pantallazo de las cartas.

## Fase 3 · Al final de la sesión: el pantallazo de las cartas

1. **Lee el pantallazo.** Identifica las 16 cartas y su posición según el esquema de [references/cartas.md](references/cartas.md):
   - anillo exterior: Enero a la izquierda, sigue en sentido antihorario hacia abajo y Octubre queda arriba
   - centro: A–D
   
   Escribe la lista (mes o estación → carta). Si alguna es dudosa, pregúntala antes de colocar; si no, sigue sin esperar.
2. **Coloca las cartas.** Busca cada carta en la tabla de [references/cartas.md](references/cartas.md), que sale de la presentación "Astrología" DAHW2kRFMOo. Insértala en su casilla con `insert_fill`; posición, tamaño y giro se calculan con la regla de ese archivo. Si falta alguna carta en la tabla, búscala en las páginas 26–28 de "Astrología", compruébala con `get-assets` y añádela a la tabla.
3. **Verifica y guarda.**
   - Mira la miniatura: cada carta en su casilla y del derecho.
   - Commit.
   - Exporta a PDF (`export-design`, type pdf, las 7 páginas) y dale el enlace de descarga.
4. **Correo, solo si lo pide.**
   - Busca la dirección en su Gmail: la persona suele haber aceptado la invitación "La purga ❤️‍🔥 - <Nombre>".
   - El conector solo adjunta archivos de hasta 10 MB y el PDF suele pesar más. Ofrece un borrador sin adjunto para que ella adjunte el PDF desde Gmail, o un enlace de Drive.
   - No envíes nada sin su sí explícito al texto y al destinatario.

## Notas técnicas que ahorran tiempo

- **Herramientas disponibles.** No hay Python ni Xcode: usa Ruby (`# encoding: utf-8` y `LANG=en_US.UTF-8`). Para recortar imágenes, `sips`. No uses osascript ni JavaScript en el navegador para calcular: ya fue bloqueado.
- **Respuestas largas de Canva.** Si `read-design` u `edit-design` devuelven más de 25k tokens, se truncan o se guardan en un archivo. Para leer ese archivo usa `ruby scripts/resumen_pagina.rb <archivo>`, que da una línea por elemento.
- **Ver el resultado a resolución completa.** Exporta la página en PNG, descárgala con `curl` y recorta con `sips -c <alto> <ancho> --cropOffset <y> <x>`.
