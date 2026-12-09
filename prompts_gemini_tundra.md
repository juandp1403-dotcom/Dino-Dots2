# Prompts para Gemini: personajes de la tundra (Hito 6)

Preparados por la sesión de código (2026-12-08). No se commitean.

## Qué hace falta y por qué
- Las hojas de caminar que hizo Codex en `arte/referencias/personajes/tundra/*_caminar.png` NO sirven: la espalda es un recuadro oscuro pegado, los lados son el frente estrechado, los pasos no mueven las piernas, no son chibi. Hay que rehacerlas con Gemini.
- Los 7 personajes nuevos de Codex (rectángulos) tampoco sirven: hay que diseñarlos.
- YA ESTÁN HECHOS (no repetir): las hojas de `jugador` y `jugadora` (en `assets/sprites/personajes/`) y los retratos de combate de rival_chico, nevra, brasa, chispa, hollin, pastor_de_mamuts, cazadora_de_paso y guardian_del_glaciar (en `assets/sprites/personajes/retratos/`).

## Formato que necesita el juego (lo que debe salir de Gemini)
- Hoja de caminar: UNA imagen por personaje, vertical 3:4 (p. ej. 1536×2048), **fondo magenta plano #FF00FF**, 12 dibujos en cuadrícula invisible de **3 columnas × 4 filas**.
  - Filas: 1 = mirando abajo (frente), 2 = mirando arriba (espalda), 3 = mirando a la izquierda (perfil), 4 = mirando a la derecha (perfil).
  - Columnas: 1 = quieto, 2 = paso pierna izquierda adelante, 3 = paso pierna derecha adelante.
  - Todos del mismo tamaño, pies a la misma altura por fila, chibi (unas 2,5 cabezas).
  - Modelo exacto del formato: `C:\Users\ASUS\Documents\Dino-Dots2\arte\jugador\jugador_caminar.jpg`.
- Diseño de personaje nuevo: una imagen vertical 3:4, cuerpo entero, fondo magenta plano, proporciones de retrato (no chibi).
- La sesión de código corta y reduce todo después (24×32 por cuadro y retratos de 88 px). No hay que reducir nada a mano.

## Dónde guardar
Carpeta: `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Pj tundra\caminar\`
- Hojas: `<nombre>_caminar.png` (p. ej. `rival_chico_caminar.png`, `pescadora_del_hielo_caminar.png`).
- Diseños de los nuevos: `<nombre>.png` (p. ej. `cazador.png`).
- `<nombre>` es el que va en MAYÚSCULAS en cada prompt, en minúsculas.

## Cómo ejecutarlos
1. Un chat de Gemini NUEVO por tanda (en chats largos Gemini cambia los diseños).
2. Al iniciar cada chat de hojas: pegar el PROMPT BASE y adjuntar `C:\Users\ASUS\Documents\Dino-Dots2\arte\jugador\jugador_caminar.jpg` y `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Referencia de Graficos.jpg`.
3. Luego un mensaje por personaje: adjuntar su referencia `C:\Users\ASUS\Documents\Dino-Dots2\arte\referencias\personajes\tundra\<nombre>.png` y pegar su prompt.
4. Revisar cada resultado antes de guardarlo: espalda dibujada (sin cara ni recuadro), perfiles de verdad, piernas que se mueven, fondo magenta plano, objetos en la misma mano. Si falla, pedir que lo repita indicando el error.
5. Los 7 nuevos: primero el diseño (chat aparte con el PROMPT DISEÑO). **El autor debe aprobar cada diseño** antes de pedir su hoja de caminar (paso 2).

---

## PROMPT BASE (al iniciar cada chat de hojas)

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
- Es la Edad de Hielo con humanos primitivos (rasgos un poco neandertales: frente baja, cejas marcadas, nariz ancha). Solo materiales de la época: pieles, cuero, hueso, colmillo, fibra, piedra y madera. Nada de metal, vidrio, plástico, cremalleras, botones modernos ni telas modernas.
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

## Prompts por personaje (adjuntar su referencia `arte\referencias\personajes\tundra\<nombre>.png`)

### Tanda 1: Pueblo Velecium

```
Hoja de caminar de RIVAL_CHICO (adolescente, 15-16 años, altura normal de adulto joven). Te adjunto su referencia. Detalles que deben verse en las 4 direcciones: pelo negro de punta desordenado, sonrisa confiada, abrigo corto de piel gris con la capucha torcida, un guante sin dedos y la otra mano desnuda (perdió un guante), bolsa de cuero abierta, pantalón y botas de piel. De espaldas: la capucha caída y torcida y el pelo de punta por detrás.
```
```
Hoja de caminar de MADRE (mujer adulta, alta y fuerte). Te adjunto su referencia. Detalles: dos trenzas largas castañas con mechones grises, una aguja de hueso clavada en el pelo, abrigo de piel marrón hasta las rodillas con remiendos de otros colores. De espaldas: las dos trenzas cayendo por la espalda y la aguja en el pelo.
```
```
Hoja de caminar de FARMSWORTH (hombre mayor, bajito y barrigón, más bajo que la madre). Te adjunto su referencia. Detalles: calvo arriba con melena blanca y rizada a los lados, barba blanca, "gafas" de dos anillos de hueso SIN cristal, chaleco de piel con muchos bolsillos y plumas, barriga visible, sandalias con calcetines de lana. De espaldas: la calva rodeada de rizos blancos. De perfil: la barriga y los anillos de hueso delante del ojo.
```
```
Hoja de caminar de TIPO_RARO (joven larguirucho). Te adjunto su referencia. Detalles: pelo pelirrojo de punta, sonrisa enorme a la que le falta un diente, abrigo de piel DEMASIADO grande con las mangas enrolladas, tres colmillos colgados al cuello, piernas flacas. De espaldas: el abrigo enorme que le llega casi a las rodillas.
```

### Tanda 2: servicios y tribu del Hielo (referencias: rufina_tundra, harry_tundra, nevra, nina_del_hielo)

```
Hoja de caminar de RUFINA_TUNDRA (mujer adulta, baja y ancha). Te adjunto su referencia. Detalles: moño gris alto atravesado por DOS huesos finos, mejillas rojas, cara redonda y alegre, abrigo blanco con franjas ROJAS, delantal de cuero con bolsitas de hierbas y un cuenco de piedra colgado al cinto. Colores rojo y blanco muy claros. De espaldas: el moño con los dos huesos cruzados.
```
```
Hoja de caminar de HARRY_TUNDRA (hombre alto y flaco, algo encorvado). Te adjunto su referencia. Detalles: un CRÁNEO de dinosaurio con cúpula como sombrero, barba larga negra con cuentas, cejas enormes, capa blanca con forro VERDE, collares de frasquitos y un bastón de madera retorcida con una piedra VERDE en la punta, siempre en la MISMA mano. De espaldas: el cráneo-sombrero visto desde atrás y la capa blanca.
```
```
Hoja de caminar de NEVRA (mujer adulta, alta y ancha de hombros: la líder). Te adjunto su referencia. Detalles: capucha de LOBO BLANCO con la cabeza del lobo encima de la suya, pelo blanco corto, dos rayas AZULES pintadas en cada mejilla, brazaletes de marfil, collar de colmillos, falda de piel y botas altas con garras de hueso. De espaldas: la piel de lobo blanco cayendo como capa. De perfil: el hocico del lobo sobre su frente.
```
```
Hoja de caminar de NINA_DEL_HIELO (NIÑA pequeña, más baja que los adultos). Te adjunto su referencia. Detalles: capucha blanca de piel con borde peludo, dos rayas azules en las mejillas, abrigo blanco grueso, botas de piel. De espaldas: la capucha blanca redonda.
```

### Tanda 3: los Tizones y el pastor (referencias: brasa, chispa, hollin, pastor_de_mamuts)

```
Hoja de caminar de BRASA (joven GRANDE y torpe). Te adjunto su referencia. Detalles: corona de ramas medio quemadas, cara tiznada de hollín, barba, cejas chamuscadas, tres abrigos de piel oscura uno encima de otro y un HAZ DE LEÑA atado a la espalda (siempre a la espalda: de frente asoma por encima de los hombros, de espaldas se ve entero, de perfil sobresale por detrás). Humito saliendo de la ropa.
```
```
Hoja de caminar de CHISPA (chica PEQUEÑA y nerviosa, de la estatura de una niña). Te adjunto su referencia. Detalles: pelo NARANJA de punta, un pedernal colgado del cuello, túnica corta de piel, piernas y brazos flacos, expresión inquieta. De espaldas: el pelo naranja de punta por detrás.
```
```
Hoja de caminar de HOLLIN (chico joven gordito y bajito, más bajo que Brasa). Te adjunto su referencia. Detalles: gorro de piel, cara negra de hollín, abrigo marrón y una MANTA larga que arrastra por el suelo detrás de él. De espaldas y de perfil se ve la manta arrastrando.
```
```
Hoja de caminar de PASTOR_DE_MAMUTS (hombre ENORME, el más grande). Te adjunto su referencia. Detalles: abrigo de piel de mamut peluda marrón, barba, y un CAYADO largo de madera con la punta curva en la MISMA mano siempre. El cayado se ve entero, sin cortar.
```

### Tanda 4: Deshielo y Colmillo Blanco (referencias: viejo_pescador, guardian_del_glaciar, cazadora_de_paso, vecino_de_la_salida)

```
Hoja de caminar de VIEJO_PESCADOR (anciano encorvado). Te adjunto su referencia. Detalles: gorro y abrigo gris de piel, barba blanca, una CAÑA de pescar de hueso en la MISMA mano siempre y una cesta de fibra en la otra. Camina despacio y encorvado.
```
```
Hoja de caminar de GUARDIAN_DEL_GLACIAR (hombre mayor y robusto). Te adjunto su referencia. Detalles: armadura de PLACAS DE HUESO sobre pieles, capucha, barba gris y una LANZA de colmillo larga en la MISMA mano siempre, entera y sin cortar. De espaldas: las placas de hueso en la espalda.
```
```
Hoja de caminar de CAZADORA_DE_PASO (mujer joven). Te adjunto su referencia. Detalles: capa de lobo BLANCO con la cabeza del lobo como capucha, un ARCO de hueso en la MISMA mano siempre, carcaj a la espalda, botas de piel. De espaldas: la piel de lobo y el carcaj.
```
```
Hoja de caminar de VECINO_DE_LA_SALIDA (hombre corpulento). Te adjunto su referencia. Detalles: capa gris de piel, barba, y una LANZA de hueso larga en la MISMA mano siempre, entera.
```

### Tanda 5: vecinos de Velecium (referencias: vecina_tejedora, nino_con_mocos)

```
Hoja de caminar de VECINA_TEJEDORA (anciana). Te adjunto su referencia. Detalles: trenzas grises, abrigo blanco de piel, y un pequeño TELAR de huesos con lana blanca en las manos (lo lleva delante, en las dos manos). De espaldas: las trenzas grises.
```
```
Hoja de caminar de NINO_CON_MOCOS (NIÑO pequeño, el más bajo). Te adjunto su referencia. Detalles: gorro con OREJERAS ENORMES de piel, abrigo blanco, un moco en la nariz y un PALO en la MISMA mano siempre. De espaldas: el gorro de orejeras visto desde atrás.
```

---

## PROMPT DISEÑO (personajes nuevos, paso 1, chat aparte)

Adjuntar: `Referencia de Graficos.jpg` y, como muestra del estilo, `arte\referencias\personajes\tundra\nevra.png` y `jugadora.png`.

```
Vas a diseñar personajes NUEVOS para un juego 2D estilo Game Boy Advance (pixel art de 16 bits). Te adjunto la referencia del estilo y personajes ya hechos del mismo juego: tus diseños tienen que verse del MISMO juego (misma escala de píxel, mismo contorno de color, misma luz y mismo nivel de detalle).

Por cada personaje que te pida, haz UNA imagen:
- El personaje de CUERPO ENTERO, de pie, de frente o en tres cuartos, en pose natural.
- Fondo MAGENTA PLANO (#FF00FF), sin suelo, sin sombra, sin texto y sin marcos.
- Proporciones de retrato (NO chibi): como los personajes adjuntos.
- El personaje ocupa el 85 % del alto de la imagen; imagen vertical 3:4.
- Pixel art nítido: píxeles cuadrados y grandes, sin difuminado, contorno de 1 píxel de color oscuro (no negro puro), luz desde arriba a la izquierda.
- Edad de Hielo: humanos primitivos con rasgos un poco neandertales (frente baja, cejas marcadas, nariz ancha, cuerpo robusto). Solo pieles, cuero, hueso, colmillo, fibra, piedra y madera. Nada de metal, vidrio, plástico ni ropa moderna.
- Ropa de la TUNDRA: pieles gruesas con el pelo hacia dentro, capuchas con orejeras, botas altas de piel, guantes sin dedos. Colores blanco, gris y marrón claro. Adornos de colmillos, huesitos y cuentas de hueso.
- No copies personajes de ningún videojuego existente.

Responde "Listo" y espera al primero.
```

Uno por mensaje (para RIVAL_CHICA adjuntar también `jugadora.png`):

```
RIVAL_CHICA (adolescente de 15-16 años). Te adjunto "jugadora.png": la rival es ESTA MISMA CHICA (misma cara, mismo pelo negro en trenza gruesa con cuenta de hueso, mismo abrigo gris con borde de piel blanca, misma bolsa cruzada, mismas botas), pero DESORDENADA y confiada: la trenza medio deshecha con mechones sueltos, la capucha torcida, un guante perdido (una mano desnuda), la bolsa abierta y una sonrisa burlona con una mano en la cadera.
```
```
CAZADOR (entrenador de la tundra, hombre joven y robusto): capucha de piel gris con orejeras, abrigo de piel gris y marrón claro, guantes sin dedos, una LANZA corta de hueso en la mano derecha, un collar con un colmillo grande y botas altas. Expresión decidida.
```
```
NINO_DE_LA_TRIBU (niño pequeño de unos 8 años, entrenador): abrigo blanco de piel con borde peludo, collar de cuentas de hueso, pelo castaño despeinado asomando bajo una capucha bajada, cara pícara con una sonrisa traviesa y las manos en puño, listo para luchar.
```
```
PESCADORA_DEL_HIELO (mujer adulta, entrenadora): abrigo gris de piel con capucha, un ARPÓN de hueso en la mano derecha, una RED de fibra enrollada colgada al hombro izquierdo, un pez colgando del cinturón, botas altas. Cara curtida por el frío.
```
```
GUERRERO_DEL_HIELO (hombre adulto, guerrero de la tribu del Hielo): capa de piel de lobo GRIS (sin cabeza de lobo), pelo blanco corto, dos rayas AZULES pintadas en cada mejilla, brazaletes de marfil, una LANZA de colmillo en la mano derecha, botas altas con garras de hueso. Postura firme.
```
```
GUERRERA_DEL_HIELO (mujer adulta, guerrera de la tribu del Hielo): capa de piel de lobo GRIS (sin cabeza de lobo), pelo blanco recogido en una coleta alta, dos rayas AZULES en cada mejilla, un ESCUDO redondo pequeño de hueso y piel en el brazo izquierdo, un garrote de hueso en la mano derecha, botas altas con garras de hueso.
```
```
EXPLORADOR (hombre adulto, explora cuevas heladas): mochila grande de pieles a la espalda, una CUERDA de fibra enrollada cruzada en el pecho, un bastón de madera en la mano derecha, una antorcha apagada colgada de la mochila, gorro de piel con orejeras y barba corta. Aspecto aventurero y cansado.
```

### Paso 2 de los nuevos (cuando el autor apruebe cada diseño)
En el chat de hojas (con el PROMPT BASE), adjuntar el diseño aprobado y escribir:

```
Hoja de caminar de <NOMBRE>. Te adjunto su diseño. Detalles: <la descripción de su diseño, copiada de arriba>.
```

## Al terminar
Avisar a la sesión de código: corta las hojas a 24×32, saca los retratos de los 7 nuevos desde su diseño y lo revisa todo antes de meterlo al juego. El Hito 6 no empieza hasta que el autor lo diga.
