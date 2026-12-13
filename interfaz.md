# Interfaz y pantallas — Dino-dots 2

> Cómo se ven los menús, el combate y la pantalla de título. Sale de las imágenes de inspiración del autor (`Imagenes evolucion/Inspiracion …` e `Idea …`), adaptadas a las reglas del juego.

**Leyenda:** ✅ definido por el autor · 🟡 propuesta · 🔴 pendiente

✅ **Lo que pidió el autor:** que todo vaya más **acorde a la época**, con ese tipo de detalles, y una **pantalla de título mejor, con movimiento** (por ejemplo, un dino que pasa volando), que quede bonita.

---

## 1. El estilo de la interfaz ✅/🟡

✅ Todo se construye con **materiales de la época**, como en las imágenes de inspiración:

| Elemento | Cómo se ve |
|---|---|
| **Marcos y paneles** | Tablas de **madera** con vetas, unidas en las esquinas con **dos huesos cruzados en X** atados con cuerda |
| **Fondos de las cajas de texto** | **Pergamino** claro con los bordes gastados |
| **Fondo de los menús** | **Mimbre tejido** (equipo) o **roca oscura** (mochila, Dinorecorder) |
| **Separadores** | Cuerdas trenzadas y lianas verdes enrolladas |
| **Cursor** | Un **hueso pequeño** que apunta a la opción |
| **Pestañas** | Tablillas de madera con su icono; la elegida, rodeada de una liana verde |
| **Barras de vida** | Verdes sobre un hueco de madera oscura, con "PS" grabado. 🟡 Pasan a amarillo por debajo de la mitad y a rojo por debajo de un quinto |
| **Etiquetas de tipo** | Un **hueso** con el icono y el color del tipo dentro (por ejemplo, la llama naranja de Fuego) |
| **Texto** | La fuente pixel `DinoPixel` de Dino-dots 1, color crema con sombra marrón sobre madera y marrón oscuro sobre pergamino |

🟡 **Cambios obligatorios respecto a las imágenes:**
- **Todo en español** (las imágenes están en inglés):

  | Inglés | Español |
  |---|---|
  | FIGHT | LUCHAR |
  | PACK | MOCHILA |
  | DINOS | DINOS |
  | RUN | HUIR |
  | HP | PS |
  | Lv | Nv |
  | CHOOSE A DINO | ELIGE UN DINO |
  | A: / B: | Aceptar / Volver |

- **Los dinos son los nuestros**, con los sprites de `arte/dinos/`. En las imágenes, T-Rey sale verde y Mozza y Voltardilla como raptores: no valen.
- **Nada de vidrio:** la poción de la imagen es una botella de cristal. Aquí las curas van en **cuencos, calabazas y vasijas de cerámica** (sección 5).
- **Resolución:** el juego mide **240×160** (como Dino-dots 1) y las imágenes son panorámicas. Se conserva el estilo, no la composición exacta; los marcos se dibujan en piezas de 8×8 que se repiten (nueve partes: 4 esquinas con los huesos en X, 4 bordes y el centro).

---

## 2. Pantalla de título ✅/🟡

✅ Parte de la imagen de inspiración: **el chico y la chica, de espaldas, sobre un risco nevado**, mirando un valle verde con un río y el sol saliendo entre montañas. ✅ El autor quiere **movimiento**, como un dino que pasa volando, y que **quede bonito**.

🟡 **Maqueta animada:** `arte/maqueta_titulo/index.html` (publicada en https://claude.ai/artifact/1HiZdaJFNfki7VPREe1GC5). El logo y el subtítulo van en una sola tabla, arriba a la derecha, para no tapar las cabezas de los protagonistas.

### 2.1 La escena, por capas (de lejos a cerca) 🟡
Cada capa se mueve un poco distinto; así la imagen tiene profundidad (paralaje) sin que el jugador toque nada.

| Capa | Qué hay | Cómo se mueve |
|---|---|---|
| 1 · Cielo | Degradado de azul a dorado | Quieto. Muy despacio (en 2 minutos) se calienta un poco, como si avanzara el amanecer |
| 2 · Sol y rayos | El sol bajo entre las montañas, con rayos en abanico | Los rayos **laten** suave (brillan más y menos cada 4 segundos) |
| 3 · Nubes | 3 o 4 nubes de pixel art | **Se deslizan** a la izquierda muy despacio; al salir, vuelven a entrar por la derecha |
| 4 · Montañas lejanas | Montañas nevadas a los lados; en el centro, al fondo, el humo gris de **Tova** | El hilo de humo de Tova **sube y se deshace** lentamente (un guiño a la historia) |
| 5 · Valle | El bosque y el río que serpentea hacia el sol | El río **brilla**: destellos que bajan por el agua. Las copas de los árboles se mecen apenas |
| 6 · Cielo cercano | Donde pasan los dinos voladores (2.2) | — |
| 7 · Risco | Rocas nevadas, ramas secas | Las ramas secas **tiemblan** con el viento |
| 8 · Protagonistas | El chico y la chica de espaldas, con su ropa de la tundra | Respiran (los hombros suben y bajan); el **pelo** y el borde de piel de los abrigos **se mueven con el viento**; de vez en cuando sale **vaho** de la boca |
| 9 · Primer plano | Copos de nieve | **Nieve fina** que cae en diagonal, con el viento, delante de todo |

### 2.2 Los dinos del cielo 🟡
- **Cada 10–14 segundos** cruza el cielo un dino volador, de derecha a izquierda, siguiendo una curva suave, como si planeara.
- Va **por turnos**, para que el jugador quiera quedarse a ver el siguiente:
  1. Una **bandada de 3 Pterocatcher** pequeños y lejanos, en V.
  2. Un **Quetzalodon** grande, más cerca, que bate las alas despacio y tapa el sol un instante (la pantalla se oscurece un poco cuando pasa delante).
  3. Un **Hieratorei** que baja en picada hacia el valle y se pierde entre los árboles.
- Son **siluetas oscuras con un borde de luz** (están a contraluz del sol), dibujadas pequeñas: 16–32 px.
- 🟡 **Detalle escondido:** si el jugador no pulsa nada durante un minuto, una **manada de Mamuthus** cruza el valle a lo lejos, por la orilla del río.

### 2.3 El logo y el texto 🟡
- El logo **"DINO-DOTS 2"** está tallado en una **tabla de madera** con huesos en X en las esquinas, colgada de **dos cuerdas** desde arriba. La tabla **se balancea** un poco con el viento.
- Debajo, en una tablilla más pequeña: **"La evolución inminente"**.
- Abajo del todo, sobre un trozo de pergamino: **"Pulsa ACEPTAR"**, que **parpadea** despacio (se apaga y se enciende cada segundo).
- Al pulsar, los dos protagonistas **giran la cabeza** hacia la cámara, la pantalla se funde a blanco como un destello de nieve y aparece el menú (Nueva partida, Continuar…), en tablas de madera con el cursor de hueso.

### 2.3.1 El menú (como el de Dino-dots 1) ✅/🟡
✅ Hay que pulsar ACEPTAR para llegar al menú (el autor lo quiere así). 🟡 El menú sigue la forma del de Dino-dots 1, con el estilo de época:
- **El fondo:** la escena del título sigue animada detrás, un poco oscurecida. El logo se queda arriba.
- **Las opciones:** van en un **marco de madera con huesos en X**, que entra deslizándose desde la derecha. Son Nueva partida, Continuar, Probar combate y Salir.
  - La elegida lleva el fondo claro y un cursor de hueso.
  - Continuar sale en gris si no hay partida guardada.
- **La descripción:** debajo, una **barra de pergamino** con lo que hace cada opción, como "Empieza una aventura nueva.".
- **Las teclas:** abajo del todo, como en Dino-dots 1: **Z** Aceptar, **X** Volver, **Flechas** Mover y **Esc** Menú.
- **Continuar:** muestra la tarjeta de la última partida, con el nombre, el nivel, la zona, los trofeos, los dinos y la frase de Dino-dots 1: "En la última visita, Juanes venció a Nevra con ayuda de su Pachydomo."
- **Nueva partida:** funde a negro.

### 2.4 Sonido 🟡
- **Viento** suave de fondo y la música del título.
- Un **chillido lejano** cuando pasa el dino volador.
- Al pulsar ACEPTAR, el sonido de un **tambor de piel**.

### 2.5 Sobre el tamaño
La escena se dibuja a **240×160**. Las capas que se mueven (nubes, dinos, nieve, pelo) son sprites aparte; el fondo fijo es una sola imagen por capa. Sale de la imagen del autor reducida y retocada a mano, como el resto del arte.

---

## 3. Combate (HUD) ✅/🟡

Sale de la imagen `Inspiracion HUD de combate`.
- **Fondo:** el paisaje de la zona en la que se lucha (la tundra nevada en la imagen); hay uno por zona.
- **Caja del rival:** arriba a la izquierda, una tabla de madera con su nombre, **Nv** y la barra de **PS** (sin números, como en Rojo Fuego).
- **Caja del jugador:** abajo a la derecha, con nombre, Nv, barra de PS **y los números** (32/32).
- 🟡 Junto al nombre del rival, un **cráneo pequeño** si ya está anotado en la Dinorecorder como capturado.
- **Abajo:** la caja de texto de pergamino ("¿Qué hará T-REY?") y, a la derecha, las 4 opciones en tablillas: **LUCHAR · MOCHILA · DINOS · HUIR**. El cursor es el hueso. HUIR solo sale contra salvajes.
- 🟡 **Dino del jugador de espaldas:** en la imagen el dino del jugador se ve de espaldas, como en Rojo Fuego. En Dino-dots 1 era el de frente reflejado. Dibujar 55 espaldas es mucho trabajo; se propone hacerlo primero solo con los **iniciales y sus evoluciones** y dejar el reflejo para el resto.

### 3.1 Animación al subir o bajar una estadística ✅/🟡
✅ **Lo que pidió el autor:** cuando una estadística cambia (sube la Defensa, baja el Ataque…), no solo se anima el dino que usa el ataque. **El dino que recibe el cambio tiene su propia animación**, que se entiende de un vistazo si **sube** o **baja**, **sea cual sea la estadística**.

✅ **Como quedó en el juego:** todo cambio de estadística se anima igual que el "sube" de Ecorracido: destellos teñidos con el color de la estadística, que suben si sube y caen si baja. La tabla de abajo era la propuesta inicial.

🟡 **Dos animaciones, siempre iguales para cualquier estadística:**

| | **Sube** | **Baja** |
|---|---|---|
| **Color** | El dino se tiñe de **dorado cálido** un instante | El dino se tiñe de **azul grisáceo** un instante |
| **Flechas** | 3 o 4 **flechas ▲ doradas** de pixel art que **suben** desde sus pies hasta pasar la cabeza y se desvanecen | 3 o 4 **flechas ▼ azules** que **caen** desde encima de su cabeza hasta los pies y se desvanecen |
| **El sprite** | Se **estira** un poco hacia arriba (110 % de alto) y vuelve, como si tomara aire con fuerza | Se **aplasta** un poco (92 % de alto) y baja 2 px, como si se encogiera, y vuelve |
| **Sonido** | Tres notas que **suben** | Tres notas que **bajan** |
| **Texto** | "¡La Defensa de TRICE subió!" | "¡El Ataque de MOZZA rival bajó!" |
| **Duración** | Unos 0.8 segundos | Unos 0.8 segundos |

🟡 **Reglas:**
- **La animación la hace quien recibe el cambio.**
  - Si Salto ágil sube la Velocidad del usuario, se anima el usuario.
  - Si Meneo baja la Defensa del rival, se anima el rival.
- **Primero va la animación del ataque** (por ejemplo, el meneo de cola) y **después la del cambio**, sobre el dino que lo recibe.
- **Si un ataque cambia a los dos dinos** (por ejemplo, Golpes de pecho sube al usuario y otro ataque baja al rival), se anima primero el usuario y luego el rival, cada uno con su texto.
- **Si cambia más de una estadística a la vez** (Grito dragón sube el Ataque y el Ataque Especial), la animación sale **una sola vez** y los textos salen seguidos.
- **2 puntos o más de golpe** (como Escudo hoja, que sube la Defensa 2): flechas dobles, más rápidas, y el texto dice "¡…subió mucho!" o "¡…bajó mucho!".
- **Si ya no puede subir o bajar más** (llegó a +6 o −6): no hay flechas. El dino hace un pequeño **temblor de lado a lado**, como diciendo "no", con un golpe sordo, y sale "¡La Defensa de X no puede subir más!".
- **También cuenta para los efectos secundarios de los ataques de daño** (por ejemplo, Plancha terrestre baja la Velocidad): primero el golpe, después la animación del cambio sobre el rival.

🟡 **Nota para la sesión de código:** hoy `animacion_ataque.gd` tiene `_sube` (sobre el usuario) y `_baja` (sobre el rival) dentro de la animación de cada ataque. La propuesta es una sola animación general, por ejemplo `animar_cambio_de_etapa(sprite, cantidad)`, que el combate llame **cada vez que cambie una etapa**, en el dino que la recibe. Así sirve para todos los ataques sin tocarlos uno a uno.

---

## 4. Equipo (DINOS) ✅/🟡

Sale de la imagen `Idea Equipo de dinos`.
- **Fondo de mimbre** tejido, con una cuerda que lo cruza arriba.
- **Izquierda:** el dino elegido en grande, en un marco de madera, con su nombre, Nv, barra de PS y números. Un hueso a la izquierda del marco marca cuál está activo.
- **Derecha:** los otros **5 dinos** (el equipo es de 6 ✅) en tablas de madera, cada una con su icono pequeño, nombre, Nv, barra de PS y números.
- **Abajo:** caja de pergamino con la ayuda: "Elige un dino para ver, mover o usar."
- 🟡 Un dino debilitado se ve en gris, y su tabla, más oscura.

---

## 5. Mochila ✅/🟡

Sale de la imagen `Idea Mochila`.
- **Izquierda:** la **mochila de cuero** con remiendos, colmillos y hebillas de hueso, sobre mimbre. Debajo, el nombre del bolsillo abierto con una vasija de cerámica.
- **Arriba:** las **pestañas** en tablillas. Se adaptan a las secciones de `objetos.md`:

  | Pestaña | Icono | Qué guarda |
  |---|---|---|
  | **CURAS** | Hoja verde | Poción, Superpoción, Poción grande, Megapoción y las curas de estado |
  | **ATAQUES** | Rama de Hierba Med. | Hierba Med. y Raíz vigorosa |
  | **REDES** | Red | Red, Red de cuero, Red de hueso y Red metálica |
  | **CLAVE** | Colmillo | Dinorecorder, Mapa, Leña de la tribu, trofeos, Ámbar |

- **Derecha:** la lista de objetos con su icono y la cantidad (×05). Una liana hace de barra de desplazamiento, con un hueso que marca dónde estás.
- **Abajo:** caja de pergamino con el nombre y la descripción del objeto.
- 🟡 **Iconos de época** (nada de vidrio):

  | Objeto | Icono |
  |---|---|
  | Poción | Cuenco de barro con líquido verde |
  | Superpoción | Calabaza pequeña tapada con hojas |
  | Poción grande | Vasija de cerámica |
  | Megapoción | Vasija grande con una cinta roja |
  | Curas de estado | Hojas, musgo y ungüento en una concha |
  | Redes | Cada una con su material (fibra, cuero, hueso, metal) |

- 🟡 **Lo que sobra de la imagen:** el hacha de piedra, la hierba para revivir, el pedernal y la "golosina para dinos" no existen en el juego. Revivir lo hace solo Rufina ✅.

---

## 6. Dinorecorder ✅/🟡

Sale de la imagen `Idea DinoRecorder`, combinada con lo que ya definió el autor (GDD 6.3.3).
- ✅/🟡 **Un libro abierto**: tapas de madera, hojas de pergamino unidas por **anillas de cuerda**, y el título "DINORECORDER" en una tabla arriba a la izquierda.
- **Arriba a la derecha:** el número de entrada, con flechas para pasar de página. 🟡 **001/056**: son 52 dinos y 4 legendarios.
- **Página izquierda:**
  - Número y **nombre** del dino.
  - Una frase corta ("Dino cumbre").
  - La **etiqueta de tipo en un hueso** (dos huesos si tiene dos tipos).
  - El dibujo en un marco de ramas, con su paisaje detrás.
  - Abajo, **altura y peso**, con una huella de dino.
- **Página derecha, "NOTAS DE CAMPO":**
  - **Hábitat:** dónde vive (las zonas de `mundo.md`).
  - **Dieta.**
  - **Biología:** un texto corto.
  - En la esquina, una huella y huesos dibujados a lápiz.
- ✅ **Visto o capturado:**
  - **Si solo se ha visto,** el dibujo es un **boceto a lápiz sin color**, como hecho por el jugador. Solo se ven el nombre y el tipo, y las notas salen tachadas o en blanco.
  - **Si se ha capturado,** el dibujo pasa **a color** con su paisaje y se llenan todos los datos.
- **Abajo:** "Aceptar: grito · Volver · ◀▶: página".
- 🔴 Los textos de dieta, hábitat y biología de cada dino están por escribir. Se pueden sacar de las descripciones de `DiseñoDinos.md`.

---

## 7. Pendiente 🔴
- [ ] Confirmar las pestañas de la mochila y los iconos de época.
- [ ] ¿Dinos del jugador de espaldas, empezando por los iniciales?
- [ ] Textos de la Dinorecorder para cada dino.
- [ ] Fondos de combate de cada zona (tundra, bosque, ríos, desierto, volcanes y Espejismo).
