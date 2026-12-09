# Prompts para Gemini: mapas y fondos de combate de la tundra (Hito 6)

Preparados por la sesión de código (2026-12-09). No se commitean.

## Qué hace falta
- **9 pantallas del mapa** (vista desde arriba, como el resto del juego) y **4 fondos de combate**.
- Sin ellas el capítulo se puede programar, pero no se puede ver: el autor rechazó los fondos pintados con código.

## Formato (obligatorio)
**Pantallas del mapa:**
- Una imagen por pantalla, horizontal **3:2**, por ejemplo **960×640**. El juego la reduce a 240×160 (15×10 casillas de 16 px).
- Vista **cenital con un poco de perspectiva**, como el modelo adjunto.
- **Sin personajes, sin dinos, sin texto, sin interfaz y sin marcos.**
- Las posiciones de cada prompt usan una cuadrícula de **15 columnas (0 a 14, de izquierda a derecha) × 10 filas (0 a 9, de arriba abajo)**. Hay que respetar sobre todo **dónde están las salidas** y los **caminos**: con eso se ponen las colisiones.
- **Las 3 filas de abajo (7, 8, 9) las tapa a veces la caja de texto:** no pongas ahí nada importante que no sea camino o decorado.

**Fondos de combate:**
- Horizontal 3:2 (960×640). Vista lateral de combate estilo GBA: cielo o techo arriba, horizonte con el paisaje y suelo abajo.
- Llevan **dos plataformas ovaladas de tierra o nieve pisada** donde se paran los dinos:
  - la del rival, a la derecha y arriba (centro en x = 77 %, y = 45 % de la imagen, ancho 38 % y alto 13 %);
  - la del jugador, a la izquierda y abajo (centro en x = 24 %, y = 68 %, ancho 43 % y alto 14 %).
- Sin dinos, sin personajes, sin texto y sin interfaz.

## Cómo ejecutarlos
1. Un chat de Gemini nuevo. Pegar el **PROMPT BASE MAPAS** y adjuntar estos modelos de estilo, que son mapas que el autor ya aprobó:
   - `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Gemini_Generated_Image_ndyc9tndyc9tndyc.jpg` (aldea);
   - `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Referencia de Graficos.jpg`.
2. Un mensaje por pantalla con su prompt.
3. Los fondos de combate, en otro chat con el **PROMPT BASE COMBATE**, adjuntando `C:\Users\ASUS\Documents\Dino-Dots2\assets\sprites\ui\combate_nivel_1_guanaco.png` como modelo.
4. Guardar en `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion\Mapas tundra\` con el nombre indicado.
5. Revisar cada imagen antes de guardarla: salidas en su sitio, sin personajes, sin texto, nieve y paleta de tundra, mismo estilo que el modelo.

---

## PROMPT BASE MAPAS
```
Vas a dibujar PANTALLAS DE MAPA para un juego 2D estilo Game Boy Advance (pixel art de 16 bits, vista desde arriba con un poco de perspectiva, como los RPG clásicos de esa consola). Te adjunto un mapa ya aprobado del mismo juego (la aldea) y la referencia de estilo: tu mapa tiene que verse del MISMO juego (mismo tamaño de píxel, mismo contorno de color, misma luz, mismo detalle y la misma escala de objetos: una tienda ocupa unas 2×2 casillas y un árbol 1×2).

El juego ocurre en la EDAD DE HIELO: tribus primitivas que viven en cuevas y tiendas de pieles. Solo hay pieles, hueso, colmillos de mamut, madera, piedra, fibra y fuego. Nada de metal, vidrio, casas modernas, carteles con letras ni objetos modernos.

ESTA ZONA ES LA TUNDRA: nieve blanca azulada, rocas grises, pinos escarchados y arbustos secos con nieve. La hierba alta es HIERBA ALTA NEVADA: matas altas de hierba pálida con nieve encima, claramente distinta del suelo para que el jugador sepa dónde salen dinos salvajes. Los caminos son de nieve pisada o tierra con escarcha.

FORMATO DE CADA IMAGEN:
- Horizontal 3:2 (960×640). Es UNA pantalla de 15 casillas de ancho × 10 de alto (cada casilla = 64×64 px de la imagen).
- SIN personajes, SIN animales, SIN dinos, SIN texto, SIN interfaz y SIN marcos.
- Te diré dónde va cada cosa con coordenadas de casilla: columna 0-14 (de izquierda a derecha) y fila 0-9 (de arriba abajo). Respeta sobre todo las SALIDAS y los CAMINOS.
- Los bordes de la pantalla están cerrados (rocas, pinos, paredes de nieve) salvo donde te diga que hay una salida.

Si entendiste, responde solo "Listo" y espera la primera pantalla.
```

## Pantallas (un mensaje cada una)

**1 · `velecium_cueva.png`: interior de la cueva del jugador**
```
Pantalla: INTERIOR de una cueva-casa de piedra en la montaña (la casa del protagonista). Suelo de roca lisa con pieles en el suelo. Paredes de roca alrededor (filas 0-1 y columnas 0-1 y 13-14 son pared). En la pared del fondo (filas 0-1, columnas 4-10) hay PINTURAS RUPESTRES de dinosaurios en ocre y rojo. Una cama de pieles en las columnas 2-4, filas 2-3. Una FOGATA encendida con piedras alrededor en la columna 9-10, fila 4, con un tronco para sentarse al lado. Cestas de fibra y huesos colgados en la columna 12, filas 2-3. SALIDA: una abertura de luz en la parte de abajo, columna 7, fila 9 (el suelo sigue hasta el borde de abajo solo ahí).
```

**2 · `velecium.png`: Pueblo Velecium, exterior**
```
Pantalla: PUEBLO VELECIUM, un pueblo en una LADERA NEVADA de la montaña. Arriba (filas 0-1) la pared de la montaña con rocas y nieve. Entrada de la CUEVA del jugador (una boca oscura en la roca) en la columna 3, fila 2. Otras dos cuevas-casa más pequeñas en las columnas 0-1 fila 2 y columna 11 fila 2. Una TIENDA GRANDE de pieles (la del profesor, más grande que las normales: 3×2 casillas) en las columnas 10-12, filas 4-5, con la entrada en la columna 11, fila 5. En el centro, columna 7, fila 4, una HOGUERA GRANDE casi apagada (solo brasas, rodeada de piedras). En la esquina superior derecha (columnas 13-14, filas 0-2) un MIRADOR: un saliente de roca con vista al valle nevado. Pinos escarchados en los bordes. Un camino de nieve pisada que baja desde la cueva del jugador hasta la hoguera y sigue hacia abajo por la columna 7 hasta el borde inferior. SALIDA: abajo, columna 7, fila 9 (el camino sale de la pantalla por ahí).
```

**3 · `velecium_tienda.png`: interior de la tienda del profesor Farmsworth**
```
Pantalla: INTERIOR de una TIENDA GRANDE de pieles (vista desde arriba: las paredes de piel tensas por postes de madera alrededor, filas 0-1 y columnas 0-1 y 13-14). Suelo de tierra con pieles. HUESOS y CRÁNEOS de dinosaurio colgados en las paredes. Una MESA baja de madera y piedra en las columnas 6-8, fila 3, con TRES REDES de fibra enrolladas encima, una al lado de otra. DIBUJOS de dinos en pieles clavadas en la pared del fondo. Montones de pieles y cestas con plumas y carboncillos en las columnas 2-3, filas 2-4. SALIDA: la abertura de la tienda abajo, columna 7, fila 9.
```

**4 · `deshielo.png`: Campamento del Deshielo**
```
Pantalla: CAMPAMENTO DEL DESHIELO, un alto en el camino en la tundra abierta (no es un pueblo). Un camino de nieve pisada entra por ARRIBA en la columna 7, fila 0, baja hasta la fila 5 y gira hacia la DERECHA hasta salir por el borde derecho en la fila 5 (columnas 8-14). Justo al bajar de la entrada, en las filas 1-2 y columnas 5-9, un PARCHE DE HIERBA ALTA NEVADA que cruza el camino (hay que pasar por él). A la izquierda, en las columnas 1-2, filas 3-4, una TIENDA de pieles ROJA Y BLANCA (franjas) con una HOGUERA encendida delante (columna 3, fila 5). A la derecha, en las columnas 10-11, filas 2-3, una TIENDA de pieles VERDE Y BLANCA. Un PARCHE GRANDE de hierba alta nevada en las columnas 1-5, filas 6-8. En la esquina inferior derecha (columnas 10-14, filas 7-9) la ORILLA de un LAGO HELADO, con un AGUJERO de pesca redondo en el hielo (columna 12, fila 8) y un PARCHE PEQUEÑO de hierba alta nevada en la orilla (columnas 9-10, filas 7-8). Pinos escarchados y rocas en los bordes. SALIDAS: arriba en la columna 7 y a la derecha en la fila 5.
```

**5 · `barranco.png`: Barranco Humeante**
```
Pantalla: BARRANCO HUMEANTE, un barranco estrecho entre paredes de roca oscura, con HUMO NEGRO que sube y manchas de hollín en la nieve. Paredes de roca arriba (filas 0-1) y abajo (filas 8-9). Un camino entra por la IZQUIERDA en la fila 5 (columna 0) y sale por la DERECHA en la fila 5 (columna 14). Arriba, en el centro (columnas 6-8, filas 2-3), una HOGUERA ENORME encendida rodeada de MONTONES DE LEÑA apilada (la guarida de una banda que roba leña), con humo negro. Dos PARCHES DE HIERBA ALTA NEVADA (un poco grisácea por la ceniza), uno a cada lado del camino: columnas 1-4, filas 3-4 (el más grande, junto a unas rocas grandes) y columnas 10-13, filas 6-7. SALIDAS: izquierda y derecha, fila 5.
```

**6 · `colmillo_blanco.png`: Campamento Colmillo Blanco (pueblo de la tribu del Hielo)**
```
Pantalla: CAMPAMENTO COLMILLO BLANCO, el pueblo de la tribu del Hielo. En el centro, un LAGO HELADO grande (columnas 5-10, filas 3-6) y sobre el hielo un CÍRCULO marcado en el hielo (anillo de piedras o líneas talladas) en las columnas 7-8, filas 4-5: ahí se lucha contra la líder. Alrededor del lago, cuatro TIENDAS de pieles blancas y grises (columnas 1-2 fila 2; columnas 1-2 fila 6; columnas 12-13 fila 6; columnas 12-13 fila 2). ARCOS hechos con dos COLMILLOS DE MAMUT cruzados a la entrada (columna 0-1, fila 4) y junto a la cueva. Una HOGUERA grande APAGADA (solo ceniza y troncos fríos) en la columna 3, fila 4. Arriba a la derecha (columnas 11-13, filas 0-1) la entrada de una CUEVA DE HIELO azul en la pared del glaciar, con la boca en la columna 12, fila 1. Camino de nieve pisada que entra por la IZQUIERDA en la fila 4, rodea el lago por arriba y llega a la cueva. SALIDAS: izquierda en la fila 4 y la cueva de hielo en la columna 12, fila 1.
```

**7 · `glaciar_1.png`: Paso del Glaciar, entrada**
```
Pantalla: INTERIOR de una CUEVA DE HIELO azul. Paredes de hielo con GRIETAS que dejan pasar la luz (bordes de la pantalla). El suelo es HIELO LISO y brillante (resbaladizo) en casi toda la sala, con algunas ROCAS sueltas grises sobre el hielo (columnas 4 fila 3, 10 fila 2, 6 fila 6, 11 fila 5, 2 fila 7). Una franja de grava (suelo no resbaladizo) en la fila 8 a lo ancho. Dos PARCHES DE ESCARCHA (hierba helada) en las columnas 1-2 filas 5-6 y columnas 12-13 filas 7-8. Dos montoncitos de huesos en los rincones. SALIDAS: abajo en la columna 7, fila 9 y arriba en la columna 7, fila 0 (un túnel de hielo).
```

**8 · `glaciar_2.png`: Paso del Glaciar, sala de los cráneos**
```
Pantalla: SALA DE LOS CRÁNEOS dentro de la cueva de hielo: los restos de un REFUGIO antiguo. Paredes de roca y hielo; en la pared del fondo (filas 0-1, columnas 3-11) PINTURAS RUPESTRES de humanos y dinosaurios huyendo de la LAVA (en rojo y ocre, sin letras). Restos de un refugio de piedras y troncos caídos en las columnas 2-4, filas 2-3. Varios CRÁNEOS HUMANOS de piedra en el suelo (solo decoración, pequeños). Suelo de roca con escarcha. Dos PARCHES DE ESCARCHA en las columnas 10-12, filas 3-4 y columnas 2-3, filas 6-7. SALIDAS: abajo en la columna 7, fila 9 y arriba en la columna 7, fila 0.
```

**9 · `glaciar_3.png`: Paso del Glaciar, salida**
```
Pantalla: SALIDA de la cueva de hielo: el HIELO SE DERRITE. Arriba de la pantalla (filas 0-2) se abre la boca de la cueva y entra LUZ VERDE del bosque (se ven helechos y musgo verde en la boca, columnas 5-9). El hielo de abajo está agrietado y con charcos de agua que gotean; arroyuelos que bajan entre las rocas. Paredes de hielo y roca en los lados. Un camino de grava sube por el centro (columna 7) desde abajo hasta la boca. Dos PARCHES DE ESCARCHA: columnas 2-3 filas 4-5 y columnas 11-12 filas 5-6. SALIDAS: abajo en la columna 7, fila 9 y arriba en la columna 7, fila 0 (hacia el bosque).
```

---

## PROMPT BASE COMBATE
```
Vas a dibujar FONDOS DE COMBATE para un juego 2D estilo Game Boy Advance (pixel art de 16 bits). Te adjunto un fondo ya aprobado del mismo juego: copia su composición, su estilo, su tamaño de píxel y sus DOS PLATAFORMAS ovaladas (la del rival a la derecha y arriba, la del jugador a la izquierda y abajo), en la misma posición y del mismo tamaño.
Edad de Hielo, zona TUNDRA. Horizontal 3:2 (960×640). SIN dinos, SIN personajes, SIN texto, SIN interfaz.
Si entendiste, responde "Listo".
```

**`combate_tundra.png`** (Velecium, Deshielo y los salvajes de la tundra)
```
Fondo de combate: TUNDRA abierta. Cielo pálido de invierno, montañas nevadas a lo lejos, pinos escarchados en el horizonte, suelo de nieve con matas de hierba pálida. Plataformas de nieve pisada.
```

**`combate_barranco.png`** (Barranco Humeante)
```
Fondo de combate: BARRANCO HUMEANTE. Paredes de roca oscura a los lados, columnas de HUMO NEGRO al fondo y el resplandor naranja de una hoguera enorme detrás, nieve manchada de hollín. Plataformas de tierra con ceniza.
```

**`combate_colmillo.png`** (Colmillo Blanco, combate contra Nevra y sus guerreros)
```
Fondo de combate: el CÍRCULO DE HIELO sobre un LAGO HELADO. Tiendas de pieles blancas y arcos de colmillos de mamut en la orilla del fondo, un glaciar azul detrás. El suelo es hielo azul con grietas; las plataformas son anillos tallados en el hielo.
```

**`combate_glaciar.png`** (Paso del Glaciar)
```
Fondo de combate: INTERIOR de una CUEVA DE HIELO azul, con grietas que dejan pasar luz, estalactitas de hielo arriba y suelo de hielo con escarcha. Plataformas de grava sobre el hielo.
```

## Al terminar
Avisar a la sesión de código. Ella reduce las imágenes, pone las colisiones según el dibujo y las conecta a cada nivel.
