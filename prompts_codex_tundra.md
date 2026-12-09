# Prompt para Codex: hojas de caminar de la tundra

```
Trabajas en el juego Dino-dots 2 (Godot 4), en C:\Users\ASUS\Documents\Dino-Dots2.
Tu tarea: crear la HOJA DE CAMINAR del mapa de los 20 personajes de la tundra, a partir de sus imágenes de referencia.

ANTES DE EMPEZAR, LEE:
- docs/guia_pixel_art.md (reglas de pixel art del juego: síguelas todas).
- personajes.md, sección "Tundra" y "Personajes de todo el viaje" (la ficha y el aspecto de cada uno).
- assets/sprites/personajes/hombre.png: es una hoja de caminar ya hecha. Copia exactamente su formato.

DÓNDE ESTÁN LAS IMÁGENES:
C:\Users\ASUS\Documents\Dino-Dots2\arte\referencias\personajes\tundra\
Cada archivo es UN personaje de cuerpo entero, con fondo transparente:

| Archivo | Quién es |
|---|---|
| jugador.png | El protagonista (chico, 15-16 años): pelo castaño revuelto con cinta de cuero, abrigo corto de piel gris, bolsa de cuero cruzada, pantalón y botas de piel |
| jugadora.png | La protagonista (chica, 15-16 años): pelo negro en una trenza gruesa con cuenta de hueso, abrigo gris con borde de piel blanca, bolsa cruzada, botas de piel |
| rival_chico.png | El rival cuando el jugador elige a la chica: el chico, pero desordenado (pelo de punta, sonrisa confiada, un guante perdido) |
| madre.png | La madre: dos trenzas castañas con canas, aguja de hueso en el pelo, abrigo largo marrón con remiendos |
| farmsworth.png | El profesor Farmsworth: calvo con pelo blanco rizado a los lados, gafas de anillos de hueso, barba blanca, chaleco de piel con bolsillos y plumas, sandalias |
| tipo_raro.png | El tipo raro: pelo pelirrojo de punta, sonrisa con un diente menos, abrigo de piel enorme, collar de tres colmillos |
| rufina_tundra.png | Rufina, la curandera: moño gris con dos huesos, mejillas rojas, abrigo blanco con franjas rojas, delantal con bolsitas, cuenco al cinto |
| harry_tundra.png | Harry, el hechicero: cráneo de dino con cúpula como sombrero, barba negra con cuentas, capa blanca con forro verde, collares de frasquitos, bastón con piedra verde |
| nevra.png | Nevra, la líder del Hielo: capucha con cabeza de lobo blanco, rayas azules en las mejillas, falda de piel, botas con garras de hueso |
| brasa.png | Brasa, jefe de los Tizones: corona de ramas quemadas, cara tiznada, barba, abrigos de piel oscura, haz de leña a la espalda |
| chispa.png | Chispa (Tizones): pelo naranja de punta, pedernal al cuello, túnica corta de piel |
| hollin.png | Hollín (Tizones): gorro de piel, cara de hollín, abrigo marrón, manta que arrastra |
| viejo_pescador.png | Viejo pescador del hielo: anciano encorvado, gorro y abrigo gris de piel, caña de hueso, cesta |
| pastor_de_mamuts.png | Pastor de mamuts: hombre enorme con abrigo de piel de mamut y cayado |
| nina_del_hielo.png | Niña de la tribu del Hielo: capucha blanca de piel, rayas azules en las mejillas |
| guardian_del_glaciar.png | Guardián del glaciar: armadura de placas de hueso, capucha, lanza de colmillo |
| vecina_tejedora.png | Vecina tejedora: anciana con trenzas grises, abrigo blanco, telar de hueso en las manos |
| nino_con_mocos.png | Niño con mocos: gorro de orejeras enorme, abrigo blanco, palo en la mano |
| vecino_de_la_salida.png | Vecino de la salida: hombre corpulento con capa gris de piel y lanza de hueso |
| cazadora_de_paso.png | Cazadora de paso: capa de lobo blanco con capucha de cabeza de lobo, arco de hueso |

QUÉ TIENES QUE HACER, PARA CADA UNO DE LOS 20:
Una hoja de caminar del mapa, en pixel art 2D estilo GBA, versión CHIBI (cabeza grande, cuerpo corto, unas 2.5 cabezas de alto), conservando TODOS sus rasgos: pelo, cara, ropa, accesorios y colores de su imagen de referencia.

FORMATO (obligatorio, el código del juego depende de él):
- PNG RGBA de 72×128 píxeles reales (sin ampliar), con FONDO TRANSPARENTE.
- Cuadrícula de 3 columnas × 4 filas; cada celda mide 24×32 px.
- Personaje centrado en su celda y con los pies a la misma altura en todas (apoyados en la fila 30-31 de la celda). Mide unos 30 px de alto (los niños, unos 24).
- Filas, de arriba abajo: 1 = mirando ABAJO (de frente), 2 = mirando ARRIBA (de espaldas), 3 = mirando a la IZQUIERDA, 4 = mirando a la DERECHA.
- Columnas: 1 = quieto, 2 = paso con el pie izquierdo, 3 = paso con el pie derecho.
- Las filas 3 y 4 pueden ser espejo una de otra, salvo que el personaje tenga algo asimétrico (bolsa cruzada, bastón, haz de leña): entonces el objeto se queda en su lado.

ESTILO (de docs/guia_pixel_art.md):
- Píxeles cuadrados y nítidos, sin antialiasing ni difuminado.
- Contorno de 1 px que NO es negro puro: el tono más oscuro de cada color, más claro en el lado de la luz.
- Luz desde arriba a la izquierda; 3-4 tonos por material, con las sombras hacia frío y las luces hacia cálido.
- Paleta sacada de la imagen de referencia y de la paleta de la tundra de la guía (blancos azulados, grises y marrones de las pieles, y el rojo de Rufina).
- Cara legible: ojos de 1-2 px, cejas marcadas.
- Su accesorio clave tiene que reconocerse aunque sea pequeño: la capucha de lobo de Nevra, el cráneo-sombrero de Harry, las gafas de Farmsworth, el haz de leña de Brasa, el moño con huesos de Rufina.
- Nada de vidrio, plástico ni objetos modernos.

CÓMO HACERLO:
- Dibuja cada hoja con código (Python + Pillow), colocando los píxeles uno a uno, o con la herramienta de pixel art que tengas. Puedes partir de una reducción de la referencia, pero repásala a mano: una imagen solo reducida NO vale.
- Haz primero UNO (jugador.png). Compáralo con assets/sprites/personajes/hombre.png a ×1 y a ×4, y si se ve bien, sigue con los demás.

DÓNDE GUARDARLOS:
En la MISMA carpeta de las referencias:
C:\Users\ASUS\Documents\Dino-Dots2\arte\referencias\personajes\tundra\
con el nombre de cada personaje y el sufijo _caminar, para no pisar la referencia:
  jugador_caminar.png, jugadora_caminar.png, rival_chico_caminar.png, madre_caminar.png, …, cazadora_de_paso_caminar.png
Guarda también una vista ampliada ×4 de cada uno para revisarla: jugador_caminar_x4.png, etc.
Y al final, una sola imagen con las 20 hojas juntas y su nombre debajo: _todas_las_hojas_tundra_x4.png

NO hagas:
- No toques las imágenes de referencia ni ningún otro archivo del proyecto.
- No uses sprites, nombres ni nada de Pokémon.
- No hagas commits.

AL TERMINAR, dime qué personajes quedaron hechos, cuáles te costaron y por qué.
```
