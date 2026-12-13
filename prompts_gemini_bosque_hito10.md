# Prompts para Gemini: personajes de Aldea Raíz (Hito 10, bosque)

Preparados por la sesión de código el 2026-12-13, **solo para los personajes del Hito 10** (Aldea Raíz, sus afueras y la copa del Gran Árbol). Los de la ladera y el Bosque Hondo van en su hito. No se commitean.

## Qué hace falta
Hay que generar dos cosas:
- **Hojas de caminar** de 9 personajes que ya tienen diseño del autor. Sus referencias están recortadas de `2 - Bosque.png` en `C:\Users\ASUS\Documents\Dino-Dots2\arte\referencias\personajes\bosque\<nombre>.png` (`python tests/herramientas/referencias_bosque_dd2.py`).
- **4 personajes sin diseño:** Rufina y Harry del bosque, y el guerrero y la guerrera de la tribu del Bosque. Primero el diseño (PROMPT DISEÑO). Cuando el autor lo apruebe, su hoja de caminar.

Mientras faltan las hojas, el juego usa unas provisionales que solo miran de frente, sacadas de cada diseño.

## Formato y dónde guardar
- Las hojas, igual que en la tundra: 3 columnas × 4 filas, fondo magenta plano y proporción 3:4.
- Las hojas se guardan en `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Pj bosque\caminar\<nombre>_caminar.png`.
- Los diseños nuevos se guardan en la misma carpeta como `<nombre>.png`.
- `<nombre>` es el que va en MAYÚSCULAS en cada prompt, en minúsculas.

## Cómo ejecutarlos
1. **Hojas:** abre un chat de Gemini NUEVO y pega el PROMPT BASE. Adjunta `C:\Users\ASUS\Documents\Dino-Dots2\arte\jugador\jugador_caminar.jpg` y `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Referencia de Graficos.jpg`.
2. Manda un mensaje por personaje, con su referencia adjunta y su prompt.
3. **Diseños nuevos:** en otro chat, usa el PROMPT DISEÑO. Adjunta `Referencia de Graficos.jpg`, `arte\referencias\personajes\bosque\olmo.png` y `bellota.png`.
4. Revisa cada resultado:
   - la espalda está dibujada (sin cara ni recuadro);
   - los perfiles son de verdad;
   - las piernas se mueven;
   - el fondo es magenta plano;
   - los objetos siguen en la misma mano.

   Si falla, pide que lo repita diciendo qué está mal.

---

## PROMPT BASE (al iniciar el chat de hojas)

```
Vas a dibujar HOJAS DE CAMINAR de personajes para un juego 2D estilo Game Boy Advance (pixel art de 16 bits, como los RPG clásicos de esa consola). Te adjunto:
1) "jugador_caminar.jpg": una hoja YA HECHA y correcta. Es el modelo EXACTO de formato, tamaño, proporciones y estilo. Cópialo.
2) "Referencia de Graficos.jpg": el estilo gráfico del juego.

En cada mensaje te daré UN personaje con su imagen de referencia. Haz UNA imagen por mensaje, solo de ese personaje.

FORMATO OBLIGATORIO (igual que jugador_caminar.jpg):
- Imagen vertical en proporción 3:4 (por ejemplo 1536×2048).
- Fondo MAGENTA PLANO (#FF00FF) en toda la imagen: sin degradados, sin suelo, sin sombras en el suelo, sin texto, sin números, sin líneas de cuadrícula y sin marcos.
- 12 dibujos del MISMO personaje en una cuadrícula invisible de 3 columnas × 4 filas, bien separados y sin tocarse.
- FILAS (de arriba abajo):
  Fila 1 = mirando HACIA ABAJO (de frente a la cámara).
  Fila 2 = mirando HACIA ARRIBA (DE ESPALDAS: se ve la nuca, el pelo por detrás, la espalda del abrigo y los talones; NO se ve la cara).
  Fila 3 = mirando a la IZQUIERDA (de PERFIL de verdad: un solo ojo, una oreja, la nariz hacia la izquierda).
  Fila 4 = mirando a la DERECHA (de PERFIL de verdad, hacia la derecha).
- COLUMNAS (de izquierda a derecha):
  Columna 1 = QUIETO, de pie.
  Columna 2 = PASO: pierna izquierda adelante y pierna derecha atrás, con el brazo contrario balanceándose.
  Columna 3 = PASO: pierna derecha adelante y pierna izquierda atrás, con el otro brazo balanceándose.
  En los pasos el cuerpo baja un poquito. En las filas 1 y 2 las piernas se ven abiertas hacia delante y atrás; en las 3 y 4 se ve el paso de lado.
- Los 12 dibujos tienen EXACTAMENTE el mismo tamaño, la misma escala y los pies a la misma altura en su fila.
- Cada dibujo ocupa unas 3/4 partes del alto de su celda, centrado.

PROPORCIONES: CHIBI como en jugador_caminar.jpg: cabeza grande (casi 1/3 del alto) y cuerpo corto, unas 2,5 cabezas de alto. Los niños son más bajos que los adultos, pero con la misma escala de píxel.

ESTILO:
- Pixel art de verdad: píxeles grandes y cuadrados, todos del mismo tamaño, nítidos, sin difuminado, sin antialiasing y sin brillos de pintura digital.
- Contorno de 1 píxel oscuro del color de cada zona (marrón oscuro, gris oscuro), no negro puro.
- Luz desde arriba a la izquierda, 3 o 4 tonos por material y tramado sutil solo si hace falta.
- Igual de detallado que jugador_caminar.jpg.

FIDELIDAD (lo más importante):
- El personaje tiene que ser IDÉNTICO a su imagen de referencia en pelo, cara, edad, cuerpo, ropa, colores, accesorios y armas. No cambies ni añadas nada.
- Si lleva algo en una mano (lanza, bastón, caña, arco) o algo de un solo lado (bolsa cruzada, haz de leña), en el perfil izquierdo y en el derecho lo sigue llevando en la MISMA mano o el mismo lado. Nunca cambia de mano.
- Los accesorios largos (lanzas, cayados) se ven enteros, sin cortar, y no tocan al dibujo vecino.
- Es la Edad de Hielo con humanos primitivos (rasgos un poco neandertales: frente baja, cejas marcadas, nariz ancha). Estos son del BOSQUE: fibra tejida, hojas grandes, corteza, cuero, hueso, piedra y madera; descalzos o con sandalias de corteza. Nada de metal, vidrio, plástico, cremalleras, botones modernos ni telas modernas. Las azadas y palas son de HUESO o PIEDRA, aunque en la referencia parezcan de metal.
- No uses personajes, nombres ni sprites de ningún videojuego existente.

ERRORES QUE NO QUIERO:
- Una espalda que es la cara tapada o un recuadro oscuro.
- Perfiles que son el frente estrechado.
- Pasos donde las piernas no se mueven.
- Proporciones realistas en vez de chibi.
- Fondo que no es magenta plano.
- Tamaños distintos entre dibujos.
- Cambios en el diseño del personaje.

Si entendiste, responde solo "Listo" y espera al primer personaje.
```

## Hojas de caminar (adjuntar `arte\referencias\personajes\bosque\<nombre>.png`)

### Tanda 1: la tribu del Bosque y las Raíces (olmo, bellota, raiz_hombre, raiz_mujer)
```
Hoja de caminar de OLMO (hombre de unos 50 años, ALTO y delgado, de movimientos lentos). Te adjunto su referencia. Detalles: barba larga castaña con hojitas enredadas, corona de ramitas, un tallo de hierba en la boca, túnica larga de fibra verde con bordados de hojas, chal de musgo sobre los hombros y la espalda, descalzo con los pies manchados de tierra. De espaldas: el chal de musgo cubriendo los hombros y el pelo largo con la corona de ramitas.
```
```
Hoja de caminar de BELLOTA (mujer de unos 25 años, delgada). Te adjunto su referencia. Detalles: pelo rizado castaño lleno de hojitas y semillas, túnica de fibra con muchas bolsitas cosidas, descalza con las rodillas manchadas de tierra y una AZADA DE HUESO larga en la mano IZQUIERDA (la hoja de la azada es de hueso, no de metal). De espaldas: el pelo rizado y las bolsitas colgando de la cintura.
```
```
Hoja de caminar de RAIZ_HOMBRE (miembro de las Raíces, hombre adulto robusto). Te adjunto su referencia. Detalles: pelo oscuro desordenado con corona de ramitas, túnica verde de fibra tejida, muñequeras de cuero, sandalias de corteza y una AZADA DE HUESO en la mano IZQUIERDA. De espaldas: la túnica verde y la corona de ramitas.
```
```
Hoja de caminar de RAIZ_MUJER (miembro de las Raíces, mujer adulta). Te adjunto su referencia. Detalles: trenzas oscuras, collar de colmillos, túnica de fibra con capa de hojas verdes grandes a la espalda, sandalias de corteza y una AZADA DE HUESO apoyada en el hombro DERECHO. De espaldas: la capa de hojas grandes y las trenzas.
```

### Tanda 2: los vecinos de Aldea Raíz (vecino_de_la_hamaca, nina_con_parasiphon, abuelo_de_las_plantas, musico)
```
Hoja de caminar de VECINO_DE_LA_HAMACA (hombre adulto barbudo y barrigón, tranquilo y con cara de sueño). Te adjunto su referencia. Detalles: una HOJA ENORME verde de sombrero, barba castaña, túnica verde de fibra sobre la barriga, descalzo. De espaldas: la hoja-sombrero tapando la cabeza.
```
```
Hoja de caminar de NINA_CON_PARASIPHON (niña pequeña, MÁS BAJA que los adultos). Te adjunto su referencia. Dibuja SOLO a la niña, SIN el dino. Detalles: dos coletas castañas atadas con flores blancas, túnica de hojas verdes y sandalias. De espaldas: las dos coletas con sus flores.
```
```
Hoja de caminar de ABUELO_DE_LAS_PLANTAS (anciano encorvado, más bajo que un adulto por la joroba). Te adjunto su referencia. Detalles: pelo y barba blancos largos con musgo verde, túnica de fibra marrón y gastada con brotes y hojitas, y una REGADERA DE CALABAZA en la mano DERECHA. De espaldas: la joroba y el pelo blanco largo.
```
```
Hoja de caminar de MUSICO (chico joven y delgado). Te adjunto su referencia. Detalles: pelo negro alborotado con corona de ramitas, túnica corta de fibra amarillo verdosa, descalzo y una FLAUTA DE HUESO en la mano DERECHA (al caminar la lleva en la mano, no tocándola). De espaldas: el pelo alborotado con la corona.
```

### Tanda 3: entrenadora de las afueras (recolectora)
```
Hoja de caminar de RECOLECTORA (mujer joven). Te adjunto su referencia. Detalles: pelo castaño, la cara pintada con rayas verdes, capa de hojas verdes, una CESTA DE CORTEZA llena de frutos a la ESPALDA y un palo de cavar en la mano DERECHA. De espaldas: la cesta de corteza con los frutos ocupa casi toda la espalda.
```

---

## PROMPT DISEÑO (personajes nuevos, paso 1, chat aparte)

```
Vas a diseñar personajes NUEVOS para un juego 2D estilo Game Boy Advance (pixel art de 16 bits). Te adjunto la referencia del estilo y personajes ya hechos del mismo juego: tus diseños tienen que verse del MISMO juego (misma escala de píxel, mismo contorno de color, misma luz y mismo nivel de detalle).

Por cada personaje que te pida, haz UNA imagen:
- El personaje de CUERPO ENTERO, de pie, de frente o en tres cuartos, en pose natural.
- Fondo MAGENTA PLANO (#FF00FF), sin suelo, sin sombra, sin texto y sin marcos.
- Proporciones de retrato (NO chibi): como los personajes adjuntos.
- El personaje ocupa el 85 % del alto de la imagen; imagen vertical 3:4.
- Pixel art nítido: píxeles cuadrados y grandes, sin difuminado, contorno de 1 píxel de color oscuro (no negro puro), luz desde arriba a la izquierda.
- Edad de Hielo: humanos primitivos con rasgos un poco neandertales (frente baja, cejas marcadas, nariz ancha). Nada de metal, vidrio, plástico ni ropa moderna.
- Ropa del BOSQUE: túnicas de fibra tejida, capas de hojas grandes, sandalias de corteza, coronas de ramitas y semillas ensartadas. Colores verde musgo, marrón y ocre.
- No copies personajes de ningún videojuego existente.

Responde "Listo" y espera al primero.
```

Uno por mensaje (para Rufina y Harry adjunta también su versión de la tundra, `arte\referencias\personajes\tundra\rufina_tundra.png` y `harry_tundra.png`):

```
RUFINA_BOSQUE: es la MISMA mujer de "rufina_tundra.png" (misma cara, mismo pelo, misma edad y mismo cuerpo), la curandera que cura a los dinos gratis, pero vestida para el BOSQUE: túnica de fibra blanca con hojas rojas cosidas y un poncho rojo encima. Lleva su bolsa de remedios de siempre.
```
```
HARRY_BOSQUE: es el MISMO hombre de "harry_tundra.png" (misma cara, misma barba, misma edad y mismo cuerpo), el hechicero que vende objetos, pero vestido para el BOSQUE: túnica verde de hojas y fibras, con un chal blanco de lana. Conserva sus amuletos y su bastón de siempre.
```
```
GUERRERO_DEL_BOSQUE: guerrero de la tribu del Bosque (la del jefe Olmo), hombre adulto fuerte y tranquilo. Túnica verde de fibra, corona de ramitas, ESCUDO REDONDO DE CORTEZA en el brazo izquierdo y BASTÓN LARGO de madera en la mano derecha. Sandalias de corteza.
```
```
GUERRERA_DEL_BOSQUE: guerrera de la tribu del Bosque (la del jefe Olmo), mujer adulta ágil. Túnica verde de fibra, corona de ramitas sobre el pelo trenzado, ESCUDO REDONDO DE CORTEZA en el brazo izquierdo y BASTÓN LARGO de madera en la mano derecha. Sandalias de corteza.
```

### Paso 2 de los nuevos (cuando el autor apruebe cada diseño)
En el chat de hojas (con el PROMPT BASE), adjunta el diseño aprobado y escribe:

```
Hoja de caminar de <NOMBRE>. Te adjunto su diseño. Detalles: <la descripción de su diseño, copiada de arriba>.
```

## Al terminar
Avisar a la sesión de código. Ella corta las hojas a 24×32, hace las versiones HD y los retratos de combate, y lo revisa todo en el juego.
