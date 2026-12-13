# Prompts para Gemini: mapas y fondos de combate del bosque (capítulo 2)

Escritos por la sesión de diseño (2026-12-12) desde `mundo.md` §9, `historia.md` (escenas 1-7) y `GUIA_ARTE_2D.md`. No se commitean.

## Formato
- **Todos los mapas a 480×320** (30×20 casillas de juego). Gemini los dibuja a 3:2 (960×640 o 1536×1024).
- En los prompts se usa una cuadrícula de **15 columnas (0-14) × 10 filas (0-9)**. **Cada casilla del prompt = 2×2 casillas del juego.** El personaje mide 1 casilla del prompt.
- Reglas de la sesión de código:
  - caminos de al menos 1 casilla del prompt de ancho (2 del juego);
  - puertas más altas que el personaje (al menos 1×1,5 casillas del prompt);
  - salidas en los bordes, marcadas por el camino;
  - parches de hierba alta (aquí **HELECHOS ALTOS**) claros y bien delimitados.
- Sin personajes, sin dinos, sin texto, sin interfaz y sin marcos.
- Las zonas grandes se parten en varios mapas unidos por salidas, como glaciar_1/2/3.

## Mapas y cómo se unen
```
glaciar_3 (arriba, col 7)
   └─ raiz_afueras (abajo col 7 → arriba col 7)
        └─ aldea_raiz (abajo col 7; derecha fila 5; puerta del Gran Árbol col 7 fila 2)
             ├─ gran_arbol_copa (salida: escalera abajo col 7)
             └─ risco_sendero (izquierda fila 7 → arriba col 9)
                  └─ refugio_risco (abajo col 9; subida a la cima col 3 fila 0; derecha fila 6)
                       ├─ risco_cima (salida abajo col 3)
                       └─ bosque_hondo_1 (izquierda fila 3 → abajo col 7)
                            └─ bosque_hondo_2 (arriba col 7 → abajo col 7, hacia Puerto Junco)
```

| Archivo | Qué es (mundo.md §9) | Hierba alta |
|---|---|---|
| `raiz_afueras.png` | Afueras de Aldea Raíz; la nieve se acaba de golpe. 2 entrenadores de paso | 2 parches, uno a cada lado del camino |
| `aldea_raiz.png` | Pueblo: casas en troncos, hamacas, huertos, Rufina y Harry, huerto de las Raíces, base del Gran Árbol | Ninguno |
| `gran_arbol_copa.png` | Plataformas en la copa: hamaca de Olmo, 2 guerreros | Ninguno |
| `risco_sendero.png` | Sendero que sube por la ladera entre helechos. 2 entrenadores de paso | 2 en el sendero y 1 escondido junto a rocas (Mamuthus) |
| `refugio_risco.png` | Pueblo en la pared: cuevas, puentes de cuerda, nidos tapados por huertos, Rufina y Harry de ladera, vista de la cima helada | Ninguno |
| `risco_cima.png` | Terraza más alta con la Semilla Madre (Terrón) y la repisa de Aira, abierta al vacío | Ninguno |
| `bosque_hondo_1.png` | Entrada del Bosque Hondo junto a la ladera; claro donde se planta la Semilla | 1 parche grande |
| `bosque_hondo_2.png` | Bosque oscuro; río que se pierde en la niebla; baja hacia los ríos | 2 parches grandes |

## Cómo ejecutarlos
1. Chat nuevo de Gemini con el **PROMPT BASE MAPAS**. Adjuntar `modelo_aldea.jpg` (aldea aprobada), `Referencia de Graficos.jpg` y `Mapas tundra/velecium.png` (escala ya aprobada en el juego).
2. Un mensaje por mapa. Revisar sobre la cuadrícula de 15×10 y guardar en `Pictures/Imagenes Dino-dots/Imagenes evolucion/Mapas bosque/<nombre>.png`.
3. Los fondos de combate, en otro chat con el **PROMPT BASE COMBATE** de la tundra, adjuntando `assets/sprites/ui/combate_nivel_1_guanaco.png`.

---

## PROMPT BASE MAPAS
```
Vas a dibujar PANTALLAS DE MAPA para un juego 2D estilo Game Boy Advance (pixel art de 16 bits, vista desde arriba con un poco de perspectiva, como los RPG clásicos de esa consola). Te adjunto un mapa ya aprobado del mismo juego (la aldea), la referencia de estilo y un mapa de la tundra ya usado en el juego: tu mapa tiene que verse del MISMO juego (mismo tamaño de píxel, mismo contorno de color, misma luz, mismo detalle y la MISMA ESCALA de objetos que el mapa de la tundra).

El juego ocurre en la EDAD DE HIELO, pero esta zona es un BOSQUE templado. Tribus primitivas: solo hay pieles, hueso, madera, corteza, hojas grandes, lianas, fibra, piedra y fuego. Nada de metal, vidrio, casas modernas, carteles con letras ni objetos modernos.

ESTA ZONA ES EL BOSQUE: árboles GIGANTES con troncos anchos y raíces enormes que salen del suelo, musgo, flores silvestres, setas, tierra oscura y senderos de tierra apisonada. La hierba alta son HELECHOS ALTOS: matas grandes de helechos verde intenso, claramente distintas del suelo, en parches bien delimitados para que el jugador sepa dónde salen dinos salvajes.

FORMATO DE CADA IMAGEN:
- Horizontal 3:2. Es UNA pantalla de 15 casillas de ancho × 10 de alto.
- ESCALA: el personaje del juego mide 1 casilla. Los caminos miden al menos 1 casilla de ancho. Las PUERTAS y entradas miden al menos 1 casilla de ancho y 1,5 de alto (más altas que el personaje). Un árbol normal ocupa unas 2×3 casillas.
- SIN personajes, SIN animales, SIN dinos, SIN texto, SIN interfaz y SIN marcos.
- Te diré dónde va cada cosa con coordenadas de casilla: columna 0-14 (de izquierda a derecha) y fila 0-9 (de arriba abajo). Respeta sobre todo las SALIDAS y los CAMINOS.
- Los bordes de la pantalla están cerrados (troncos, raíces, arbustos densos, rocas) salvo donde te diga que hay una salida; en cada salida el camino llega hasta el borde.

Si entendiste, responde solo "Listo" y espera la primera pantalla.
```

## Pantallas (un mensaje cada una)

**1 · `raiz_afueras.png`: afueras de Aldea Raíz**
```
Pantalla: AFUERAS DE ALDEA RAÍZ, donde la NIEVE SE ACABA DE GOLPE y empieza el bosque. En la fila 9 (abajo) todavía hay nieve y hielo derritiéndose, con charcos; desde la fila 8 hacia arriba ya es bosque verde con musgo y flores. Un camino de tierra entra por ABAJO en la columna 7 (fila 9) y sube recto por la columna 7 hasta salir por ARRIBA (columna 7, fila 0). Dos PARCHES DE HELECHOS ALTOS, uno a cada lado del camino: columnas 2-5, filas 3-6 y columnas 9-12, filas 2-5. Árboles gigantes con raíces enormes en los bordes y en las esquinas, rocas con musgo y setas. SALIDAS: abajo en la columna 7 y arriba en la columna 7.
```

**2 · `aldea_raiz.png`: Aldea Raíz, exterior**
```
Pantalla: ALDEA RAÍZ, un pueblo tranquilo entre árboles gigantes. Arriba en el centro (columnas 5-9, filas 0-2) la base de un ÁRBOL ENORME, el Gran Árbol, mucho más grande que los demás, con una ESCALERA de troncos y lianas que sube por el tronco: su entrada está en la columna 7, fila 2. Dos CASAS en los huecos de troncos gigantes, con puertas redondas de corteza: una en las columnas 1-3, filas 1-3 (puerta en la columna 2, fila 3) y otra en las columnas 11-13, filas 1-3 (puerta en la columna 12, fila 3). Una TIENDA de fibra ROJA Y BLANCA con hojas rojas en el techo en las columnas 1-2, filas 5-6 (entrada en la columna 2, fila 6). Una TIENDA VERDE Y BLANCA hecha de hojas grandes en las columnas 12-13, filas 5-6 (entrada en la columna 12, fila 6). Delante del Gran Árbol, cruzando el camino, el HUERTO DE LAS RAÍCES: bancales de tierra con tomates, calabazas y hortalizas en las columnas 5-9, filas 3-4, con el camino pasando por el medio en la columna 7. Varias HAMACAS de lianas colgadas entre árboles (columnas 4 fila 6, 10 fila 7, 3 fila 8). Un pequeño huerto más en las columnas 9-11, filas 8-9. Camino de tierra: entra por ABAJO en la columna 7, sube por la columna 7 hasta el Gran Árbol, y en la fila 5 sale otro camino hacia la DERECHA hasta el borde (columnas 8-14, fila 5). Sin helechos altos (es un pueblo). SALIDAS: abajo en la columna 7, a la derecha en la fila 5 y la escalera del Gran Árbol en la columna 7, fila 2.
```

**3 · `gran_arbol_copa.png`: copa del Gran Árbol (la sala de Olmo)**
```
Pantalla: LA COPA DEL GRAN ÁRBOL vista desde arriba: PLATAFORMAS de tablones de madera atadas con lianas entre ramas enormes, rodeadas de hojas verdes muy densas (los bordes son follaje). Una plataforma grande central (columnas 3-11, filas 2-7). Al fondo, arriba en el centro (columnas 6-8, filas 1-2), una HAMACA grande de lianas con hojas, entre dos ramas: ahí duerme el jefe. Dos plataformas pequeñas a los lados unidas por PUENTES de tablones (columnas 1-2, fila 4 y columnas 12-13, fila 4). Cestas con frutas, una flauta de hueso y plumas sobre los tablones. Rayos de luz que se filtran entre las hojas. Un hueco con la ESCALERA de lianas que baja en la columna 7, filas 8-9. SALIDA: la escalera abajo en la columna 7, fila 9. Sin helechos altos.
```

**4 · `risco_sendero.png`: sendero que sube al Risco**
```
Pantalla: SENDERO DEL RISCO, la subida por la LADERA de la montaña entre helechos. El terreno sube de abajo hacia arriba: rocas rojizas, árboles más bajos y separados que en el bosque, escalones naturales de piedra y tierra ocre. Un sendero de tierra entra por la IZQUIERDA en la fila 7 (columna 0), va hacia la derecha hasta la columna 6, sube en zigzag con escalones de piedra (columnas 6-9, filas 3-7) y sale por ARRIBA en la columna 9 (fila 0). Dos PARCHES DE HELECHOS ALTOS junto al sendero: columnas 1-4, filas 3-5 y columnas 10-13, filas 5-8. Un TERCER PARCHE pequeño y escondido detrás de unas ROCAS GRANDES en las columnas 12-13, filas 1-2 (se llega rodeando las rocas por la columna 11). Al fondo, a la derecha, se ve el cielo y el valle. SALIDAS: izquierda en la fila 7 y arriba en la columna 9.
```

**5 · `refugio_risco.png`: Refugio del Risco, exterior**
```
Pantalla: REFUGIO DEL RISCO, un pueblo en la PARED de la montaña. Arriba (filas 0-2) la pared de roca rojiza con tres CUEVAS-CASA (bocas en las columnas 6, 9 y 12, fila 2, con cortinas de lana roja). Entre las cuevas, PUENTES DE CUERDA y tablones colgados (columnas 7-8 y 10-11, fila 2). En la pared, REPISAS con NIDOS grandes de ramas, pero tapados por HUERTOS EN ESCALERA de coles y legumbres (columnas 4-13, filas 0-1). A la izquierda (columnas 1-4, filas 0-3) una ESCALERA de piedra y cuerda que sube por la pared hacia la cima: su inicio está en la columna 3, fila 1. Una TIENDA de lana ROJA Y BLANCA en las columnas 1-2, filas 5-6 (entrada en la columna 2, fila 6) y una TIENDA de lana VERDE Y BLANCA en las columnas 5-6, filas 5-6 (entrada en la columna 6, fila 6). A la derecha, abajo (columnas 11-14, filas 7-9), un BORDE con VISTA a lo lejos: un valle y, al fondo, una MONTAÑA altísima con la CIMA HELADA. Camino de tierra ocre: entra por ABAJO en la columna 9 (fila 9), sube hasta la fila 4 y se reparte: a la izquierda hasta la escalera (columna 3), arriba a las cuevas, y a la DERECHA por la fila 6 hasta el borde (columna 14, fila 6), donde baja hacia el bosque. Sin helechos altos (es un pueblo). SALIDAS: abajo en la columna 9, a la derecha en la fila 6 y la escalera de la pared en la columna 3, fila 1.
```

**6 · `risco_cima.png`: la terraza más alta y la repisa de Aira**
```
Pantalla: LO ALTO DEL RISCO. Abajo a la izquierda (columnas 2-4, filas 8-9) llega la ESCALERA de piedra y cuerda desde el pueblo. En el centro, BANCALES de huertos en escalera (columnas 2-9, filas 3-7) y en la terraza más alta (columnas 4-6, filas 2-3) una SEMILLA ENORME, grande como una roca, verde con vetas doradas, sobre un lecho de paja. A la derecha (columnas 10-14, filas 1-6) una REPISA de roca ABIERTA AL VACÍO: sin barandilla, con el cielo y las nubes debajo, y un NIDO grande de ramas vacío en el borde (columna 13, fila 2). El camino de tierra va de la escalera (columna 3, fila 9) subiendo entre los bancales hasta la semilla y de allí a la repisa por la fila 4. Cielo azul y nubes alrededor; abajo se ve el bosque pequeño a lo lejos. SALIDA: la escalera abajo en la columna 3, fila 9. Sin helechos altos.
```

**7 · `bosque_hondo_1.png`: entrada del Bosque Hondo**
```
Pantalla: ENTRADA DEL BOSQUE HONDO, donde el bosque se junta con la ladera. A la izquierda arriba (columnas 0-4, filas 0-4) todavía hay rocas rojizas de la ladera; el resto es bosque cada vez más alto y oscuro, con árboles gigantes y poca luz. Un camino de tierra entra por la IZQUIERDA en la fila 3 (columna 0), va hacia la derecha hasta la columna 7 y baja por la columna 7 hasta salir por ABAJO (columna 7, fila 9). Junto al camino, en las columnas 8-10, filas 2-4, un CLARO pequeño con un rayo de luz y un hoyo de tierra recién removida (ahí plantarán una semilla). Un PARCHE GRANDE DE HELECHOS ALTOS en las columnas 1-5, filas 5-8. Troncos caídos con musgo y setas. SALIDAS: izquierda en la fila 3 y abajo en la columna 7.
```

**8 · `bosque_hondo_2.png`: el Bosque Hondo y la niebla**
```
Pantalla: BOSQUE HONDO, un bosque denso y OSCURO: árboles tan altos que apenas entra la luz, helechos enormes, raíces gigantes y lianas. Un camino de tierra entra por ARRIBA en la columna 7 (fila 0), baja serpenteando y sale por ABAJO en la columna 7 (fila 9). A la DERECHA (columnas 11-14, filas 2-7) un RÍO pequeño que cruza el bosque y se pierde hacia el borde derecho en una NIEBLA blanca muy espesa que no deja ver nada (el borde derecho es solo niebla y agua; no se puede pasar). Dos PARCHES GRANDES DE HELECHOS ALTOS: columnas 1-5, filas 2-5 y columnas 8-10, filas 6-8. Setas brillantes, troncos caídos y algún rayo de luz suelto. SALIDAS: arriba en la columna 7 y abajo en la columna 7.
```

---

## Fondos de combate (chat aparte, PROMPT BASE COMBATE de la tundra cambiando "zona TUNDRA" por "zona BOSQUE")

| Archivo | Prompt |
|---|---|
| `combate_bosque.png` (afueras, salvajes y Aldea Raíz) | Fondo de combate: BOSQUE de árboles gigantes con raíces enormes, luz verde que se filtra entre las hojas, helechos altos al fondo. Plataformas de tierra con musgo. |
| `combate_olmo.png` (copa del Gran Árbol) | Fondo de combate: en lo alto de la COPA de un árbol gigante, sobre tablones de madera atados con lianas; hojas verdes alrededor, una hamaca al fondo y cielo entre las ramas. Las plataformas son tablones redondos atados. |
| `combate_risco.png` (sendero y Refugio del Risco) | Fondo de combate: LADERA de montaña con rocas rojizas, helechos, puentes de cuerda y cuevas al fondo, y a lo lejos una montaña altísima con la cima helada. Plataformas de tierra ocre. |
| `combate_aira.png` (repisa de Aira) | Fondo de combate: REPISA de roca ABIERTA AL VACÍO, muy alta, con cielo azul y nubes alrededor y debajo, nidos de ramas en las rocas del fondo. Plataformas de roca plana. |
| `combate_hondo.png` (Bosque Hondo) | Fondo de combate: BOSQUE HONDO, oscuro, árboles altísimos, helechos enormes, lianas, setas brillantes y un poco de niebla al fondo. Plataformas de tierra oscura con hojas. |

## Al terminar
Avisar a la sesión de código. Ella reduce con `mapas_dd2.py`, escribe las colisiones sobre la cuadrícula y conecta las salidas.
