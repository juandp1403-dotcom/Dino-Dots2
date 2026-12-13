# Prompts para Gemini: iconos de objetos (Hito 9, Paso del Glaciar)

Preparados el 2026-12-13. No se commitean.

## Qué hace falta
Los iconos de la mochila de estos 4 objetos son provisionales (hechos por código). Hay que reemplazarlos:
- `hoja_calmante`: Hoja calmante (cura la parálisis).
- `unguento_caliente`: Ungüento caliente (cura la congelación).
- `antidoto`: Antídoto (cura el veneno).
- `colmillo_hielo`: Colmillo de hielo (trofeo de Nevra, objeto clave).

Opcional: `craneo_suelo`, el cráneo del suelo que guarda objetos en la cueva (ahora sale del dibujo de la Sala de los cráneos).

## Formato que debe salir de Gemini
- Una imagen por objeto, cuadrada (1:1, por ejemplo 1024×1024).
- Fondo magenta plano #FF00FF, sin suelo ni sombra.
- Un solo objeto centrado que ocupe unas 3/4 partes.
- Pixel art de icono pequeño, ampliado.
- La sesión de código lo recorta y lo reduce después (16 px en el juego, 64 px en HD).

## Dónde guardar
Carpeta: `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\objetos\`. Créala si no existe.

Nombres: `hoja_calmante.png`, `unguento_caliente.png`, `antidoto.png`, `colmillo_hielo.png` y, si se hace, `craneo_suelo.png`.

## Cómo ejecutarlos
1. Abre un chat de Gemini nuevo.
2. Pega el PROMPT BASE y adjunta `C:\Users\ASUS\Documents\Dino-Dots2\arte\referencias\objetos\iconos_referencia.png` (los iconos que ya están en el juego) y `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Referencia de Graficos.jpg`.
3. Envía un mensaje por objeto con su prompt.
4. Revisa cada resultado antes de guardarlo:
   - fondo magenta plano;
   - un solo objeto;
   - contorno oscuro grueso;
   - sin vidrio ni metal;
   - que se entienda en pequeño.

   Si falla, pide que lo repita diciendo qué está mal.

---

## PROMPT BASE

```
Vas a dibujar ICONOS DE OBJETOS para la mochila de un juego 2D estilo Game Boy Advance (pixel art de 16 bits, como los RPG clásicos de esa consola). El mundo es PREHISTÓRICO: todo está hecho de barro, madera, hueso, cuero, fibra, piedra y plantas. NO hay vidrio, NI metal, NI plástico, NI etiquetas con letras.

Te adjunto:
1) "iconos_referencia.png": iconos que YA están en el juego (Poción, Superpoción, Hierba Med., Ámbar, Red y Leña). Copia EXACTAMENTE su estilo: contorno oscuro grueso de 1 píxel, pocos colores por objeto, sombreado simple con la luz arriba a la izquierda, formas grandes y claras que se entiendan muy pequeñas.
2) "Referencia de Graficos.jpg": el estilo gráfico general del juego.

En cada mensaje te pediré UN objeto. Haz UNA imagen por mensaje, solo de ese objeto.

FORMATO OBLIGATORIO:
- Imagen CUADRADA (1:1, por ejemplo 1024×1024).
- Fondo MAGENTA PLANO (#FF00FF) en toda la imagen: sin degradados, sin suelo, sin sombra proyectada, sin texto, sin marcos, sin cuadrícula.
- UN solo objeto, centrado, que ocupe unas 3/4 partes de la imagen.
- Que parezca un icono de 32×32 píxeles ampliado: píxeles grandes y nítidos, sin antialiasing, sin brillos difusos ni efectos de luz suaves.
- Vista de 3/4 desde arriba, como los iconos de referencia.
- El objeto no puede usar el color magenta.
```

---

## 1. HOJA_CALMANTE

```
Objeto: HOJA CALMANTE, una cura que quita la PARÁLISIS (cuando el dino queda rígido por una descarga eléctrica).
Dibuja un pequeño atado de DOS O TRES HOJAS ANCHAS Y SUAVES, de color verde menta pálido con un toque azulado, con las nervaduras marcadas en verde más claro. Están atadas por el tallo con un cordel de fibra marrón. Sobre la hoja de delante hay una gota de rocío celeste.
Tiene que verse distinta de la Hierba Med. de la referencia: aquí no hay raíz ni bulbo, solo hojas anchas, planas y de color más frío y calmado.
```

## 2. UNGUENTO_CALIENTE

```
Objeto: UNGÜENTO CALIENTE, una cura que quita la CONGELACIÓN.
Dibuja un CUENCO PEQUEÑO Y BAJO de barro cocido (marrón rojizo), más pequeño y más hondo que el de la Poción de la referencia, lleno de una pasta espesa de color NARANJA intenso con vetas rojas. Encima de la pasta hay dos o tres semillas o trocitos de raíz picante. Salen DOS hilos cortos de vapor blanco que suben ondulando. Una tira de cuero amarrada alrededor del borde del cuenco.
Tiene que parecer algo caliente y espeso que se unta, no un líquido para beber.
```

## 3. ANTIDOTO

```
Objeto: ANTÍDOTO, una cura que quita el VENENO.
Dibuja un FRASCO HECHO CON UN CUERNO hueco pequeño (color hueso claro, con anillos marcados), de pie, tapado con un tapón de madera, con un cordel de cuero colgando del cuello. Por una ventanita tallada en el cuerno se ve un líquido VERDE AZULADO brillante (turquesa). Atada al cuello va una hojita verde pequeña.
Debe verse limpio y "bueno", lo contrario de algo venenoso: nada morado, nada de calaveras.
```

## 4. COLMILLO_HIELO

```
Objeto: COLMILLO DE HIELO, el TROFEO de la tribu del hielo que entrega su jefa al ser vencida (como una medalla).
Dibuja UN COLMILLO GRANDE y curvo (de lobo gigante), en diagonal, de color blanco marfil. La punta se vuelve HIELO azul translúcido, con dos o tres cristales de escarcha pequeños pegados. En la base lleva un cordón de cuero marrón enrollado con UNA cuenta de piedra azul y una plumita blanca colgando.
Tiene que verse valioso y ceremonial, no un arma: nada de mango ni de hoja de cuchillo.
```

## 5. CRANEO_SUELO (opcional)

```
Objeto: un CRÁNEO HUMANO MUY VIEJO tirado en el suelo de una cueva helada. Dentro guarda objetos que el jugador encuentra.
Dibújalo de 3/4 mirando un poco hacia abajo a la izquierda, color hueso amarillento gastado, con las cuencas de los ojos oscuras, sin mandíbula inferior, con una grieta pequeña en la frente y un poco de escarcha blanca encima. NO debe dar miedo: es un resto antiguo, sencillo y limpio, como un objeto del suelo de un RPG.
Esta vez el formato es el de un OBJETO DEL MAPA, no de la mochila: el mismo fondo magenta y el mismo estilo de contorno, pero visto desde arriba como los objetos del suelo de "Referencia de Graficos.jpg".
```
