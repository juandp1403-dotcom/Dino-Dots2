# Guía de pixel art — Dino-dots 2

> Para la sesión de Claude que escribe el código (Visual Studio Code) y para cualquiera que haga arte del juego.
> Escrita a pedido del autor. Léela entera antes de crear, generar o retocar cualquier imagen del juego.

---

## Prompt para pegar en la sesión de código

```
Antes de hacer cualquier imagen del juego (sprites, mapas, tiles, interfaz, efectos), lee docs/diseno/guia_pixel_art.md y síguela.

Lo que quiere el autor: un pixel art "hasta cierto punto complejo", donde lo más importante es que RESALTEN TODOS LOS DETALLES de los personajes, los dinos y el mapa. Que todo se vea bien, con calidad y con personalidad. Debe parecerse a Dino-dots 1 (C:\Users\ASUS\Documents\Juego Dino-dots), pero mejorado: colores más vibrantes, mapas más vivos y un juego que se sienta más bonito.

Reglas que nunca se saltan:
1. Resolución lógica 240×160, escalado entero (×4), filtro "nearest". Nada borroso, nada de antialiasing automático ni de imágenes escaladas a tamaños no enteros sin repasar a mano.
2. Contorno de 1 px que no sea negro puro: el tono más oscuro del color que rodea, y más claro en el lado de la luz (técnica selout).
3. Luz siempre desde arriba a la izquierda. Sombreado de 3 a 5 tonos por material, con cambio de tono: las sombras van hacia frío o morado y las luces hacia cálido o amarillo. Nada de "pillow shading" (sombra alrededor del borde).
4. Cada material se tiene que reconocer: piel con mechones, cuero con costuras, hueso con brillo, piedra con grietas, escamas con un brillo por escama.
5. Las paletas de cada zona son las de la guía (sección 4): saturadas pero armónicas.
6. Los mapas están vivos: animaciones ambientales en cada zona (sección 6).
7. La época se respeta: nada de vidrio, plástico ni objetos modernos. El metal solo existe en la Forja.
8. Nada de Pokémon (ni sprites, ni nombres, ni música).
Al terminar cada imagen, pasa la lista de comprobación de la sección 9 y míralo a ×1 y a ×4.
```

---

## 1. Qué se mantiene de Dino-dots 1 y qué se mejora

**Se mantiene** (mira `Juego Dino-dots/docs/capturas/aldea.png` y `combate.png`):
- La escala: tiles de 16×16, personajes de mapa de 16×32 y dinos de combate de unos 50 a 100 px.
- La vista cenital de 3/4, con los árboles y las rocas con volumen.
- El contorno oscuro y el sombreado por bloques.
- La simpatía de los personajes.

**Se mejora:**

| En Dino-dots 1 | En Dino-dots 2 |
|---|---|
| Paleta ocre y apagada, casi todo el mapa del mismo verde | Una **paleta propia por zona**, más saturada y con contraste entre zonas (sección 4) |
| Hierba plana con puntitos repetidos | **3 o 4 variantes** de cada tile de suelo, con flores, piedritas, hojas y matas mezcladas sin patrón visible |
| Mapa casi quieto (solo la fogata) | **Animación ambiental** en cada pantalla (sección 6) |
| Contornos negros iguales en todo | **Contorno de color** (selout) y más luz en los bordes iluminados |
| Personajes con poco detalle de cara y ropa | Caras legibles (ojos, cejas, boca), pelo por mechones y materiales reconocibles |
| Interfaz de cajas lisas color crema | Interfaz de **época**: madera, huesos en X, cuerdas y pergamino (`interfaz.md`) |
| Sin sombras bajo los personajes | **Sombra** pequeña bajo cada personaje y dino del mapa |

---

## 2. Marco técnico

| Elemento | Tamaño | Notas |
|---|---|---|
| Pantalla | 240×160 | Escala entera ×4 (960×640); filtro nearest |
| Tiles del mapa | 16×16 | Las variantes se eligen al azar con semilla fija, para que el mapa no cambie al volver |
| Personajes del mapa | 16×32 | 4 direcciones × 3 cuadros (paso, quieto, paso) y 2 cuadros de reposo (respirar) |
| Retratos (diálogo y combate) | Hasta 64×96 | Se sacan de `arte/referencias/personajes/` |
| Dinos de combate | `arte/dinos/` | Las preevoluciones miden el 75 % de su forma final (regla del autor) |
| Dinos en el mapa (salvajes que asoman, montura) | 32×32 como máximo | Versión simplificada del sprite de combate, sin perder su detalle clave |
| Piezas de interfaz | Esquinas y bordes de 8×8 | Nueve partes, para marcos de cualquier tamaño |
| Iconos (objetos, tipos) | 12×12 o 16×16 | Fondo transparente, contorno de 1 px |

---

## 3. Cómo se dibuja

### 3.1 Contorno
- **1 px** en todo el contorno exterior.
- **No es negro:** es el tono más oscuro de la paleta del material que toca. Por ejemplo, marrón muy oscuro en la piel o en la madera, y verde muy oscuro en las hojas.
- **Selout:** en el lado iluminado (arriba a la izquierda), el contorno se aclara uno o dos tonos o desaparece. Así la figura "respira" y no parece una pegatina.
- **Contornos interiores** solo donde separan partes (brazo delante del cuerpo, borde de una capa). Llevan un tono menos oscuro que el exterior.

### 3.2 Luz y sombra
- **Luz:** siempre desde arriba a la izquierda, en todo el juego.
- **Tonos por material:** de 3 a 5 (sombra profunda, sombra, base, luz y brillo).
- **Cambio de tono:**
  - Las sombras se desplazan hacia el azul o el morado.
  - Las luces, hacia el amarillo o el naranja.
  - Nunca se oscurece solo bajando el brillo, porque eso ensucia el color.
- **Brillo especular** de 1 o 2 px solo donde tiene sentido: ojos, hueso, metal, escamas mojadas, gemas.
- **Nada de "pillow shading":** la sombra va donde no llega la luz, no en todo el borde.

### 3.3 Detalle (lo que pide el autor: que resalte todo)
- **Personajes:**
  - **Cara:** ojos (con brillo de 1 px), cejas marcadas (son neandertales) y boca.
  - **Pelo:** por mechones de 2 o 3 tonos.
  - **Cada prenda con su material:**
    - Pieles con mechones en el borde.
    - Cuero con costura de puntos.
    - Hueso con brillo blanco.
    - Collares de cuentas de colores.
  - **Silueta propia:** el jugador tiene que reconocer a cada uno solo por su forma.
- **Dinos:**
  - **Su detalle clave** (la cresta, las placas, los cuernos, la llama de la cola) es lo que más contraste lleva.
  - **Escamas** sugeridas con pequeños grupos de luz, no dibujadas una a una.
  - **Los ojos** siempre legibles, con brillo.
- **Mapa:**
  - Cada tile de suelo tiene variedad.
  - Los objetos tienen volumen y **sombra proyectada** abajo a la derecha.
  - Los bordes entre suelos (hierba y camino, nieve y roca) van **irregulares**, nunca en línea recta.

### 3.4 Limpieza
- **Sin píxeles huérfanos:** puntos sueltos de un color que no forman nada.
- **Sin "jaggies":** las curvas y diagonales van en escalones regulares (1-1-1, 2-2-2, 1-2-1…).
- **Tramado (dithering) solo** en cielos, agua y superficies grandes, y con poco.
- **Antialiasing manual:** solo en curvas grandes, con un tono intermedio, nunca automático.

---

## 4. Paletas por zona

Son colores base de partida 🟡: se pueden ajustar, pero cada zona debe tener un color dominante que la distinga y ser **más vibrante que Dino-dots 1**.

| Zona | Dominante | Paleta base (de oscuro a claro) | Acento |
|---|---|---|---|
| **Tundra** | Blanco azulado | `#1f2a44` `#3d5a80` `#7fa7c9` `#cfe3f2` `#ffffff` | Rojo de la ropa de Rufina `#c8433a`, ámbar del fuego `#ffb347` |
| **Bosque** | Verde intenso | `#14301f` `#25602f` `#3f9a3c` `#7dcf4f` `#d8f27a` | Flores `#ff7aa8` `#ffd23f`, corteza `#6b4226` |
| **Ríos y pantano** | Turquesa | `#0f2f3a` `#14606b` `#1fa3a3` `#6fe0d0` `#e6fff8` | Juncos `#c7b85a`; en el pantano, hongos que brillan `#8affd6` |
| **Desierto** | Arena dorada | `#4a2a14` `#9a5a2a` `#d99a4e` `#f4d08a` `#fff3d0` | Cielo `#5fb8e8`, capas negras de los Buitres `#1e1a22` |
| **Volcanes** | Negro y rojo | `#160d12` `#3a1d22` `#7a2a2a` `#e2512b` `#ffcf5a` | Ceniza `#9a9496`, piel aceitada `#e0a070` |
| **Espejismo** | Cristal y gema | `#1a1530` `#3b2f6b` `#7a6ad8` `#c9b8ff` `#ffffff` | Rubí `#e0284a`, esmeralda `#2fd08a`, zafiro `#2f7bff` |
| **Interfaz** | Madera y pergamino | Madera `#2c1b10` `#5e3a1f` `#7a4f2c` `#9b6a3d`; hueso `#efe3c4` `#b8a982`; pergamino `#efe2c2` `#cdb98f`; texto `#3a2414` | Barra de PS `#4fbf5a`, `#e8c13a` y `#d84a3a` |

**Colores de los tipos** (etiquetas, ataques): los de `tipos.md`, sección 1.

---

## 5. Personajes y dinos

- **Personajes:** la referencia es su retrato en `arte/referencias/personajes/<zona>/` y su ficha en `personajes.md`. El sprite de mapa de 16×32 conserva lo que lo identifica: colores de la ropa, peinado, accesorio clave (el cráneo-sombrero de Harry, la capa de lobo de Nevra, el tambor de Bombo).
- **Dinos:** se parte de `arte/dinos/` (ya hechos con las reglas del autor).
  - Si un sprite necesita repaso, se mejora a mano con esta guía: contorno de color, más contraste en su detalle clave y brillo en el ojo.
  - No se cambia su diseño.
- **Proporción de los personajes:** como en Dino-dots 1, cabeza grande y cuerpo corto (unos 2.5 cabezas de alto) en el mapa; en los retratos, la de la referencia.

---

## 6. Mapas vivos

Cada pantalla tiene **al menos 3 cosas que se mueven** sin que el jugador haga nada. Animaciones cortas en bucle, de 2 a 4 cuadros, a 4–8 cuadros por segundo:

| Zona | Animaciones ambientales |
|---|---|
| **Todas** | El agua brilla con destellos que se mueven. La hierba alta se mece al pisarla y con el viento. Hay humo de hogueras. Los NPC tienen un reposo (respiran, miran a los lados) |
| **Tundra** | Nieve que cae, vaho de los personajes y ventisca a ratos |
| **Bosque** | Hojas que caen, mariposas, rayos de luz entre los árboles (que se encienden y apagan) y pájaros que salen volando |
| **Ríos** | Corriente del río en tiles animados, peces que saltan y juncos que se mecen |
| **Pantano** | Hongos que brillan (encendido y apagado), luciérnagas y relámpagos que iluminan la pantalla un instante |
| **Desierto** | Arena que se levanta con el viento, rodadores y espejismo de calor en el horizonte (líneas que tiemblan 1 px) |
| **Volcanes** | Lava que burbujea, ceniza que cae, vapor de las termas y brasas que suben |
| **Espejismo** | Gemas que destellan por turnos y polvo brillante en el aire |

**Profundidad:**
- Los objetos altos (árboles, tiendas) tapan al jugador cuando pasa por detrás (orden por Y).
- Cada personaje y dino del mapa tiene una sombra elíptica oscura de 1 o 2 px de alto, al 40 %.

**Variedad:**
- Ningún trozo de suelo de más de 3×3 tiles se repite igual.
- Hay detalles sueltos: flores, huesos, piedras, cráneos (que también son los objetos del suelo) y huellas de dino.

---

## 7. Interfaz

Todo lo de `interfaz.md`:
- **Materiales:** madera con vetas, huesos en X en las esquinas, cuerdas, pergamino y mimbre.
- **Detalles:** el cursor de hueso y las barras de PS con sus tres colores.
- **Texto:** con la fuente DinoPixel y en español.
- **Animaciones de los marcos:** entran deslizándose (0.3 s, con frenada suave) y el cursor se mueve 1 px.

La maqueta de referencia está en `arte/maqueta_titulo/index.html`, con la pantalla de título y el menú.

---

## 8. Cómo usar las imágenes del autor

Las referencias del autor son imágenes de Gemini. Algunas son pixel art en cuadrícula y otras son imágenes ampliadas.
1. **Si tienen cuadrícula** (la pantalla de título tiene píxeles de 7 px), se leen en su tamaño nativo con `herramientas/referencias.py` → `nativa()`.
2. **Para reducirlas,** se usa `reducida()`, que elige colores reales y respeta el contorno. **Nunca** se usa un redimensionado con suavizado.
3. **Siempre se hace después un repaso a mano:**
   - Limpiar el contorno.
   - Juntar los colores parecidos en la paleta de la zona.
   - Subir el contraste del detalle clave.
   - Quitar los píxeles huérfanos.

   Una imagen reducida automáticamente sin repaso no está terminada.
4. Los originales del autor **no se copian al repositorio** (`arte/referencias/` está en `.gitignore`).

---

## 9. Lista de comprobación (antes de dar una imagen por buena)

- [ ] Se ve bien a ×1 (en un 240×160 real) y a ×4.
- [ ] Contorno de 1 px, de color, con selout en el lado de la luz.
- [ ] La luz viene de arriba a la izquierda y las sombras cambian de tono (no solo de brillo).
- [ ] El detalle clave (de la ficha de `personajes.md` o `DiseñoDinos.md`) es lo que más destaca.
- [ ] Cara y ojos legibles en personajes y dinos.
- [ ] Usa la paleta de su zona y no desentona junto a las demás imágenes de esa zona.
- [ ] Sin píxeles huérfanos, sin "jaggies" ni borrosidad.
- [ ] Nada de vidrio, plástico ni objetos modernos; nada de Pokémon.
- [ ] Si es un mapa: al menos 3 animaciones ambientales, variantes de suelo y sombras.
- [ ] Se compara con la misma escena de Dino-dots 1: tiene que verse **claramente más bonito**.
