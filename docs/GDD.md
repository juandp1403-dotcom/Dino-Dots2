# GDD — Dino-dots 2: La evolución inminente

> **Documento de diseño del juego (Game Design Document).** Es un documento vivo, igual que el de Dino-dots 1.
> Ubicación: `Dino-Dots2/docs/GDD.md`.
> Documentos del autor para esta parte (son la fuente de verdad de su contenido):
> - `historia.md`: la historia y los diálogos.
> - `personajes.md`: el diseño de los personajes.
> - `DiseñoDinos.md`: el diseño de los dinos (parte de los de Dino-dots 1).
> - `Diseñoataques.md`: los ataques y los estados (parte de los de Dino-dots 1).
> - `tipos.md`: los 11 tipos, la tabla de efectividad y los tipos combinados.
> - `objetos.md`: los objetos, en cuatro secciones (Curas, Objetos, Movimientos y Redes).
> - `aprendizaje.md`: qué ataques aprende cada dino al subir de nivel (los suyos y 4 extra).
> - `docs/diseno/guia_pixel_art.md`: cómo debe ser el pixel art (para la sesión de código y cualquier arte nuevo).
> - `cinematica.md`: el guion animado de la cinemática inicial, escena por escena.
> - `interfaz.md`: el estilo de los menús, el combate, la mochila, la Dinorecorder y la pantalla de título animada.
> - `mundo.md`: el mapa, los pueblos, las tribus, los líderes, las habilidades de viaje y en qué etapa sale cada dino.
>
> Juego anterior: `C:\Users\ASUS\Documents\Juego Dino-dots` (código, `docs/GDD.md`, `docs/HISTORIA.md`, `docs/DISENOS.md`). Versión Android: `C:\Users\ASUS\Documents\Dino-APK`.
> Método: el mismo de Dino-dots 1 (GDD + corte vertical + micro-hitos, un commit por hito).
> Referencia de funcionamiento: **Pokémon Rojo Fuego (GBA)**, solo como referencia de mecánicas y estilo. **No se usan nombres, sprites, música ni recursos de Pokémon.**

**Leyenda** (la misma de Dino-dots 1)
- ✅ **Definido:** viene del autor (sus documentos o lo que pidió en el chat).
- 🟡 **Propuesta:** idea o decisión técnica para avanzar. El autor puede cambiarla.
- 🔴 **[PENDIENTE]:** falta que el autor lo defina.

---

## 0. Instrucciones para la IA que trabaje en este proyecto

1. Lee este GDD completo antes de escribir código. Si hay conflicto, **este GDD manda**, salvo en el contenido de los documentos del autor (historia, personajes, dinos y ataques), que mandan sobre el GDD.
2. Lo que este GDD no cambia **se hereda de Dino-dots 1** (su `docs/GDD.md` y su `docs/PROJECT_CONTEXT.md`): combate, tipos, fórmula de daño, interfaz, controles, estilo visual, sonido, herramientas y pruebas. No lo reinventes: cópialo y adáptalo.
3. Trabaja **un micro-hito por conversación** (sección 14). Un commit por hito: "Hito N: ...". Solo commits locales, sin push, salvo que el autor lo pida.
4. Nombres de nodos, escenas, scripts y variables **en español y en snake_case**; clases en PascalCase. Ids de datos en snake_case sin tildes.
5. Los datos (dinos, movimientos, evoluciones) van en recursos `.tres` dentro de `res://data/`, nunca dentro del código.
6. Los textos de diálogo del autor se copian **tal cual** de sus documentos.
7. El arte del autor está en `C:\Users\ASUS\Pictures\Imagenes Dino-dots` (fuera del repositorio). Se usan **sus píxeles originales** con los importadores de Dino-dots 1 (`tests/herramientas/referencias.py`). Allí también hay imágenes de Pokémon: **no usarlas**.
8. Si algo 🔴 bloquea el trabajo, usa la propuesta 🟡 más cercana y anótalo en la sección 15.

---

## 1. Ficha rápida

| Campo | Valor |
|---|---|
| Título | **Dino-dots 2: La evolución inminente** ✅ (nombre del `README.md` del repositorio) |
| Género | RPG por turnos con criaturas, como Dino-dots 1 ✅ |
| Motor | Godot **4.7.2** estable, GL Compatibility 🟡 (el mismo de la primera parte) |
| Lenguaje | GDScript 🟡 |
| Vista | 2D desde arriba, por casillas de 16 px, pantallas fijas de 15×10 casillas, 240×160 ×4 🟡 (heredado) |
| Plataformas | Windows (un solo .exe, sin archivos aparte) y, más adelante, Android. Sin versión web: con el arte HD pesaba demasiado para cargar en el navegador. |
| Jugadores | 1, sin conexión |
| Punto de partida | El **final malo** de Dino-dots 1 (Sekita ganó), **miles de años después** ✅ |
| Época | El mundo nuevo que queda tras la erupción de **Tova, el Supervolcán**, y el **invierno volcánico** ✅ |
| Gente | ***Homo sapiens* neandertales** ✅ |
| Dinos | **Dinos nuevos**, que evolucionaron junto con los humanos ✅ |
| Gancho | **Evolución** ✅ (en la historia); 🟡 en el juego, los dinos suben de nivel y evolucionan |

**Pitch ✅ (premisa del autor, resumida):** Sekita ganó y el mundo entró en una época volcánica. Humanos y dinos se aliaron y armaron refugios, hasta que Arctodus enfrentó solo a Sekita y la explosión de esa batalla despertó a Tova, el Supervolcán. Tras la lava llegó un invierno volcánico que obligó a humanos y dinos a evolucionar juntos durante miles de años. Hoy, los *Homo sapiens* neandertales y los nuevos dinos se asoman a explorar y pelear en un mundo nuevo, por el afán de sobrevivir.

---

## 2. Punto de partida y cronología ✅

### 2.1 El final de Dino-dots 1 que se toma como base ✅
En la historia original, el jugador **pierde contra Sekita en la cima del volcán**: Sekita le roba la bestia y todo cae en oscuridad.
> **"EL MUNDO CAYÓ. Sekita se adueñó de todo y lo destrozó…"**

**El postgame de Dino-dots 1 no es canon ✅** (el autor, 2026-12-07): no ocurrieron la revancha de la contraparte, la muerte de Albeiro en la cueva ni los desenlaces RENACER o RUINA.

### 2.2 Cronología ✅
| # | Época | Qué pasa |
|---|---|---|
| 1 | Final de Dino-dots 1 | Sekita gana y se adueña de las bestias legendarias. |
| 2 | **Época volcánica** | Sekita destroza el mundo. Muchos humanos se **alían con los dinos** y arman **refugios**. |
| 3 | **El último día** | **Arctodus enfrenta solo a Sekita.** La explosión de esa batalla activa a **Tova, el Supervolcán**. |
| 4 | **La erupción de Tova** | El mundo se sume en terror, caos y lava. |
| 5 | **El invierno volcánico** | La ceniza cubre la atmósfera. Humanos y dinos **evolucionan juntos durante miles de años**. |
| 6 | **Hoy** (Dino-dots 2) | Tras el invierno, los *Homo sapiens* neandertales y los nuevos dinos exploran y pelean en un mundo nuevo para sobrevivir. |

### 2.3 Lo que queda de Dino-dots 1 🔴
Pasaron miles de años: los personajes de la primera parte ya no viven. Falta que el autor defina:
- 🔴 ¿Qué fue de **Sekita**, de **Arctodus** y de **SaberBeast y Mamuthus** después de la explosión? 🟡 Propuesta: nadie lo sabe con certeza; en el mundo nuevo son **leyendas** que cada tribu cuenta a su manera.
- ✅ Los 15 dinos de Dino-dots 1 **siguen existiendo** como especies, con evoluciones nuevas y repartidos por el mapa (`DiseñoDinos.md`, `mundo.md`).
- 🟡 Los lugares de la primera parte pueden aparecer **enterrados en ceniza o roca volcánica**, como ruinas o fósiles reconocibles: el esqueleto del prado, la boca del volcán, el trono de Sekita.

---

## 3. Historia

### 3.1 Premisa ✅
Está escrita por el autor en `historia.md`. Se explica en la **primera cinemática**.

### 3.2 Cinemática inicial ✅/🟡
✅ Cuenta la premisa con imágenes y subtítulos, como en Dino-dots 1.
🟡 Pantallas propuestas (en `historia.md`): Sekita y el mundo volcánico → humanos y dinos en refugios → Arctodus frente a Sekita → la erupción de Tova → el invierno volcánico (pasan miles de años) → un neandertal y un dino nuevo se asoman al mundo nuevo.
🟡 Se hace con las piezas animadas de Dino-dots 1 (`EscenaIntro`, `EscenaViva`, `DinoVivo` y `CaidaMundo`), no con video. La erupción y la ceniza, con partículas 2D.

### 3.3 El protagonista ✅
Un chico de **15–16 años**, algo más avanzado que un neandertal pero sin ser un humano actual: todavía se ve primitivo (el autor). Vive en una cueva del **Pueblo Velecium** con su madre. 🟡 Se elige chico o chica, y el rival es el personaje que no se eligió ✅. Nombre de hasta 8 letras. Diseño en `personajes.md`. El capítulo 1 está escrito en `historia.md`.

### 3.4 La aventura 🔴
La escribe el autor en `historia.md`. Ideas 🟡 que salen de la premisa, por si sirven:
- Las tribus de hoy descienden de los **refugios** de la época volcánica; cada una guarda su versión de la leyenda de Arctodus y Sekita.
- El viaje puede terminar en la **caldera de Tova**, donde empezó todo.
- El tono es de **supervivencia y exploración**: el mundo todavía es nuevo y nadie sabe bien qué hay más allá.

---

## 4. Personajes 🔴
Se diseñan en `personajes.md`, con el mismo formato que usó el autor en Dino-dots 1 (plantilla incluida). El GDD resume aquí la tabla cuando estén definidos, como en Dino-dots 1 (sección 4).

| Nombre | Papel | Dónde aparece | Aspecto |
|---|---|---|---|
| (por definir) | | | |

🟡 Las tribus nuevas pueden llevar rasgos de las de Dino-dots 1 (Guanaco, Tesos, Garrapatos) como guiño a sus antepasados.

---

## 5. Controles ✅ (heredados)
Flechas/WASD para moverse; Z/Espacio/Enter para aceptar; X/Retroceso para volver; Esc/Tab para el menú. En Android, los controles táctiles de `Dino-APK` (cruceta, A, B, START, L para velocidad ×2, R para transparencia).

---

## 6. Sistemas nuevos 🟡

### 6.1 Experiencia y niveles
En Dino-dots 1 todos los dinos estaban a nivel 5 y la experiencia quedó fuera de alcance. Aquí entra, porque sin ella no hay evolución.

**Lo que definió el autor** ✅
- Los niveles van del **5 al 30**. Ningún dino aparece por debajo del 5, y los **legendarios salen a nivel 30**.
- **El total de cada dino** (300, 460, 600…) **es su máximo**: lo que tiene a nivel 30. Las estadísticas suben con el nivel hasta llegar a ese total.
- Subir de nivel no debe sentirse ni muy fácil ni muy tedioso.

**Estadísticas según el nivel** 🟡
- El reparto de cada especie se genera una vez por partida, igual que en Dino-dots 1 (alta, normal y baja, con azar). Ese reparto es el de **nivel 30**.
- En cualquier otro nivel, cada estadística es una parte de ese máximo:

  `factor(nivel) = (nivel + 20) / 50` → **50 % a nivel 5**, 70 % a nivel 15 y **100 % a nivel 30** (sube un 2 % por nivel).
  `estadística(nivel) = round(estadística_máxima × factor(nivel))`
  `PS máximos(nivel) = round((PS_máximo + 30) × factor(nivel))`

  Ejemplo: un dino con PS 50 tiene 40 PS máximos a nivel 5 y 80 a nivel 30.
- **Daño:** se usa la fórmula de Dino-dots 1 multiplicada por el factor del nivel del atacante.

  `daño = Potencia × (A / D) × 0.4 × factor(nivel del atacante) × efectividad × azar(0.85–1.00)`

  Así, entre dos dinos del mismo nivel un combate dura lo mismo a nivel 5 que a nivel 30: de 4 a 7 turnos, como en Dino-dots 1. Un dino de más nivel pega más y aguanta más: 5 niveles de diferencia dan cerca de un **40 % de ventaja**.
- **Al evolucionar**, el dino mantiene su nivel y pasa a usar el total de su nueva especie. T-Rey a nivel 16 tiene 216 de total (72 % de 300); al convertirse en T-Doom pasa a 331 (72 % de 460). Es un salto que se nota.
- Los valores fijos (Poción 20, quemadura 3, veneno de 2 a 12) pesan más al principio, cuando los dinos tienen menos PS. Es lo esperado, como en Rojo Fuego.

**Experiencia** 🟡
- Para pasar del nivel *n* al siguiente hacen falta **`3 × n²`** puntos: 75 en el nivel 5, 300 en el 10, 1200 en el 20 y 2523 en el 29. (Antes era `2 × n²`; se subió al añadir más entrenadores y el equipo de 6, para que el jugador no se pase de nivel.)
- Al vencer a un dino rival se ganan **`total de su especie / 10 × su nivel / 5`** puntos. Ejemplo: un Criolophus (320) de nivel 6 da 38.
  - **×1.5** si es de un entrenador o de un líder.
  - **×0.5** si el dino ganador le saca 5 niveles o más, para que no rinda farmear dinos débiles.
- **Reparto:** el dino que luchó se lleva el **100 %** y los demás del equipo que no estén debilitados se llevan el **50 %**. Así el equipo no se queda atrás y no hay que entrenar a cada uno por separado.
- **Ritmo resultante** (calculado contra dinos salvajes del mismo nivel):

  | Nivel | Combates para subir uno |
  |---|---|
  | 5–8 | 2.5–4 |
  | 11–17 | 5–7 |
  | 20–29 | 7–9 |

  En total, unos **150 combates salvajes** llevan a un dino del 5 al 30. Los entrenadores (×1.5) y el reparto al equipo lo acortan mucho.
- **Comprobado con una simulación** de la partida, con los ~70 entrenadores, los líderes de `mundo.md` y unos pocos salvajes por zona:
  - Si el jugador usa más a un dino (el 40 % de los combates), ese dino llega a cada líder **con el nivel de su as**.
  - Si reparte los combates entre los 6, el equipo llega **uno o dos niveles por debajo**.

  Así no hace falta farmear, pero tampoco se arrasa. Con `2 × n²` el dino principal iba 3–6 niveles por encima de los líderes del segundo y tercer nudo.

### 6.2 Evolución
✅ En la historia, humanos y dinos **evolucionaron juntos**. 🟡 En el juego, eso se ve en que los dinos del jugador evolucionan:
- Cada dino que evoluciona tiene una **especie siguiente** con su propio total, perfil y ataques (los diseña el autor en `DiseñoDinos.md`).
- Al llegar a cierto nivel **al final de un combate**, el dino evoluciona con una animación (destello, silueta, nueva forma) y su grito nuevo.
- ✅ **Se puede cancelar**, como en Rojo Fuego (el autor aprobó la recomendación, 2026-12-07): pulsando X / B mientras cambia de forma. El dino vuelve a intentarlo en su **siguiente subida de nivel**, o al instante con un **Ámbar** (`objetos.md`), que no se puede cancelar.
- Al evolucionar, el dino **conserva** su nivel y sus PS y PA en proporción; cambia de sprite, de estadísticas y de ataques.
- Solo evolucionan los dinos que **subieron de nivel** y ya tienen el de su evolución. Por eso un dino que llega pasado su nivel (Don Cambalache) evoluciona al subir el siguiente ✅ (`mundo.md`).

### 6.3 Objetos ✅
Están en `objetos.md`, en cuatro secciones ✅: **Curas** (Poción, Superpoción), **Objetos** (Ámbar 🟡), **Movimientos** (Hierba Med.) y **Redes**.

### 6.3.1 Captura con redes 🔴
Que haya **redes** ✅ significa que en Dino-dots 2 **se pueden atrapar dinos**, algo que Dino-dots 1 no tenía. ✅ Cada red es mejor que la anterior (el autor, 2026-12-12): **Red básica** ×1, **Red resistente** ×1,75, **Red potente** ×2,5 y **Red de hierro** ×4. La de hierro no asegura la captura, pero atrapa a un legendario a PS completos en **10 intentos como mucho** (la 10.ª atrapa siempre). Al lanzarla, la red envuelve al dino y se ve el bulto oscuro dentro; si se rompe, la rompe a su manera según el tipo del dino (se quema, se empapa, se congela, se desgarra…). 🟡 Probabilidad: `dificultad de la especie × red × vida × estado` (`objetos.md`, sección Redes). Los que no caben en el equipo van al corral de Rufina 🟡. Se usan con los **dinos salvajes** (6.3.2) y un lugar donde guardar los dinos que no caben en el equipo de 6 ✅.

### 6.3.2 Dinos salvajes ✅/🟡
✅ **Hay combates contra dinos salvajes** (el autor, 2026-12-07). Son los dinos que se pueden atrapar con las redes.
- ✅ Aparecen en la **hierba alta**, como en Pokémon, en parches que no cubren todo el mapa. 🟡 Un 10 % por paso. Cada zona tiene su versión de hierba alta (nevada, helechos, juncos, matorral, ceniza, escarcha en cuevas) y en el agua profunda salen al ir montado (`mundo.md`, sección 3).
- 🟡 Cada zona tiene su lista de dinos y un rango de niveles.
- 🟡 Un salvaje lucha con **un solo dino** y la IA `azar` de Dino-dots 1.
- ✅ Al ganar se gana **experiencia y 15 monedas** (el autor, 2026-12-12), para no quedarse sin redes.
- ✅ **HUIR vuelve, solo en los combates salvajes** (el autor, 2026-12-07). Contra entrenadores sigue sin existir. Las acciones son **LUCHAR / DINOS / MOCHILA / HUIR** con salvajes y **LUCHAR / DINOS / MOCHILA** con entrenadores.
- ✅ **Huir funciona siempre**, sin importar la Velocidad (el autor, 2026-12-07). El combate termina al instante, sin ganar ni perder nada.
- 🟡 Perder contra un salvaje cuenta como cualquier derrota (−15 monedas, equipo curado en la última curación).

### 6.3.3 Dinorecorder ✅
La libreta que da el profesor Farmsworth: es la enciclopedia de dinos del juego.
- ✅ Cada dino que el jugador **ve** se anota en una hoja, como si lo hubiera **dibujado él mismo**: a lápiz, **sin color**, en papel, con la entrada del dino y sus datos.
- ✅ Para tener **todos los datos** hay que **capturarlo**.
- 🟡 Visto: el boceto, el nombre y el tipo. Capturado: además, el peso, el tamaño, la zona donde vive, los ataques que aprende (`aprendizaje.md`) y un texto corto.
- 🟡 Arte: cada sprite de dino pasado a línea de lápiz sobre fondo de papel (se puede generar desde el sprite).

### 6.3.4 Ataques por nivel ✅
Cada dino aprende sus ataques y 4 extra de otros dinos al subir de nivel (`aprendizaje.md`). Los extra nunca son emblema ni de los más fuertes: son un plus.

### 6.3.5 Intercambio de dinos (Don Cambalache) ✅/🟡
✅ Un NPC de los ríos cambia **uno de tus dinos** por otro del **mismo nivel** y de un **tipo fuerte** contra él. **Avisa qué dino es** antes de cambiar, y **no acepta dinos muy fuertes ni evoluciones** (el autor).
- 🟡 Solo acepta formas base de total 330 o menos. Lo que da es fijo para cada dino: tabla en `mundo.md`, 10.1.
- 🟡 El dino nuevo llega con la vida llena y los 4 últimos ataques de su nivel.

### 6.3.6 El Mapa ✅
✅ La madre se lo da al jugador la primera vez que vuelve a casa con su dino ("Con esto sabrás en qué parte del mundo estás. Cuídalo."). Es un **objeto clave** del bolsillo OBJETOS de la mochila (el primero); al usarlo se abre.
- ✅ **Aspecto** (el autor, 2026-12-19, cambia el pergamino sepia): como el **mapa de la región de Rojo Fuego**, simple y a color, visto desde lo alto: la tundra nevada, la montaña con su lago, el bosque, la ladera, la selva, el río que baja al pantano, el Gran Lago con la pirámide, el desierto con su cañón y los volcanes (dibujo de Gemini sobre el boceto de las regiones).
- ✅ **Qué muestra:** los **pueblos como cuadros grandes** (rojos), las **rutas como cuadros chicos** (amarillos) y los **santuarios** de los legendarios como rombos; los caminos que los unen (a trazos azules los de agua, blancos los de vuelo). Lo que aún no se ha visitado se ve, pero apagado (gris).
- ✅ Una **flecha azul** bota donde está el jugador y una **estrella** marca por dónde sigue la historia; la franja lo dice con palabras ("Vence a Caudal en la plataforma…").
- ✅ Con las flechas el cursor salta al lugar más cercano en esa dirección; la caja dice su nombre, si es pueblo, ruta o santuario, la región, "Estás aquí" o "Sin visitar", y una descripción corta. La caja sube cuando el cursor está abajo.
- ✅ **Pueblo Espejismo** no sale hasta que la madre lo marca (tras vencer a Lumbre).
- ✅ Con el vuelo, este mismo mapa sirve para elegir a qué **lugar ya visitado** volar (6.3.8).

### 6.3.7 Cambio por un dino de Tierra (Greda) ✅/🟡
✅ Una entrenadora de los volcanes cambia uno de tus dinos por **uno de Tierra al azar**, que depende del dino que ofreces. Los legendarios no cuentan, y pregunta si de verdad quieres cambiar (el autor).
- 🟡 Sí acepta evoluciones. Da uno del mismo nivel y de fuerza parecida: forma base por forma base y evolución por evolución. Tabla en `mundo.md`, 12.1.

### 6.3.8 Habilidades de viaje ✅
- ✅ **Montar un dino acuático** (lo enseña Caudal, líder 4) y **volar** (lo enseña la tribu de la Arena al vencer a la líder 6, Ocre ✅).
- ✅ Para usarlas **solo hace falta un dino de Agua o uno Volador en el equipo**.
- ✅ **Montar un dino acuático** (Hito 15, diseño del autor): con la habilidad y un dino de Agua, `aceptar` mirando al agua pregunta «¿Montar a …?»; el jugador salta al agua y va **de pie sobre una silueta genérica de dino azul con su espuma** (la misma para todos los dinos, 4 direcciones; `Imagenes evolucion/objetos/montura_agua.png` → `montura_dd2.py`). La montura se separa del dibujo del chico y se dibuja encima la hoja real del jugador o de la jugadora, así que sirve para los dos. Los dos se mecen con el agua; al pisar tierra se baja y el dino se hunde. En el agua profunda (más oscura) salen dinos de agua.
- ✅ **Volar** (Hito 18): como el Vuelo de Pokémon Rojo Fuego.
  1. **Cuándo:** fuera de combate, al aire libre, con la habilidad (bandera `habilidad_volar`, la da Ocre) y un dino que de verdad vuela. **VOLAR** sale en el submenú de ese dino en la pantalla del equipo (DATOS · VOLAR · MOVER · VOLVER). **Phorusrhacos y Titanis** (aves del terror, corren) y **Fulgopetauro** (solo planea) son Voladores pero no llevan a nadie.
  2. **Avisos:** sin la habilidad, «La tribu de la Arena enseña a hacerlo»; en cuevas, carpas, tiendas y casas, «¿Volar en interiores? No seas loco.» (o «loca», según quien juegue); en el agua, «Pisa tierra primero».
  3. **Destino:** se abre el Mapa de mamá (6.3.6) en modo volar: solo se eligen lugares ya visitados; los demás salen en gris. El jugador llega a **donde se llega a ese mapa la primera vez** (su punto `Inicio`). Excepciones: el Río Grande (todo es agua) y el Paso del Glaciar (cueva) no reciben vuelos; en el Pantano Relámpago (su llegada es en el agua) se aterriza junto a Rufina.
  4. **Despegue y llegada:** «¡…, a volar!», el grito del dino; un pterosaurio genérico baja, recoge al jugador, que queda colgado de sus patas, y sube fuera de la pantalla; fundido; en el mapa nuevo entra desde arriba, lo deja de pie mirando abajo y se va. Volar guarda el mapa nuevo.
  5. **Arte:** los dibujos del autor (`objetos/vuelo_dino_chico.png` y `vuelo_dino_chica.png`) repintados por Gemini con el mismo pterosaurio verdeazulado para los dos (`vuelo_dino_*_gemini.png`) → `python tests/herramientas/vuelo_dd2.py [--vista carpeta]` → `personajes/vuelo_jugador.png` y `vuelo_jugadora.png` (4 cuadros de 64 px: abajo, arriba, izquierda, derecha; HD ×4). Para bajar a recoger se recorta solo el dino.
  6. **Código:** `Vuelo` (`scripts/niveles/vuelo.gd`: `puede_volar`, `impedimento`, `despegar`, `aterrizar`), `MapaMundo.escena_de` / `punto_aterrizaje` / `se_puede_aterrizar`, `PantallaMapa.puede_volar_a`, `EstadoJuego.llega_volando`. Prueba: `tests/prueba_vuelo.gd`; capturas: `tests/herramientas/captura_vuelo.gd`.

### 6.4 Lo que se hereda sin cambios ✅
Tabla de tipos y estadísticas por tipo, fórmula de daño, golpe crítico (7.8 %, ×1.5), etapas, estados (quemadura, parálisis, retroceso, recarga, no consecutivo, aturdir; nuevos: congelado y envenenado, ver `Diseñoataques.md`), PA, IA del rival, ~~equipo de hasta 5 dinos~~ → ✅ **el equipo pasa a ser de 6 dinos** (el autor, 2026-12-07), acciones **LUCHAR / DINOS / MOCHILA** (HUIR solo con salvajes, 6.3.2), −15 monedas al perder, curación, guardado en `user://save.json`, pantalla de combate estilo GBA, animación y sonido propios de cada ataque.

✅ **Tipos nuevos y combinados:** ver la sección 9 y `tipos.md`. La tabla de tipos de Dino-dots 1 **no** se hereda.

---

## 7. Niveles 🔴
✅ **Lo nuevo del autor** (detalle en `mundo.md`):
- Cinco etapas: tundras heladas, bosque y ladera, tribus entre ríos, desiertos y volcanes.
- Cerca de 10 pueblos, a los que se llega por tierra, por agua y, con el vuelo, a todos.
- Habilidades para montar un dino acuático y para volar.

🔴 **Esto choca con la regla de Dino-dots 1** de una pantalla por nivel, siempre hacia el norte: ahora el mapa se conecta en varias direcciones, hay zonas de agua y viaje rápido. Hay que decidir cómo se construye el mapa (12.2).

Dependen de la historia. Reglas heredadas de Dino-dots 1 🟡: **una pantalla fija de 15×10 casillas por nivel**, las salidas que hacen avanzar la historia **siempre al norte**, y una salida al sur para volver al nivel anterior.

🟡 Paisajes que salen de la premisa:
- Campos de **ceniza** y **roca volcánica** enfriada (obsidiana), con restos del invierno: nieve gris, hielo.
- **Refugios** de las tribus, excavados en la roca o hechos con huesos y pieles.
- Bosques y praderas **nuevos** que vuelven a crecer.
- **Ruinas** del mundo de Dino-dots 1 asomando entre la roca.
- La **caldera de Tova**.

🟡 La paleta ocre y tierra de Dino-dots 1 se amplía con grises de ceniza, azules fríos del invierno y el verde del mundo que renace.

### 7.1 Equipos de los rivales 🟡
En `mundo.md`: los equipos de los 8 líderes (de 2 a 6 dinos), unos 70 entrenadores repartidos por rutas y pueblos, un rival que aparece 6 veces y los guardianes de la Pirámide.

### 7.2 Finales y postgame ✅
✅ Lo escribió el autor (detalle en `historia.md`, capítulo 6, y `mundo.md`, sección 13):
- Tras vencer a Lumbre se abre **Pueblo Espejismo**, una cueva de rocas brillantes con ancianos sabios adornados con gemas. Todos repiten la frase del espejismo: «Este mundo y sus dinos caerán en caos…».
- En la cima de las gemas se forma el **espejismo de Sekita**. Con ayuda de sus dinos guardó parte de su energía para ver el mundo nuevo y para una última batalla. Cuenta el pasado: cómo lo logró todo, la derrota del protagonista de Dino-dots 1 y el caos.
- **Combate final:** el inicial fuerte contra el del jugador, Mamuthus y SaberBeast, y otros 3 dinos de Dino-dots 1, **todos en su última evolución** (🟡 a nivel 30).
- **Dos finales:**
  - **Al perder,** el protagonista vuelve volando a casa y la pantalla final es con su madre en la tundra.
  - **Al ganar,** Sekita se desvanece y la pantalla final es con su madre en la cima de las gemas, junto a una piedra que parece un rubí.
  - El texto final: "Gracias por jugar esta aventura / Ahora evoluciona y cubre tus debilidades / Como hicieron los dinos con el tiempo."
- **Postgame:** si se perdió, se puede volver a retar a Sekita para ver el final de ganar. Una vez vencido, todos los líderes aceptan revancha con su equipo en la última evolución y a nivel 30.

---

## 8. Dinosaurios ✅/🔴 (el autor los está diseñando)

### 8.1 Plantilla para cada dino nuevo
El autor los diseña en `DiseñoDinos.md` y sus ataques en `Diseñoataques.md`, con el formato de Dino-dots 1. Para que la IA pueda pasarlos a datos sin preguntar, cada dino necesita:

```
Nombre:
Tipo:
Inspiración: (qué animal real)
Colores: (principal y detalles)
Detalle clave / personalidad:
¿Es inicial?: sí / no
¿Evoluciona?: de quién viene → en quién se convierte, y a qué nivel

Ataques (4):
  Nombre — tipo — PA — potencia — precisión (si no se dice, 100 %) — efecto

Estadísticas:
  Total:
  Altas:
  Normales:
  Bajas:
```

Las estadísticas son las mismas 6 de Dino-dots 1: **PS, Ataque, Defensa, Ataque Especial, Defensa Especial y Velocidad**. Los valores exactos siguen siendo **aleatorios en cada partida** respetando el total y el perfil.

**Efectos que ya existen en el motor** (un ataque nuevo que use solo estos no necesita lógica nueva, solo su animación y su sonido): subir o bajar una estadística 1 punto, quemar, retroceder, aturdir, robar vida (%), varios golpes (de X a Y), descansar un turno después, no se puede usar seguido, se hace daño si falla, curar, prioridad (actúa primero), bloquear al rival un turno.

### 8.2 Los dinos de Dino-dots 1 ✅
✅ **Siguen existiendo** como especies, cada uno con su evolución nueva (`DiseñoDinos.md`), y salen por el mapa (`mundo.md`). SaberBeast, Mamuthus y Arctodus dejan de ser legendarios.

| Tipo | Dinos de Dino-dots 1 |
|---|---|
| Fuego | T-Rey, Veloraz, Carnivex, Dracobeast |
| Agua | Mozza, Ictiorey, Dunkletipus, Spirokraken |
| Planta | Trice, Parasiphon, Brontopress, Estegostrius |
| Tierra | SaberBeast, Mamuthus, Arctodus |

~~🟡 Propuesta: que fueran los ancestros de los dinos nuevos.~~ Descartada: el autor les dio evoluciones directas.

### 8.3 Dinos nuevos 🔴
| # | Hueco (propuesta) | Diseño |
|---|---|---|
| 1–3 | Tres iniciales (uno de Fuego, uno de Agua y uno de Planta, como en Dino-dots 1) | 🔴 |
| 4–6 | Sus evoluciones | 🔴 |
| 7+ | El resto de dinos nuevos (Tierra necesitaba más especies) | 🔴 |
| — | ¿Un legendario nuevo? | 🔴 |

Los huecos son una propuesta: el autor manda.

### 8.4 Arte de los dinos ✅ (como en Dino-dots 1)
- Sprites de combate de frente, mirando a la izquierda y apoyados abajo (`SpriteDino`). El dino del jugador es el de frente reflejado.
- ✅ **Reglas del autor para Dino-dots 2:**
  1. Que se parezcan lo más posible a las referencias, en el estilo del juego.
  2. **Las preevoluciones miden un 25 % menos que su evolución final.**
  3. Se mantienen los diseños de las imágenes de Gemini.
- **Los 55 sprites ya están hechos** en `arte/dinos/`, con la hoja de revisión `arte/dinos_vista.png`. Desde el hito 4 están en `assets/sprites/dinos/` y cada especie los usa como `sprite_frente`.
  - Las hojas de referencia del autor tienen varios dinos cada una y no son pixel art en cuadrícula: son imágenes de 672×378 ampliadas ×4.
  - `herramientas/recortar_referencias.py` recorta cada dino y le quita el fondo.
  - `herramientas/sprites_dinos.py` lo reduce con el mismo método de Dino-dots 1 (`referencias.reducida`: colores reales, sin difuminar), le pone un contorno oscuro de un píxel y lo deja mirando a la izquierda.
- **Tamaños** (medidos como la raíz del área visible):
  - Evoluciones finales: hasta 66, dentro de una caja de 112×96 px.
  - Preevoluciones: el 75 % de su final.
  - Elasmodraco: 62.
  - Legendarios: 72–74, dentro de una caja de 124×104 px.
  - Para cumplir la regla 2 sin pasarse de la pantalla, se redujeron 10 sprites de Dino-dots 1: Veloraz, Dracobeast, Ictiorey, Spirokraken, Trice, Brontopress, Estegostrius, SaberBeast, Mamuthus y Arctodus. T-Rey, Carnivex, Mozza, Dunkletipus y Parasiphon quedan igual.
- Cada especie necesita su **grito** (`assets/audio/gritos/<id>.wav`, sintetizado con `generar_sonidos.py`).
- Cada ataque nuevo necesita su **animación** (`AnimacionAtaque._<id>`) y su **sonido** (`efectos/ataque_<id>.wav`).

---

## 9. Tipos ✅
Definidos en `tipos.md`. Hay **11 tipos**: Normal, Fuego, Agua, Planta y Tierra (de Dino-dots 1), más Hielo, Eléctrico, Volador, Lucha, Hierro y Dragón ✅. Los dinos pueden tener **dos tipos** ✅. Las interacciones se copian de Pokémon ✅: ×2 / ×½ / ×0, y con dos tipos se multiplican los valores. **Tierra cambia** y pasa a funcionar como la Tierra de Pokémon ✅.

🟡 En el código, `TablaTipos.efectividad()` recibe el tipo del ataque y la **lista** de tipos del dino, y `DinoEspecie` pasa de `tipo` a `tipos: Array[StringName]` (uno o dos).

## 10. Combate ✅ (heredado) + 🟡 lo nuevo
Igual que Dino-dots 1, más:
- Mensaje de experiencia al vencer a un dino y de subida de nivel.
- Barra de experiencia bajo la de PS del dino del jugador.
- Evolución al terminar el combate (6.2).

## 11. Economía 🟡
Heredada: −15 al perder; la curación es gratis (Rufina). Hay **combates salvajes** ✅ (6.3.2): dan experiencia y 15 monedas ✅; los entrenadores pagan más, y su premio crece con el nivel de su as, a la par que los precios de la tienda ✅.
- ✅ Todos los objetos tienen un valor; la tienda es la de Harry (`objetos.md`).
- ✅ Hay 4 curas: Poción (20 PS), Superpoción (40), Poción grande (80 🟡) y Megapoción (todo 🟡).
- 🟡 **Monedas:**
  - Entrenador: 10 × el nivel de su as.
  - Jefe de banda: 20 × su nivel.
  - Líder: 40 × su nivel.
  - En total, unas 20 000 en todo el juego.
- 🟡 **Precios**, de 40 (Red, Musgo fresco) a 3000 (Red metálica).

---

## 12. Sistemas técnicos 🟡

### 12.1 Base del proyecto
Dino-dots 2 **empieza como una copia del proyecto de Dino-dots 1** (`Juego Dino-dots`, Godot 4.7.2), sin `.godot/`, `build/` ni `despliegue/web`, y se renombra. Así se conservan desde el primer día: autoloads (`Sonido`, `Catalogo`, `EstadoJuego`, `Transicion`, `Dialogo`), motor y pantalla de combate, menús, mapas, cinemáticas, herramientas de arte y sonido, y las pruebas.

Después se quita lo que es exclusivo de la primera parte (niveles, cinemáticas y textos de la historia) y se añade lo nuevo.

### 12.2 Cambios en los datos
- `DinoEspecie`: nuevos campos `evoluciona_a: StringName` y `nivel_evolucion: int`.
- `DinoInstancia`: nuevo campo `experiencia`; el `nivel` deja de estar fijo en 5.
- `Balance`: constantes de experiencia, niveles y evolución.
- Guardado: `save.json` versión 3 (con experiencia). No se importa la partida de Dino-dots 1: el canon es fijo (sección 2).

### 12.3 Plataformas
- **Windows:** `export_presets.cfg` como en Dino-dots 1.
- **Web:** descartada (2026-12-20): el arte HD hacía la carga demasiado lenta.
- **Android:** los cambios de `Dino-APK` (`scripts/movil/`, controles táctiles, icono) entran **desde el principio** en el proyecto, no en una copia aparte. 🔴 Firma: ¿la misma llave que Dino-dots 1 o una nueva? (Es otra app, así que puede ser nueva.)

---

## 13. Fuera de alcance en esta versión
- Multijugador, mundo abierto, mapas aleatorios, diálogos con ramas.
- Importar la partida de Dino-dots 1.

---

## 14. Micro-hitos 🟡 (un commit por hito)

| Hito | Qué se construye | Criterio de aceptación |
|---|---|---|
| **0 · Proyecto** ✅ | Copia del proyecto de Dino-dots 1, renombrado; Android integrado; `PROJECT_CONTEXT.md` nuevo; todas las pruebas heredadas pasan | F5 abre el título de Dino-dots 2 y `bash tests/ejecutar_pruebas.sh` pasa |
| **1 · Experiencia y niveles** ✅ | `experiencia`, `nivel`, fórmula de 6.1, barra de experiencia, mensajes | Prueba: un dino sube de nivel tras ganar y sus stats respetan el perfil |
| **2 · Evolución** ✅ | `evoluciona_a`, animación de evolución, Ámbar | Prueba: un dino evoluciona al nivel indicado y conserva PS y PA en proporción |
| **3 · Dinos nuevos (datos)** ✅ | Las especies y ataques del autor en `.tres` | `prueba_catalogo.gd` comprueba todos contra `DiseñoDinos.md` y `Diseñoataques.md` |
| **3b · Combate con los efectos nuevos** ✅ | Parálisis, congelado, envenenado, atrapado, carga, aturdir, crítico alto, ignora la Defensa, siempre último, potencias condicionales, Contraplaca, Ataque en manada, Ira del Rey; aprender ataques al subir de nivel (`aprendizaje.md`) y equipo de 6 | `prueba_efectos.gd` prueba cada efecto y estado; `prueba_aprendizaje.gd`: un dino aprende y olvida ataques al subir de nivel |
| **4 · Arte y sonido de los dinos nuevos** ✅ | Sprites del autor, gritos, animación y sonido de cada ataque | `prueba_sonido.gd` exige grito, sonido y animación de todos los dinos y ataques; tiras de captura de los 79 ataques nuevos (`captura_ataques.gd`) |
| **5 · Cinemática inicial** ✅ | La premisa de `historia.md`: refugios, Arctodus contra Sekita, Tova, el invierno, el mundo nuevo; título animado | Se ve completa, se puede saltar y termina en el título (`prueba_inicio.gd`, `captura_intro.gd`) |
| **6 en adelante · Niveles** | Uno por nivel, cuando la historia esté escrita | Cada nivel se juega de la entrada a la salida, perdiendo y ganando |
| **Finales y postgame** | Lo que defina el autor | Se ven completos y vuelven al título |
| **Balance** | Niveles de los rivales y experiencia | 100 partidas simuladas: el jugador llega con el nivel previsto a cada líder |
| **Exportar** | Windows, web y Android | Los tres funcionan fuera de Godot |

🟡 Los hitos 0 a 2 **no dependen de la historia ni de los dinos nuevos**: se pueden hacer mientras el autor diseña. El 5 ya se puede hacer con la premisa.

---

## 15. Decisiones pendientes 🔴

**Historia y mundo:**
- [x] ~~¿El canon es RUINA o solo el final malo?~~ **Solo el final malo**; el postgame no ocurrió (2.1). Autor, 2026-12-07.
- [x] ~~¿Cuánto tiempo pasó?~~ **Miles de años** (2.2). Autor, 2026-12-07.
- [ ] ¿Qué fue de Sekita, Arctodus, SaberBeast y Mamuthus tras la explosión? (2.3)
- [x] ~~¿Siguen existiendo los dinos de Dino-dots 1?~~ **Sí**, como especies con evoluciones (`DiseñoDinos.md`, `mundo.md`).
- [ ] El protagonista: su diseño y su origen (3.3, `personajes.md`).
- [ ] La aventura completa con diálogos (`historia.md`).
- [ ] Finales y postgame (7.2).

**Dinos y combate:**
- [ ] Diseños de los dinos nuevos (`DiseñoDinos.md`) y sus ataques (`Diseñoataques.md`).
- [x] ~~¿Hay tipos nuevos?~~ Sí: Hielo, Eléctrico, Volador, Lucha, Hierro y Dragón, con tipos combinados (`tipos.md`). Autor, 2026-12-07.
- [x] ~~Escala de efectividad~~ **×2 y ×½** (y ×0), como en Pokémon. Autor, 2026-12-07.
- [x] ~~¿Bonificación por mismo tipo?~~ **No** hay bonificación. Autor, 2026-12-07.
- [x] ~~¿Hay dinos de tipo Normal?~~ **No**: Normal solo existe para los ataques. Autor, 2026-12-07.
- [ ] Las demás pendientes de `tipos.md` (estadísticas de los tipos nuevos, segundo tipo de los de Tierra).
- [x] ~~¿Se puede cancelar una evolución?~~ **Sí**, como en Rojo Fuego (6.2). Autor, 2026-12-07.
- [x] ~~¿Hay combates salvajes?~~ **Sí** (6.3.2). Autor, 2026-12-07.
- [x] ~~¿Vuelve HUIR?~~ **Sí, solo en los combates salvajes** (6.3.2). Autor, 2026-12-07.
- [x] ~~¿Huir puede fallar?~~ **No, funciona siempre** (6.3.2). Autor, 2026-12-07.
- [ ] Cómo funciona la captura con redes (6.3.1 y `objetos.md`).
- [ ] Nivel máximo y niveles de los rivales (6.1 y 7.1).

**Técnico:**
- [ ] Llave de firma de Android (12.3).

### 15.1 Decisiones tomadas durante la implementación
El autor aprobó las decisiones de los hitos 0 y 1 ("me gustan tus recomendaciones, déjalas", 2026-12-07): pasan de 🟡 a ✅.

| Hito | Decisión |
|---|---|
| 0 | Android va en el mismo proyecto: el autoload `Movil` solo se activa con la característica `mobile`, así que PC y web no cambian. La escena principal en móvil se elige con `run/main_scene.mobile`. ✅ |
| 0 | Paquete Android nuevo, `com.juanes.dinodots2`: Dino-dots 2 se instala aparte de Dino-dots 1. La llave de firma sigue pendiente (12.3). ✅ |
| 0 | El contenido de Dino-dots 1 (niveles, cinemáticas, finales, especies y movimientos) se queda con sus pruebas hasta que lo reemplace el hito que toque. ✅ |
| 0 | `arte/` y `herramientas/` llevan `.gdignore`: son material de trabajo y Godot no los importa. ✅ |
| 0 | Título: logo "DINO-DOTS 2" y subtítulo "La evolución inminente". ✅ |
| 1 | `DinoInstancia.stats` sigue guardando el reparto de **nivel 30** (el máximo); el combate usa `stat_actual()` y `ps_max()`, ya escaladas. Los dinos del juego nacen a nivel 5 (`EstadoJuego.crear_dino(id, nivel)`). ✅ |
| 1 | Los PS que se suman a la potencia (Embestida) y los de la fórmula de los ataques Normal son los de **nivel 30**: el nivel ya cuenta una vez en el factor del daño, y así no se aplica dos veces. ✅ |
| 1 | Al subir de nivel, los PS actuales suben lo mismo que los máximos (el daño recibido se conserva). Un dino debilitado sigue debilitado. ✅ |
| 1 | La experiencia se reparte **al debilitar a cada dino rival**, no al final del combate. El que luchaba la recibe solo si sigue en pie. Los del banco salen en un solo mensaje ("El resto del equipo también ganó experiencia.") y cada subida de nivel en el suyo. ✅ |
| 1 | Los dinos en el nivel 30 no ganan experiencia ni ven el mensaje. ✅ |
| 1 | Se ve el nivel ("Nv5") en los recuadros del combate, en la pantalla del equipo y en la hoja de datos, que también tiene una barra de EXP. Sonidos nuevos: `experiencia` y `subir_nivel`. ✅ |
| 1 | Guardado versión 3 con `nivel` y `experiencia` por dino; los guardados de la versión 1 se siguen leyendo (sus dinos quedan a nivel 5). ✅ |
| 1 | Aún no se aprenden ataques al subir de nivel (`aprendizaje.md`): llega con los datos de los dinos nuevos (hito 3). ✅ |
| 2 | La evolución pendiente es una marca del dino (`evolucion_pendiente`) que se pone al subir de nivel si ya tiene el de su evolución. Se guarda en la partida. Un dino debilitado al acabar el combate la conserva para el siguiente. 🟡 |
| 2 | Las evoluciones ocurren al cerrar la pantalla de combate, ganes o pierdas, una tras otra en el orden del equipo. 🟡 |
| 2 | Hasta que lleguen los ataques por nivel (hito 3b), la forma nueva usa los 4 ataques de su especie y cada hueco conserva la proporción de PA del anterior. 🟡 |
| 3 | Los `.tres` se generan **leyendo los documentos del autor** (`generar_datos_dd2.gd` con `LectorDiseno`), y `prueba_catalogo.gd` los vuelve a leer y compara: si el autor cambia un documento, la prueba lo avisa. Los efectos de los ataques nuevos se escriben a mano en el generador, y la prueba comprueba que cada uno aparece en el texto del documento y que sus porcentajes coinciden. 🟡 |
| 3 | El hito 3 es **solo datos y tipos**. La tabla de 11 tipos de `tipos.md` (con ×0 y tipos combinados), las estadísticas de cada tipo y las inmunidades ya funcionan en combate. Los estados y efectos nuevos, el aprendizaje por nivel y el equipo de 6 pasan a un **hito 3b** nuevo, antes del arte. Mientras tanto, aturdir funciona como el retroceso de Dino-dots 1. 🟡 |
| 3 | Tipo doble: `tipo` (principal, el primero que nombra `DiseñoDinos.md`) y `tipo_secundario`. Ningún dino es Normal. Dracobeast e Ictiorey no dicen su tipo en el documento: siguen siendo Fuego y Agua. 🟡 |
| 3 | Números: los 15 de Dino-dots 1 no cambian (1–15) y los 40 nuevos van del 16 al 55 en el orden de `DiseñoDinos.md`. La base de datos tiene una columna nueva `tipo_secundario`. 🟡 |
| 3 | Cambian dos dinos de Dino-dots 1 según `DiseñoDinos.md`: SaberBeast y Mamuthus suman 320 (antes 360). RompeHuesos **aturde** (antes hacía retroceder). Los demás ataques de Dino-dots 1 ya coincidían con `Diseñoataques.md`. 🟡 |
| 3 | El contenido heredado de Dino-dots 1 (líderes, regalos, Sekita) sigue sorteando solo entre sus 15 especies, hasta que lo reemplacen los niveles nuevos. 🟡 |
| 3 | Hasta el hito 4, los dinos nuevos se ven como una caja de su color, no gritan y sus ataques usan una animación de Dino-dots 1 según la categoría (daño, estado o cura). `prueba_sonido.gd` solo exige lo de Dino-dots 1 hasta entonces. 🟡 |
| 3 | Colores de los tipos nuevos: los de carta de `tipos.md`; los 4 de Dino-dots 1 conservan los suyos. Con dos tipos, la hoja de datos muestra dos insignias y la carta "Fuego/Hierro" (estrechado si no cabe, como los nombres largos). 🟡 |
| 3b | **Estados.** Uno a la vez; uno nuevo no reemplaza al que ya tiene. Quemado y congelado duran solo el combate. Paralizado y envenenado duran hasta curar al dino: se guardan con él y los quita curar al equipo. El veneno vuelve a empezar en 2 PS en cada combate. 🟡 |
| 3b | **Parálisis:** −10 de Velocidad después de las etapas (nunca menos de 1) y 45 % de no moverse. **Congelado:** pierde sus 3 acciones siguientes (cuentan cuando intenta atacar) y después se descongela solo; un ataque de Fuego lo descongela al momento. En la interfaz, la etiqueta del recuadro dice QUE, PAR, CON o ENV, cada una con su color. 🟡 |
| 3b | **Aturdir** ya no funciona como el retroceso. El dino pierde su siguiente ataque: en este turno si aún no actuó, o en el siguiente. Se le pasa al cambiar de dino. **Atrapado:** si ya está atrapado, no vuelve a empezar. Si el que lo atrapó sale o se debilita, queda libre. El jugador atrapado no puede cambiar de dino ("¡X está atrapado y no puede volver!"), pero sí usar objetos. 🟡 |
| 3b | **Carga:** el primer turno gasta los PA y se prepara. En el siguiente turno el dino suelta el ataque sin que el jugador elija. Si en ese turno no puede moverse (aturdido, congelado, parálisis…), lo pierde. **Sumergido:** fallan todos los ataques que apuntan a él, también los que bajan estadísticas. 🟡 |
| 3b | **Orden:** primero los ataques con prioridad, luego los normales y al final los de "siempre último"; si empatan, decide la Velocidad. **Ignora la Defensa:** no cuentan las subidas de Def ni de DefE del rival; las bajadas sí. **Contraplaca:** devuelve el doble de todo el daño que recibió en ese turno. **Ataque en manada:** cuenta los dinos de su equipo que siguen en pie (el rival, los suyos). "Si ataca antes que el rival" = el rival aún no actuó en ese turno. En los ataques de varios golpes, cada golpe tiene su probabilidad de estado. Serenata solo cura si le faltan PS. 🟡 |
| 3b | **Aprendizaje.** Cada dino tiene sus propios ataques; se guardan por id, y una partida anterior carga los 4 de la especie. Un dino creado a un nivel sabe los 4 últimos que le tocan, contando los de su forma anterior; los legendarios traen sus 4. Al subir de nivel, si tiene hueco, aprende solo ("¡X aprendió Y!"). Si ya sabe 4, se pregunta: ¿olvidar uno? → cuál; si dice NO, ¿dejar de aprenderlo? (`AprenderAtaque`, que también se usa al evolucionar). 🟡 |
| 3b | **Al evolucionar** conserva sus ataques con sus PA (ya no en proporción por hueco) y aprende el primero de su forma nueva. Si canceló la evolución y la hace más tarde, no aprende los ataques de la forma nueva de los niveles que ya pasó. 🟡 |
| 3b | **Equipo de 6:** las filas de la pantalla del equipo son más bajas para que quepan 6. La base de datos tiene la columna `dino_6`; una base anterior se pone al día con `ALTER TABLE equipo ADD COLUMN dino_6 …` (comentado en `base_de_datos.sql`). Aún no hay objetos que curen estados (`objetos.md`): llegan con la mochila nueva. Los tipos nuevos usan las piezas de golpe de Normal hasta el hito 4. 🟡 |
| 4 | **Sprites:** los 55 de `arte/dinos/` se copiaron a `assets/sprites/dinos/`; los 10 de Dino-dots 1 reducidos (GDD 8.4) reemplazan a los anteriores. Caben en el combate, también los legendarios (124×104). 🟡 |
| 4 | **Gritos:** 40 nuevos, en 8 bits, con `generar_sonidos.py` (`--gritos especie…` genera solo esos). Cada evolución suena como su forma anterior, pero más grave y con algo de su tipo nuevo: Uthabite chisporrotea, Tundruthus tintinea de escarcha, Stygiferro suena a metal. Duran entre 0,6 y 2,4 s. 🟡 |
| 4 | **Ataques:** los 79 nuevos tienen su animación (`AnimacionAtaque._<id>`) y un sonido a tiempo con ella. Las piezas nuevas se pintan con `pintar_ataques.py --dd2` (hielo, rayo, viento, dragón, veneno, oro, lodo, piedra, obsidiana…). Cuando sube una estadística, el dino brilla y le suben destellos. Cuando baja una del rival, se oscurece y le caen destellos. Los ataques de varios golpes (Cola látigo, Desgarro eléctrico, Azote osuno, Ataque en manada) se animan en cada golpe. Los de carga se animan al soltarse: el turno en que se preparan solo muestra el texto. 🟡 |
| 4 | **Piezas de golpe** de los 6 tipos nuevos: `golpe_<tipo>.png`, con el nombre sin tilde (`golpe_electrico`, `golpe_dragon`). 🟡 |
| 4 | **Tutorial:** cada inicial empieza con un ataque de su tipo (cambio del autor en `aprendizaje.md`): el T-Rey aprende Bola de fuego al nivel 5 y Meneo al 10, y Mozza, Agua control al 5 y Chapoteo al 10 (Trice ya tenía Golpe otoñal). En 300 combates simulados por inicial, con el rival a PS completos, los tres ganan el tutorial entre el 96 y el 100 % de las veces, también eligiendo ataques al azar. Se quitó la mitad de PS que tenía el rival del tutorial. |
| 5 | **Cinemática inicial** según `cinematica.md`: 6 escenas (unos 87 s) con capas en paralaje y cámara (`EscenaIntro.camara`), dinos vivos y acciones (Sekita en un Mamuthus oscurecido de ojos rojos, el refugio que crece piedra a piedra, el choque con acercamiento ×2, la erupción de Tova con bombas de lava, el invierno con cuenta de días y evoluciones). Los fondos son imágenes del autor en el estilo de su referencia (`arte/intro/`), pasadas a la cuadrícula del juego con `fondos_intro.py`; las piezas que se mueven las pinta `pintar_cinematica_dd2.py`. Subtítulos en una franja de pergamino, por partes. 🟡 |
| 5 | **Título animado** (`EscenaTitulo`, desde la maqueta de `interfaz.md` 2): el fondo de la maqueta con cielo, rayos, nubes, humo de Tova, brillos del río, voladores por turnos (sin Voltardilla: el autor la quitó), manada de Mamuthus si se espera 60 s y la tabla del logo que cae colgada de cuerdas. La escena 6 de la cinemática es el mismo título, gris al principio, que toma color: termina sin corte en él. El menú sale al pulsar ACEPTAR. 🟡 |
| 5 | Saltar: Esc o mantener Z 0,7 s lleva directo al título. Música nueva `intro_tension` e `intro_invierno` y 13 sonidos de ambiente nuevos (`generar_sonidos.py --ambiente`). 🟡 |
| 2 | Al evolucionar se usan las stats de la especie nueva sorteadas al empezar la partida; si un guardado antiguo no las tiene, se sortean una vez y se guardan. Un dino con 1 PS no queda debilitado al evolucionar. 🟡 |
| 2 | El Ámbar no está en la mochila de combate; desde el menú se elige el dino, la evolución se ve entera sin poder cancelarla y el Ámbar se gasta al terminar. 🟡 |
| 2 | Animación: fondo oscuro con rayos de luz que giran, silueta blanca que alterna las dos formas cada vez más rápido (3,9 s), destello blanco, forma nueva con su grito. Sonidos nuevos `evolucion` y `evolucion_fin`; la música se calla durante la evolución. 🟡 |

---

## 16. Registro de cambios
| Fecha | Cambio |
|---|---|
| 2026-12-07 | **GDD v0** de Dino-dots 2, armado después de revisar Dino-dots 1 (GDD, historia, diseños, código y versión Android). Definido por el autor: segunda parte que parte del final en que Sekita gana. |
| 2026-12-07 | El autor fija el canon: **solo el final malo**, sin el postgame. |
| 2026-12-07 | `DiseñoDinos.md` y `Diseñoataques.md` creados con la base de `Diseños Juego Dino.docx`. |
| 2026-12-07 | **Premisa del autor** (`historia.md`): miles de años después, época volcánica, refugios, Arctodus contra Sekita, erupción de Tova, invierno volcánico, evolución conjunta de humanos y dinos, *Homo sapiens* neandertales y dinos nuevos. Se reescriben las secciones 1 a 4, 6.2, 7 y 8, y se quitan las propuestas anteriores que ya no encajaban (salto de 10 años, resistencia contra Sekita, evolución forzada, laboratorio, personajes de Dino-dots 1 vivos). Se crea `personajes.md`. |
| 2026-12-07 | `tipos.md`: 11 tipos, tabla de efectividad copiada de Pokémon (×2/×½/×0), tipos combinados y nuevo tipo Tierra, a pedido del autor. Cambian las secciones 6.4 y 9. |
| 2026-12-07 | El autor confirma la escala **×2 / ×½**, sin bonificación por mismo tipo. |
| 2026-12-07 | `objetos.md` con las secciones Curas, Objetos, Movimientos y Redes, a pedido del autor. Las redes traen la **captura**: sale de "fuera de alcance" (13) y queda pendiente (6.3.1). |
| 2026-12-07 | El autor confirma que **hay dinos salvajes**: nueva sección 6.3.2 y cambia la 11. |
| 2026-12-07 | **HUIR vuelve solo en los combates salvajes** y funciona siempre, a pedido del autor (6.3.2 y 6.4). |
| 2026-12-07 | `Diseñoataques.md` reorganizado **por tipos** (con reglas generales, una tabla por tipo y secciones vacías para los tipos nuevos). Normal queda solo como tipo de ataque, a pedido del autor. |
| 2026-12-07 | `mundo.md`: los dinos repartidos por etapas (inicio y nudos 1–4), 10 pueblos, 8 líderes de tribu, habilidades de viaje (montar un dino acuático y volar) y el lugar de los 4 legendarios. La ruta del viaje se anota en `historia.md`. |
| 2026-12-07 | El autor confirma que **SaberBeast, Mamuthus y Arctodus son dinos normales** en Dino-dots 2: tienen evoluciones y dejan de ser legendarios (`mundo.md`). |
| 2026-12-07 | Revisión de balance a pedido del autor. **Niveles:** el total de cada dino es su máximo (nivel 30); las estadísticas escalan con `(nivel + 20) / 50`. **Experiencia:** curva `2 × n²`, reparto 100 % / 50 % (6.1). Mínimo nivel 5 y legendarios a nivel 30. **Estados nuevos:** congelado y envenenado. **Ataques:** valores para todos, más un ataque emblema por dino y uno por tipo para los legendarios. **Hielo** pega con (Atq + AtqE) / 2. **DiseñoDinos:** Ferroboa y Tormentoboa con ataques de Hierro, Minmetal con Contraplaca, Spirokraken evoluciona al 20, y ortografía corregida. |
| 2026-12-07 | El autor fija el **equipo en 6 dinos** y que los **legendarios salgan después del 6.º líder**, y pide más entrenadores. `mundo.md` se rehace: rutas con los dinos de cada una (todos desde el nivel 5), regalos de los iniciales, santuarios que se abren tras el 6.º líder, ~70 entrenadores por clases, rival con 6 apariciones y líderes de 2 a 6 dinos. La experiencia pasa a `3 × n²`, comprobada con una simulación (6.1). |
| 2026-12-07 | `aprendizaje.md`: ataques por nivel de cada dino (los suyos y 4 extra, sin emblemas ni ataques fuertes). Aenoborus recibe su emblema (Colmillo de escarcha). **Capítulo 1 del autor** en `historia.md`: Pueblo Velecium, el tipo raro, el profesor Farmsworth, la Dinorecorder (6.3.3), los iniciales en redes y el rival (el personaje no elegido, con el inicial débil al del jugador). Personajes en `personajes.md` y diseño jugable de la tundra en `mundo.md` (sección 8). |
| 2026-12-07 | **Sprites de los 40 dinos nuevos** (más los 15 de Dino-dots 1 ajustados) desde las hojas del autor, con sus reglas: parecidos a la referencia, preevoluciones un 25 % más pequeñas y los diseños de Gemini (8.4). Las 9 hojas se renombraron con los nombres de sus dinos. |
| 2026-12-07 | **Tundra completa**, a pedido del autor: 4 mapas (Velecium, Campamento del Deshielo, Barranco Humeante y Colmillo Blanco) y la cueva helada de 3 mapas tras el líder, con objetos en forma de cráneo. Rufina (curandera, tienda roja y blanca) y Harry (hechicero, tienda verde y blanca, vende según el nivel) en cada pueblo. Una banda por pueblo que no es mala sino torpe, cada una tras el recurso que falta en su zona. 4 sabios de los legendarios con sus leyendas. NPC con ropa por zona. Personajes por zona en `personajes.md`, historia en `historia.md`, mapas en `mundo.md` (secciones 8–12) y curas de estado y redes en `objetos.md`. |
| 2026-12-07 | **Objetos con valor**, a pedido del autor: cuatro curas (Poción 20, Superpoción 40, Poción grande 80 y Megapoción a tope), curas de estado, Raíz vigorosa, cuatro redes cada vez mejores con la **Red metálica**, que asegura la captura, fórmula de captura, corral y monedas por combate (`objetos.md`, 6.3.1 y 11). **Los salvajes salen en la hierba alta**, en parches, con su versión en cada zona (`mundo.md`, sección 3, y la tundra mapa por mapa). |
| 2026-12-07 | **Hito 0 · Proyecto** ✅: copia de Dino-dots 1 renombrada, Android integrado (autoload `Movil`, solo en móvil), presets de Windows, web y Android, `PROJECT_CONTEXT.md` nuevo y título "DINO-DOTS 2". Pasan las 17 pruebas heredadas. |
| 2026-12-07 | **Capítulo 2: el bosque**, a pedido del autor: 3 mapas (Aldea Raíz con el líder 2, Olmo; Refugio del Risco con la líder 3, Aira; y el Bosque Hondo hacia los ríos). Habitantes tranquilos. La banda de los Semilleros, no malvada, partida en Raíces y Terrazas que se pelean por la Semilla Madre y acaban plantándola juntas. Sustituye a los Pedernales. Historia en `historia.md`, personajes en `personajes.md` y mapas en `mundo.md` (sección 9). Se quita la Mina del Risco. |
| 2026-12-07 | **Capítulo 3: los ríos**, a pedido del autor: 4 mapas (Puerto Junco, Aldea Tres Ríos con el líder 4 Caudal, el Río Grande en dino acuático y Pantano Relámpago con la líder 5 Centella). Gente normal con su saludo ("¡Agua clara!" / "¡Y corriente!"). La banda de los Estruendo, ruidosa y con ganas de destacar, se vence dos veces y sustituye a los Anzuelos y los Candiles. **Don Cambalache** cambia dinos por otros de tipo fuerte (6.3.5). Montar en dino acuático lo enseña Caudal. Historia, personajes y mapas en sus archivos. |
| 2026-12-07 | **Hito 1 · Experiencia y niveles** ✅: niveles 5–30 con el factor `(nivel + 20) / 50`, curva `3 × n²`, experiencia por vencer (×1.5 entrenador, ×0.5 con 5 niveles de ventaja) y reparto 100 % / 50 %. Barra de experiencia, mensajes y sonido de subir de nivel. Guardado versión 3. Prueba nueva `prueba_experiencia.gd`. |
| 2026-12-07 | **Capítulo 4: el desierto**, a pedido del autor: gente ruda y desconfiada; **los Buitres**, acostumbrados a lo peor, roban el agua y los dinos de la gente (sustituyen a los Cántaros y los Yunques). El líder son **dos mellizos**: Ocre (líder 6, Tierra) y Óxido (líder 7, Hierro), que se reconcilian. Regalos: Megapoción (Aguadora) y Red de hueso (Cazadora de huesos). La **Abuela Arena** cuenta cómo el protagonista de Dino-dots 1 cayó ante Sekita. 4 mapas: Dunas Blancas, Oasis Hueso, Cañón de los Huesos y Forja de Obsidiana. |
| 2026-12-07 | **El Mapa**, a pedido del autor: la madre se lo da al jugador al volver a casa con su primer dino. Es un pergamino viejo y desgastado, sin colores, con toda la información (6.3.6, `historia.md` y `objetos.md`). |
| 2026-12-07 | **Hito 2 · Evolución** ✅: `evoluciona_a` y `nivel_evolucion` en las especies, evolución pendiente al subir de nivel, pantalla de evolución que se puede cancelar, Ámbar, PS y PA en proporción. El autor aprueba las decisiones 🟡 de los hitos 0 y 1 y que la evolución se pueda cancelar. Prueba nueva `prueba_evolucion.gd`. |
| 2026-12-07 | **Capítulo 5: los volcanes**, a pedido del autor: 5 mapas (Campos de Ceniza, Termas del Vapor, Risco de las Fumarolas, Ciudad Ceniza con la líder 8 Lumbre, y la Subida a Tova). Gente presumida que abusa de las termas, con ropa fresca; menos tiendas cerradas y más hamacas. **El vuelo pasa al mapa 3 de los volcanes** (Céfira); antes estaba tras el 6.º líder. Para volar o montar un dino acuático basta con tener un dino Volador o de Agua (6.3.8). **Greda** cambia dinos por dinos de Tierra al azar (6.3.7). Los Vapores tapan las termas; al abrirlas, curan al equipo. Termas del Vapor es un pueblo nuevo (11 en total). |
| 2026-12-07 | El autor **devuelve el vuelo a después de la líder 6** (Ocre; lo enseña la tribu de la Arena). Céfira, en los volcanes, pasa a ser una entrenadora opcional que regala una Raíz vigorosa. |
| 2026-12-08 | **El final**, del autor: Pueblo Espejismo, el espejismo de Sekita y su equipo, los dos finales con sus pantallas en pixel art y el postgame (revancha con Sekita y con los 8 líderes a nivel 30, en su última evolución). Se completó lo que faltaba: el rival en la entrada de Espejismo, las frases de Sekita sobre el pasado, la madre en las dos cinemáticas y el texto del final al perder. Historia en `historia.md` (capítulo 6), mapas y equipos en `mundo.md` (sección 13) y personajes en `personajes.md`. Pueblo Espejismo es el pueblo 12. |
| 2026-12-08 | **Hito 3 · Dinos nuevos (datos)** ✅: las 55 especies (40 nuevas, 4 legendarios) y 119 ataques en `.tres`, generados desde `DiseñoDinos.md`, `Diseñoataques.md` y `aprendizaje.md`. Tipos combinados, tabla de 11 tipos con ×0, estadísticas por tipo, inmunidades, evoluciones (25) y aprendizaje por nivel en los datos. `prueba_catalogo.gd` compara todo con los documentos (5050 comprobaciones). Los efectos nuevos en combate pasan al hito 3b. |
| 2026-12-08 | **Hito 3b · Combate con los efectos nuevos** ✅: parálisis, congelado y envenenado (uno a la vez, con sus inmunidades), aturdir, atrapado, carga y sumergido, crítico alto, ignora la Defensa, prioridad / siempre último, potencias condicionales, Contraplaca, Ataque en manada, Ira del Rey y Serenata. Cada dino aprende sus ataques al subir de nivel y al evolucionar (olvida uno si ya sabe 4). Equipo de 6. Pruebas nuevas: `prueba_efectos.gd` y `prueba_aprendizaje.gd`. |
| 2026-12-08 | **Arte de los personajes**: las 23 hojas del autor (90 personajes, por zona) se renombraron con quién sale en cada una y se recortaron uno a uno en `arte/referencias/personajes/<zona>/` con `herramientas/recortar_personajes.py` (revisión: `arte/personajes_vista.png`). `prompts_personajes.md` tiene los prompts para Gemini de los que faltan (Rufina y Harry en las otras zonas, dos sabios, Pandero, jugadora y rival en Espejismo, correcciones, guerreros de tribu y entrenadores), con sus diseños en `personajes.md`. |
| 2026-12-08 | `interfaz.md`, a partir de las imágenes de inspiración del autor: **Estilo de época:** madera, huesos en X, cuerdas, pergamino, mimbre y cursor de hueso. **Pantalla de título animada:** el chico y la chica de espaldas sobre el risco, con capas en movimiento, Tova humeando, nieve y dinos voladores que cruzan el cielo por turnos. **Pantallas:** combate, equipo, mochila (pestañas adaptadas a `objetos.md`, iconos sin vidrio) y Dinorecorder (boceto a lápiz si solo se vio; color y notas de campo si se capturó). |
| 2026-12-08 | **Hito 4 · Arte y sonido de los dinos nuevos** ✅: los 55 sprites en el juego, 40 gritos nuevos, la animación y el sonido de los 79 ataques nuevos y las piezas de golpe de los 6 tipos nuevos. `prueba_sonido.gd` ahora exige grito, sonido y animación de todo y revisa que existan las piezas (456 comprobaciones). `captura_ataques.gd` también recorre los ataques que se aprenden por nivel. |
| 2026-12-08 | **Animación al cambiar una estadística**, a pedido del autor: el dino que **recibe** el cambio se anima (flechas doradas que suben si sube y azules que caen si baja, sea cual sea la estadística; también para dos o más puntos y para el tope de ±6). Detalle en `interfaz.md` 3.1 y en `Diseñoataques.md`. **Maqueta animada de la pantalla de título** en `arte/maqueta_titulo/`. |
| 2026-12-08 | **Menú del título** rehecho como el de Dino-dots 1 (lista en un marco, barra con la descripción, teclas Z/X/Flechas/Esc y la última partida en «Continuar»), con estilo de época, en la maqueta. **`docs/diseno/guia_pixel_art.md`**, a pedido del autor: reglas de pixel art (contorno de color, luz y sombras con cambio de tono, detalle de personajes, dinos y mapa), paletas vibrantes por zona, mapas vivos con animaciones ambientales, uso de las referencias y lista de comprobación, con un prompt para la sesión de código. |
| 2026-12-08 | **Cinemática inicial** diseñada en `cinematica.md`, a pedido del autor (viva y detallada, como la de Dino-dots 1 y mejor). Son 6 escenas de unos 90 s en total: la caída, los refugios, Arctodus contra Sekita, la erupción de Tova, el invierno y la evolución, y el mundo nuevo, que termina sin corte en la pantalla de título. Tienen capas en paralaje, dinos vivos, acciones y efectos. |
| 2026-12-08 | A pedido del autor: **los jefes de banda hablan antes de sacar su último dino**, como Kelvin en Dino-dots 1 (frases de los 7, y de Sekita, en `historia.md` y `cinematica.md` 5.2). **Cinemáticas durante el juego** para cada cambio del mundo (la losa del Paso del Glaciar, la presa cuyas rocas ruedan, la Semilla que brota, el pantano que se ilumina, los hornos…), la aparición de cada legendario, la subida a la cima de Espejismo y **la llegada del personaje** antes de Sekita (`cinematica.md`, sección 5). |
| 2026-12-08 | **Iniciales con un ataque de su tipo** (autor): el T-Rey aprende Bola de fuego al nivel 5 y Mozza, Agua control. Ganan el tutorial a PS completos; el rival del tutorial ya no tiene la mitad de PS (15.1). |
| 2026-12-08 | **Hito 5 · Cinemática inicial** ✅: las 6 escenas de `cinematica.md` con paralaje, cámara, dinos vivos y efectos, subtítulos en pergamino, música y ambiente nuevos; termina en el **título animado** de la maqueta (`EscenaTitulo`), con el menú tras PULSA ACEPTAR. `prueba_inicio.gd` revisa cada escena, el salto y la llegada al título. |
| 2026-12-08 | **HUD del combate y música por zona** (autor): cajas de estado en tablas de madera con placas PS y EXP, estados en placas de color y los puntos del equipo dentro de la caja; acciones sobre tablones y cursor de hueso en todos los menús (`interfaz.md` 3). Canción de mapa, ambiente y canción de combate para cada zona (tundra, bosque, ríos, desierto, volcanes y Espejismo) con instrumentos de época nuevos: piedras que cantan, arco de boca y tambor de agua (`Sonido.ZONAS`). El cráneo del rival capturado espera a la Dinorecorder. |
| 2026-12-12 | A pedido del autor: **HUD de combate** más pequeño (cajas de 38 y 44 px, menú de ataques sin solaparse); **redes nuevas** (Red básica, resistente, potente y de hierro, la de hierro atrapa un legendario en 10 intentos como mucho), con el bulto del dino al lanzarla y una rotura distinta por tipo; **ataques por nivel** revisados para que sean de los tipos del dino o Normal que su cuerpo permita (`aprendizaje.md`); **15 monedas** por salvaje vencido y entrenadores que pagan según el nivel de su as; **interiores en HD** (casa del protagonista y laboratorio de Farmsworth, con las tres redes de los iniciales sobre la mesa); sombras de nube suaves; **personajes del mapa en HD** y con estatura según la edad (adultos más altos que el protagonista, niños de dos tercios); **los entrenadores retan al verte pasar por delante**, como en Pokémon (4 casillas, `NivelDD2.vigilar`). |
| 2026-12-12 | A pedido del autor: el **corral de Rufina** son 5 corrales (uno por región, con su paisaje de fondo) de 15 espacios, 75 dinos, con los sprites en pequeño como el PC de Pokémon (`PantallaCorral`); el fondo de cada corral se pone al construir su región. **Exteriores en HD** desde el dibujo del autor y la **hierba alta a la mitad** (una mata por casilla, misma zona). **Música del título** nueva de Dino-dots 2. **2 partidas guardadas** (ranuras); Continuar muestra las dos con sus 6 dinos y Nueva partida avisa antes de sobrescribir. |
| 2026-12-12 | A pedido del autor: **cinemática inicial en HD**, como los mapas: fondos, roca de la cueva y piezas (refugios, hoguera, troncos, piedra, pez) a ×4 desde las imágenes del autor (`cinematica_hd_dd2.py`), cámara que se mueve en píxeles reales, y la gente con sus **figuras de cinemática HD** (Dino-dots 1 con sus poses, Dino-dots 2 al evolucionar) en vez de los chibis del mapa; en la huida van a pie junto a sus dinos. **Sekita en su Mamuthus** es un solo dibujo del autor y los **ojos rojos** de las bestias se mueven con su cabeza. La gente mide bastante menos que los dinos (`ALTO_GENTE`, en proporción a la escala de cada escena). |
| 2026-12-13 | A pedido del autor: **pantalla de título en HD** con su fondo nuevo (el risco al amanecer) y su **logo** de madera con huesos y cuerdas, que cuelga desde fuera de la pantalla, se balancea y cae al terminar la intro (`titulo_hd_dd2.py`). |
| 2026-12-13 | A pedido del autor: el **primer rayo de sol** de la escena 5 de la intro es su imagen (luz sumada con mezcla aditiva, late y lleva motas de polvo doradas), en vez del polígono plano. |
| 2026-12-13 | **Hito 7 · El Barranco Humeante** ✅ (mapa 3 de la tundra, `historia.md` escena 7): el mapa del autor en HD con su hierba alta (Mamuthus en el parche de las rocas), la hoguera con humo negro, brasas y luz; se llega desde el este del Deshielo y el este sigue cerrado hasta Colmillo Blanco. Los Tizones: Chispa (Voltardilla 7) y Hollín (Mamuthus 7) vigilan el camino; **Brasa** (Pachydomo 8, Criolophus 8) no lucha hasta que caen los dos, entra a hablar antes de su último dino y al perder entrega la **Leña de la tribu**, el primer **objeto clave** (en OBJETOS, sin cantidad, no se gasta ni se usa sobre un dino). El pastor de mamuts, de paso. Prueba nueva `prueba_barranco.gd`. |
| 2026-12-13 | A pedido del autor: **tabla de tipos nueva** (menú TIPOS, `PanelTipos`) con los 11 tipos de `tipos.md`. Se abre en una **ficha por tipo**: la lista a la izquierda y, a la derecha, "SUS ATAQUES" y "SI LE ATACAN" agrupados en ×2, ×½ y ×0, en verde lo que le conviene y en rojo lo que no; con Z, la **tabla completa** (fila ataca, columna recibe, cursor que lo dice con palabras). Los iconos son los de los golpes de cada tipo; la fuente gana el "½". En **Continuar**, el lugar de la partida a tamaño real (encogido no se leía) y la guía de teclas sobre un tablón. |
| 2026-12-13 | A pedido del autor: el **letrero de "LA ÚLTIMA VISITA"** al continuar una partida es un pergamino con tinta oscura y su título en una tablilla, sobre el mapa más oscuro (antes era letra clara flotando sobre el mapa y no se leía); "T‑Rey" ya no se parte en el guion. **Letra chica** propia (`generar_fuente_chica.py`, `LetraChica`), dibujada a su tamaño para las notas de la Dinorecorder, los huesos de tipo y las ayudas del corral: la normal encogida al 75 % se deformaba en pantalla completa. El nombre grande de la Dinorecorder va al doble (antes ×1,5). |
| 2026-12-13 | **Hito 8 · Campamento Colmillo Blanco** ✅ (mapa 4 de la tundra, `historia.md` escena 8): el mapa del autor en HD (tiendas, arcos de colmillo, el lago helado con el círculo de hielo y la boca del Paso del Glaciar), sin salvajes. La hoguera está fría: Nevra, sus 2 guerreros y la niña de la tribu no luchan sin fuego. Con la **Leña de la tribu** (se entrega a Nevra o en la hoguera) los troncos caen en el anillo, salta la chispa y el fuego crece por etapas (troncos y llamas de las hogueras del autor, `hoguera_colmillo_dd2.py`), con luz, humo claro y brasas; Nevra va al círculo de hielo y los guerreros vigilan (Criolophus 7; Mamuthus 7 y Voltardilla 8). **Nevra**, líder 1 (IA de líder, Mamuthus 7 y Criolophus 9, habla antes de su as) solo lucha tras ellos; al perder cuenta la pista del oso y da el **Colmillo de hielo** (trofeo de la tribu, objeto clave; icono provisional) y abre el paso que cierra el guardián del glaciar (la cueva aún no está: "Próximamente"). Continuar ya cuenta "derrotó a Nevra". Retrato de Nevra arreglado: la piel de lobo y el pelo se perdían con el fondo; su vaho lleva contorno oscuro (pedido del autor, `personajes_hd_dd2.py`, `VAHO`). Prueba nueva `prueba_colmillo.gd`. |
| 2026-12-13 | **Hito 9 · El Paso del Glaciar** ✅ (cueva helada de 3 mapas, `historia.md` escenas 9 y 10; `mundo.md` 8.3): los 3 mapas del autor en HD con luz fría de cueva y destellos de escarcha; salvajes de 8 a 10 en la escarcha (Criolophus, Pachydomo, Mamuthus; Minmetal, raro, junto a la pared). **Hielo que resbala** (letra `i`, capa `Hielo`): se patina hasta chocar o pisar suelo firme, con escarcha a los pies (mapa 1, puzle sencillo). **Objetos dentro de cráneos** en el suelo: se recogen con aceptar y no vuelven (en la Sala de los cráneos son los del dibujo y se quedan vacíos). **Curas de estado** nuevas: Hoja calmante (parálisis), Ungüento caliente (congelación, solo en combate) y Antídoto (veneno), en combate y desde el menú, bolsillo CURAS. Iconos de las curas, del Colmillo de hielo y el cráneo del suelo: dibujos de Gemini del autor (`iconos_gemini_dd2.py`). Un explorador (Criolophus 9, Minmetal 9) en la Sala de los cráneos. **El rival** espera a la salida: lucha con su segundo dino (8) y su inicial (10) y, gane o pierda el jugador, se va al bosque ("Próximamente"). A pedido del autor: tras vencer a Nevra, el guardián se aparta de la boca de la cueva. Prueba nueva `prueba_glaciar.gd`. |
| 2026-12-13 | **Hito 10 · Aldea Raíz** ✅ (bosque, mapa 1; `historia.md` escenas 1-3; `mundo.md` 9): los mapas del autor en HD (afueras, aldea y copa del Gran Árbol) con polen y hojas al viento, la música y los combates del bosque (la copa, sobre el fondo de Olmo). La salida del Paso del Glaciar lleva a las **afueras**: la nieve se acaba de golpe, helechos altos a los dos lados del camino (Parasiphon y Veloraz comunes, SaberBeast y Voltardilla, Pachydomo raro; 9-11) y 2 entrenadores de paso (Recolectora; Cazador). **Aldea Raíz**: Rufina (cura y corral) y Harry (con Ámbar y curas de estado), el vecino de la hamaca, la niña con su Parasiphon (que respira y salta a su lado), el abuelo de las plantas y el músico. Las **Raíces** vigilan el camino del huerto (Veloraz 9; Parasiphon 9); vencidas las dos, **Bellota** sale de un salto de entre las tomateras y lucha (Parasiphon 10, Brontopress 11; habla antes de su as) y cuenta que la Semilla se la llevaron arriba. En la **copa**, Olmo dormita (cabecea con "…"): no lucha hasta vencer a Bellota; después sus 2 guerreros vigilan y **Olmo**, líder 2 (IA de líder, Parasiphon 10, Estegostrius 11, Brontopress 12), da la **Hoja de roble** (objeto clave). La ladera sigue "Próximamente". Hojas de caminar del bosque de Gemini (14, con Rufina y Harry del bosque, los 2 guerreros y el Cazador del bosque, con capa de helechos y arco; `hojas_jugador_dd2.py --bosque`); retratos de combate desde los diseños (`retratos_bosque_dd2.py`; las referencias del autor, sin su sombra gris); icono de la Hoja de roble de Gemini. **Reacciones del protagonista** en el mapa (dibujos de Gemini del autor, `reacciones_jugador_dd2.py`): salta del susto al salir un salvaje, se pone en guardia hacia el entrenador que lo reta y celebra (4 cuadros, con salto) tras vencer a un líder. En combate, los nombres de los ataques van en letra chica para que quepan en su recuadro. Prueba nueva `prueba_bosque.gd`. |
| 2026-12-13 | **Hito 11 · Refugio del Risco** ✅ (ladera, mapa 2; `historia.md` escenas 4-6; `mundo.md` 9): tres mapas de Gemini en HD con polvo ocre y plumas al viento, colisiones ajustadas al dibujo (bancales, carpas, cuevas y acantilados bloquean; escaleras y senderos pasan). La aldea sale al **Sendero del Risco**: hierba alta a los dos lados del camino (Pterocatcher y Brontopress comunes, Minmetal y SaberBeast) y un rincón de rocas escondido con Mamuthus; el Pastor (Minmetal, Brontopress 12) y la Vigía (Pterocatcher 12) vigilan. **Refugio del Risco**: Rufina y Harry subieron (cura con punto de curación propio; Harry añade Antídotos), el niño con plumas (sus textos cambian cuando se liberan los nidos) y la tejedora de cuerdas; la salida al Bosque Hondo sigue cerrada. **Lo alto del Risco**: dos Terrazas vigilan la subida entre bancales; **Terrón** guarda la Semilla Madre (Minmetal 13, SaberBeast 14; habla antes de su as). Vencido, **Bellota** sube por la escalera entre los bancales hasta su lado y deciden plantarla juntos (bandera `semilla_juntos`): las Terrazas liberan los nidos. Solo entonces la tribu del Cielo acepta combates: sus 2 guerreros vigilan la repisa y **Aira**, líder 3 (Pterocatcher 13, Hieratorei 14, Quetzalodon 15), da la **Pluma de viento** (objeto clave). Fondos de combate del Risco y de la repisa de Aira; hojas de caminar de Gemini de los 10 personajes de la ladera y retratos de los 8 que luchan; icono de la Pluma de viento. Arreglos: la pantalla de aprender ataque lleva «¡NUEVO!» en un globo rojo y pasa a letra chica los nombres largos; en la Aldea Raíz las hamacas se atraviesan y se puede llegar a Rufina y a Harry; el fondo de combate de Olmo, redibujado con más detalle y reducido con Lanczos; en los recuadros del combate, los nombres largos (PTEROCATCHER) van en letra chica para no chocar con el nivel. Prueba nueva `prueba_risco.gd`. **Techos y casas abiertas**: se pasa por detrás de las puntas de las carpas (Refugio y Aldea), que se dibujan encima del jugador; se entra en las carpas de Rufina y Harry (Aldea y Refugio) y en las tres cuevas del Refugio, con interiores de Gemini, camas, vasijas y estantes que se miran y un regalo en cada una (una sola vez). En lo alto, el primer guerrero del Cielo ya no tapa la repisa de Aira. Pruebas nuevas `prueba_casas.gd` y `prueba_accesos.gd` (todo lo que tenga algo se alcanza desde la entrada de cada mapa). |
| 2026-12-13 | **Hito 12 · Bosque Hondo** ✅ (mapa 3 del bosque; `historia.md` escena 7; `mundo.md` 9): dos mapas del autor en HD con un bioma nuevo, **HONDO** (bajo las copas: tinte verde, luciérnagas que se encienden y apagan, esporas y hojas que caen sin viento, sin sombras de nubes). Del Refugio del Risco se baja por la derecha cuando Aira ya está vencida. **Entrada**: al acercarse al claro del rayo de luz, Bellota («Más hondo») y Terrón («Más sol») discuten sobre el hoyo, le dan las gracias al forastero y plantan la Semilla Madre: sale un brote de Gemini que se mece (bandera `semilla_plantada`); desde entonces ya no están en lo alto del Risco. **La niebla**: el río se pierde en la niebla del Bosque encantado (jirones animados que van y vienen; se mira desde la orilla). 4 entrenadores: Explorador (Brontopress 13, Voltardilla 12) y Cazador (SaberBeast 13) en la entrada, Niña del bosque (Veloraz 14) y Recolectora (Parasiphon 12 ×2; habla del bosque que camina) junto a la niebla. 3 parches grandes de helechos y uno chico junto al río: Parasiphon, Brontopress y SaberBeast; Uthabite y Quetzalodon raros a nivel 14. Fondo de combate del Hondo. Diseños, hojas de caminar y retratos de Gemini del Explorador del bosque y la Niña del bosque. Abajo, los ríos: próximamente. Prueba nueva `prueba_hondo.gd`. |
| 2026-12-13 | **Hito 13 · Puerto Junco** ✅ (capítulo 3, mapa 1; `historia.md` capítulo 3, escena 1; `mundo.md` 10): empiezan **los ríos**. Mapas de Gemini en HD para los 4 mapas de los ríos (Puerto Junco, Aldea Tres Ríos, Río Grande y el Pantano del Relámpago con su versión iluminada), 4 fondos de combate (río, Caudal, pantano y Centella) e interiores de la carpa de juncos de Rufina y la cabaña del Abuelo Remo. Base nueva `NivelRio`: bioma **RÍO** (polen y hojas con la brisa del agua), música de los ríos y saludo «¡Agua clara!» / «¡Y corriente!». Del Bosque Hondo se baja al puerto por el sur. **Llegada**: río abajo se oyen tambores (una vez). **Pueblo de pilotes**: Rufina (cura) y Harry (suma Superpoción, Red resistente y Antídoto) con ropa de los ríos; la Vendedora de pescado sin pescado. **Muelle**: el rival (3.ª batalla) sube a retar al pisar el muelle: dos dinos que le plantan cara al inicial del jugador (14 y 15) y su inicial ya evolucionado a nivel 16; gane o pierda, se va río abajo por la pasarela. Pescador del muelle (Dunkletipus 14 y 15) y Niña de las balsas (Manglespino 15) vigilan. **Don Cambalache**, en su balsa de conchas, cambia una forma base por otra del mismo nivel que le gana (tabla de `mundo.md` 10.1). **Cabaña del Abuelo Remo**: regala a nivel 10 una cría de uno de los dos iniciales que el jugador no tiene, a elegir con las cartas (al corral si el equipo está lleno); nido de huevos que se mira. Hierba alta: Manglespino y Dunkletipus comunes, Ferroboa y Estegostrius (14-16). La pasarela río abajo, hacia Aldea Tres Ríos: próximamente. Hojas de caminar de Gemini de 7 personajes (Pescador, Vendedora, Niña de las balsas, Abuelo Remo, Don Cambalache, Rufina y Harry de los ríos) y retratos del Pescador y la Niña. Arreglo: el **Parasiphon** HD se rehízo sin huecos (de 952 a 95 píxeles transparentes sueltos) con un recorte de fondo magenta nuevo, que mejoró también a otros 21 dinos. Prueba nueva `prueba_junco.gd`. |
| 2026-12-13 | **Arte de los ríos y rediseños**, a pedido del autor: hojas de caminar de Gemini de Caudal, Centella, Tejedor de redes, Remera, Vecina perdida, Cazador de luciérnagas (con calabazos que brillan), Niño de la aldea y los músicos de Estruendo (Bombo, Platillo, Cascabel y Matraca), y retratos de los que luchan (Centella, Cazador y Remera desde un diseño con fondo magenta). El sedal del Pescador y las redes ya no se borran. La carpa de Rufina en los ríos tiene vasijas de barro (antes parecían de vidrio). Fondo nuevo del corral de los ríos. **Tienda rehecha**: se ve qué se compra (icono, nombre y "Tienes" en una ficha), los nombres largos ya no pisan el precio y la lista se desplaza con flechas; la cantidad y el total van abajo. En el corral la barra de PS ya no pisa la ayuda. **Rediseño de 9 dinos** con Gemini, más legibles y en pose de tres cuartos en vez de perfil: Dunkletipus, Parasiphon, Mozza, Ictiorey, Trice, T-Rey, Brontopress, Carnivex y Dracobeast (HD, sprite 240 y el icono del juego). **Fuera Dino-dots 1**: se borraron del proyecto sus niveles, finales, postgame, cinemáticas, mapas, fondos, pruebas y capturas, y la lógica de sus líderes; DD1 queda solo como guía (historia, ataques y dinos). |
| 2026-12-19 | **Dinos de las rutas legendarias**, a pedido del autor: 8 dinos nuevos en 4 cadenas que evolucionan al 18 (Komodo → Megalania, Beipiaosaurus → Therizinosaurus, Jabalodon → Entherror, Wakaleo → Thylacoleo; números 51–58, los legendarios pasan a 59–62 y Elasmodraco al 63) y 11 ataques (Mordida tóxica, Fauces de dragón, Descarga de plumas, Guadañas de dragón, Garras de tormenta, Embite porcino, Escarbar, Mordida del infierno, Emboscada, Llave de garras y Dentellada dracónica). Sprites de Gemini en HD, gritos, Dinorecorder, base de datos, y animación y sonido de esos 11 ataques y de los 4 del 2026-12-14 que no los tenían (Alquitrán, Constricción de corriente, Aliento ancestral y Despertar ancestral). Salen en las rutas a los legendarios (`mundo.md` 5), que aún no están construidas. |
| 2026-12-19 | **Revisión de los mapas**, a pedido del autor. Puerto Junco: la baranda de postes y cuerda de la pasarela se dibuja por delante del jugador (antes pasaba por encima de ella). Refugio del Risco: al Bosque Hondo se baja por una **liana** atada a una estaca en el borde (dibujo de Gemini), con animación de bajada y de subida. Postes de hamacas, tendederos y fogatas bloquean su casilla; las puntas de yurtas y carpas y el arco de colmillos de Colmillo Blanco pasan por encima del jugador. Gran Árbol Copa: ya no se pisan las barandas ni el aire bajo los puentes, y la baranda sur de las plataformas va por delante. Glaciar: la parte alta de las rocas sobre el hielo va por delante; ya no se pisan el muro de la ruina ni las rocas de la entrada al bosque. Los rincones sueltos sin nada se cierran. |
| 2026-12-19 | **Hito 14 · Aldea Tres Ríos** ✅ (capítulo 3, mapa 2; `historia.md` capítulo 3, escena 2; `mundo.md` 10): la pasarela de Puerto Junco sigue río abajo hasta la aldea de pilotes donde se juntan tres ríos. **Los Estruendo** tienen tomada la plataforma de combate de la tribu: un escenario de tambores, banderas y conchas sobre ella (tapa el centro; se rodea por los tablones de abajo) y una red de orilla a orilla (dibujos de Gemini). Platillo (Dunkletipus 15) y Cascabel (Manglespino 15, Voltardilla 16) vigilan; **Bombo** (Manglespino 16, Ictiorey 17, con redoble antes del último) no lucha hasta vencerlos. Vencido, confiesa por qué hacían ruido y los Estruendo se van remando hacia el pantano: el escenario y la red desaparecen, los peces vuelven y Caudal sube a su plataforma. Entonces vigilan sus **2 guerreros del Río** (Dunkletipus 16 e Ictiorey 16; Spirokraken 17) y, vencidos, **Caudal**, líder 4 (Dunkletipus 16, Manglespino 17, Spirokraken 17 y Shastatitan 18), lucha como líder sobre el círculo pintado (fondo de combate "caudal" en la plataforma, "rio" en las orillas), da la **Escama de río** (objeto clave, icono de Gemini) y enseña a **montar un dino acuático** (bandera; el viaje en dino llega con el Hito 15). Tejedor de redes (Ferroboa 16) de paso; Niño de la aldea; Rufina y Harry con sus carpas abiertas. Las cabañas sobre pilotes y la de Caudal se miran. Juncos de las afueras: Manglespino y Ferroboa comunes, Estegostrius y Fulgopetauro (15-18). Hoja y retrato de la Guerrera del río. Prueba nueva `prueba_tres_rios.gd`. |
| 2026-12-19 | **Hito 15 · Río Grande y montar un dino acuático** ✅ (capítulo 3, mapa 3; `historia.md` capítulo 3, escena 4; `mundo.md` 7 y 10): **montar un dino acuático**. Las casillas de agua (`a`, y `d` el agua profunda) no se pisan a pie; con la habilidad que enseña Caudal y un dino de Agua en el equipo, `aceptar` mirando al agua pregunta «¿Montar a …?» y el jugador salta al agua y va de pie sobre una silueta genérica de dino azul con su espuma (diseño del autor, 4 direcciones, la misma para el chico y la chica), con un vaivén suave; al pisar tierra se baja solo. Sin la habilidad, «El agua es profunda.»; sin dino de Agua, lo dice. Quien llega a un mapa por el agua (o cargó la partida en ella) ya va montado. En **Aldea Tres Ríos** el río de abajo, entre las balsas, baja al Río Grande; la red de los Estruendo, atada entre las dos balsas, lo cierra hasta que se van. **Río Grande** (no es un pueblo): orillas de juncos, dos balsas amarradas, dos islas de juncos y, en el Gran Lago, la isla de la **pirámide**: no se desembarca y las canoas de sus guardianes no dejan acercarse (se abrirá tras el 6.º líder). 4 entrenadores: Remera (Ictiorey 17) y Pescador (Dunkletipus 17, Manglespino 18) en las balsas (solo retan a quien pasa delante: no se tiran al agua), Chamán de la tormenta (Voltardilla 18, Ferroboa 18) y otra Remera (Spirokraken 19) en las islas. Salvajes en el **agua profunda** (tabla aparte): Ictiorey y Dunkletipus comunes, Spirokraken y Shastatitan (18+) raros; en los juncos, Manglespino, Diploquake y Stygiferro (17-20). Río abajo vuelven a sonar los tambores; el río hacia el Pantano Relámpago, próximamente. Hoja y retrato del Chamán de la tormenta. Prueba nueva `prueba_rio_grande.gd`. |
| 2026-12-19 | **Hito 16 · Pantano Relámpago** ✅ (capítulo 3, mapa 4; `historia.md` capítulo 3, escenas 5-7; `mundo.md` 10): el Río Grande desemboca en el pantano, **solo por agua**: se llega montado por el canal de la izquierda hasta el muelle. Pueblo de cabañas sobre las raíces de un manglar (dibujos de Gemini: a oscuras, con luz y la capa de hongos aparte). **A oscuras**: el jugador ve solo a su alrededor, el cazador lleva sus luciérnagas y solo brilla el escenario de los Estruendo, con focos de colores que laten; caen relámpagos y truena. Matraca (Voltardilla 19) y Pandero (Ferroboa 19, Spirokraken 19) vigilan; **Bombo** (Ictiorey 19, Ferroboa 20, «¡¡Que se apaguen las luces!!» antes del último) no lucha hasta vencerlos. Vencido, entiende que sin luz nadie llega y los Estruendo replantan los hongos: la luz sale del escenario y se extiende por los caminos hasta cubrir el pantano, que queda en una noche suave con los hongos brillando en onda. Entonces vigilan los **2 guerreros de la Tormenta** (Voltardilla 20 y Ferroboa 20; Gigactopus 20) y, vencidos, **Centella**, líder 5 (Fulgopetauro 19, Gigactopus 20, Uthabite 20 y Tormentoboa 21), lucha como líder ante su cabaña (fondo "centella"; "pantano" en el resto), da el **Rayo de ámbar** (objeto clave, icono de Gemini) y la piedrita zumba. Después, **el concierto**: todo el pantano delante del escenario, saltando al compás de los tambores; Bombo saluda al jugador y él le devuelve el saludo; al acabar, cada uno vuelve a su sitio. De paso, el Cazador de luciérnagas (Voltardilla 19 ×2); la Vecina perdida en el muelle; Rufina y Harry con sus carpas abiertas; Platillo y Cascabel tocan sin luchar. Juncos entre las raíces: Manglespino, Ferroboa y Voltardilla, Lambeaurorus y Glacitaurus raros (18-21); en el agua profunda, Dunkletipus, Ictiorey, Ferroboa y Spirokraken. Hacia el desierto, próximamente. **Arreglo en Aldea Tres Ríos**: los tambores del escenario tapaban la pasarela y, tras el segundo combate, no se podía seguir; ahora el escenario va, a su escala, sobre los tablones de atrás de la plataforma y se pasa por delante. **Montura nueva**: la silueta azul plana desentonaba con los mapas; ahora es un dino marino de caparazón escamado, verde azulado, medio hundido y con espuma (Gemini, sobre el diseño del autor; 4 direcciones, sin jinete: encima va la hoja del chico o de la chica). **El agua coincide con el dibujo** en Tres Ríos, Río Grande y el Pantano: la orilla ya no es agua (el dino no nada en tierra), las balsas de Tres Ríos se pisan y desde ellas o desde la orilla se monta mirando al río. **Los vigías vuelven a su sitio** tras retarte (Matraca se quedaba en la única entrada a la tarima y el jugador no podía seguir). **Retratos de combate sin chibis**: la gente de los ríos y Chispa luchan con figuras de proporciones normales como los líderes (Gemini, sobre su diseño); los adultos, altos; los niños (Matraca, Platillo, Cascabel y Chispa) siguen siendo niños y más bajos. Prueba nueva `prueba_pantano.gd`. |
| 2026-12-19 | **Hito 17 · El Mapa de mamá** ✅ (6.3.6): por fin está en la mochila (bolsillo OBJETOS, el primero; las partidas en que la madre ya lo dio lo reciben al cargar). Todo el territorio al estilo del mapa de Rojo Fuego: regiones a color, pueblos grandes, rutas chicas, santuarios, caminos de tierra, agua y vuelo; lo visitado en color y lo demás apagado; la flecha del jugador, la estrella de la historia y su objetivo escrito; la descripción de cada lugar. Pueblo Espejismo, oculto hasta que lo marca la madre. Los lugares visitados se guardan. Prueba nueva `prueba_mapa.gd`. |
| 2026-12-19 | **Hito 18 · Volar** ✅ (6.3.8): VOLAR en el submenú del dino que vuela (no Phorusrhacos, Titanis ni Fulgopetauro); el Mapa de mamá elige un lugar visitado; un pterosaurio genérico recoge al chico o a la chica y lo deja donde se llega a ese mapa. En interiores: «¿Volar en interiores? No seas loco/loca». Prueba nueva `prueba_vuelo.gd`. |
| 2026-12-19 | **Hito 19 · Dunas Blancas** ✅ (mundo.md 11, mapa 1): por la orilla sur del Pantano empieza el desierto. Viento con arena que no para (bioma nuevo), matorral seco con Phorusrhacos, Carnivex y Minmetal, y Hieratorei y Titanis raros en el parche escondido tras la carpa. Dos nómadas y el **Cazador de las dunas** (personaje nuevo, de Gemini) retan al verte pasar; la Mujer sin dino; el **rival** (4.ª batalla, 4 dinos, as 23). Al sur, Oasis Hueso (próximamente). Prueba nueva `prueba_dunas.gd`. |
| 2026-12-19 | **Hito 20 · Oasis Hueso** ✅ (mundo.md 11, mapa 2; historia.md cap. 4, escenas 2-4): tiendas alrededor del esqueleto de un dino gigante y un oasis seco: los Buitres Polvo y Grava cerraron el cauce con una presa. El tipo raro reta con seis dinos y se va corriendo. La **Abuela Arena** cuenta Dino-dots 1 trazando en la arena el volcán, al muchacho (o la muchacha) con sus dinos y a Sekita con sus dos bestias, y luego lo borra con la mano. Vencidos los Buitres, la presa se rompe, el agua baja por el cauce y llena el oasis (dibujo nuevo); la Aguadora regala la **Megapoción** (cura todo). Con agua vuelven los guerreros de la Arena; **Ocre** (líder 6, Tierra, 5 dinos) da el **Sol de arena**, Tova tiembla, se abren los santuarios y la tribu enseña a **volar**. Carpas de Rufina y Harry. Prueba nueva `prueba_oasis.gd`. |
| 2026-12-19 | **Hito 21 · Cañón de los Huesos** ✅ (mundo.md 11, mapa 3; historia.md cap. 4, escena 5): al este del oasis (la tribu deja pasar solo tras vencer a Ocre), roca roja y esqueletos de dinos. La **Cazadora de huesos** pide su Hieratorei; un cazador y un nómada retan de paso; matorral arriba y abajo con Carnivex, Titanis y Hieratorei, y Meganflow y Ankylomaza raros. Arriba, la guarida de los Buitres: cuatro **jaulas con dinos robados** (se ven tras los barrotes). Salitre y Cardo la defienden; **Espina** solo lucha tras ellos y habla antes de sacar a su Titanis. Vencida, corta las cuerdas: el dibujo pasa a las jaulas abiertas, los dinos saltan y salen corriendo por la rampa, y la Cazadora, con su Hieratorei, da la **Red de hueso**. Al sur, la Forja de Obsidiana (próximamente). Prueba nueva `prueba_canon.gd`. |
| 2026-12-19 | **Hito 22 · Forja de Obsidiana** ✅ (mundo.md 11, mapa 4; historia.md cap. 4, escenas 6-7): al este del cañón, un pueblo excavado en roca negra con cuatro hornos. Con las jaulas del cañón cerradas, los hornos están fríos y **Óxido** no lucha. Abiertas, los dinos de Fuego vuelven y **los hornos se encienden uno a uno** (la cámara los mira; el fuego nace en cada boca y luego el dibujo pasa a la Forja ardiendo, con un resplandor que tiembla en cada horno); el herrero da las gracias a su manera. Un aprendiz reta de paso; los 2 guerreros de la Forja antes que Óxido, líder 7 (Metal, 5 dinos). Al perder llega **Ocre** con agua del oasis: los mellizos hacen las paces; Óxido da la **Red metálica** y el **Martillo de obsidiana** (trofeo, con la piedra roja en el mango) y la tribu entrega **el último inicial** que falta (si faltan dos, se elige). Harry vende la Red de hueso y, desde Óxido, la Megapoción; Don Cambalache también cambia dinos aquí (`DonCambalache`, compartido con Puerto Junco). Matorral seco con Minmetal, Carnivex y, raro, Ankylomaza. Al este, los Campos de Ceniza, solo tras vencer a Óxido. El cañón ahora sale a la Forja por el este. Prueba nueva `prueba_forja.gd`. |
| 2026-12-19 | **Hito 23 · Campos de Ceniza** ✅ (mundo.md 12, mapa 1; historia.md cap. 5, escena 1): empiezan los volcanes. Llanura gris con lluvia de ceniza y brasas que suben (nueva base `NivelVolcan`: bioma volcán, música de los volcanes, fondo de combate de la ceniza); **las fumarolas echan vapor** de verdad y **las grietas de lava laten**. Al fondo, Tova. Tres entrenadores con poca ropa camino de las termas: el **Bañista** (Dracobeast), la **Excursionista** (Carnivex y Arctodus) y el **Guardián de la lava** (Carnopress; arte nuevo de Gemini), que vigila las grietas. Tres parches de hierba de ceniza con Dracobeast, Arctodus, Carnopress y Uthabite; **Angusurus**, raro, solo en el escondido tras las rocas. Letrero hacia las Termas del Vapor (próximamente). El tinte del bioma volcán es más suave para no perder el gris de la ceniza. Prueba nueva `prueba_campos.gd`. |
| 2026-12-20 | **Hito 24 · Santuarios de los legendarios** ✅ (mundo.md 13; historia.md, interludio tras el 6.º líder): vencida Ocre se abren los tres caminos. **Boca del Gran Lago** (mapa nuevo entre el Río Grande y el pantano: se llega desde arriba y solo hay dos salidas, a la izquierda la pirámide y a la derecha el pantano): dos guardianes en canoas cierran el paso con una cuerda hasta el 6.º líder; después la cuerda ya no está. **Pirámide del Gran Lago**: Tonalli cuenta la leyenda; al pisar la escalinata, **cuatro guardianes jaguar y águila retan uno tras otro sin curarse** (si se pierde, se empieza otra vez por el primero) y arriba espera **Gigantopitlán**. **Bosque encantado**: la niebla del Bosque Hondo 2 se levanta y el río sigue hacia el este; Madre Musgo cuenta la leyenda, tres recolectores retan y **Silvatherium** duerme en el claro. **Lago de la Cumbre** (solo volando: un alud tapa el sendero) con el abuelo Nevisca, y arriba la **Cima helada** con **Yutyrano**. Los legendarios respiran en el mapa, rugen al despertar y luchan a nivel 30; atrapados, ya no vuelven. Salvajes propios en cada santuario (los dinos nuevos de las rutas legendarias). Arte de Gemini: mapas, siete personajes con hoja de caminar y retratos, y fondos de combate de la pirámide, el bosque encantado y la cumbre. **Cañón de los Huesos**: la salida a la Forja ahora se ve, con un camino de carretas y un letrero que salen por la derecha. Prueba nueva `prueba_santuarios.gd`. |
| 2026-12-20 | **Hito 25 · Termas del Vapor** ✅ (mundo.md 12, mapa 2 y 12.1; historia.md cap. 5, escenas 2-3): desde los Campos de Ceniza se llega a un pueblo-balneario de pozas escalonadas con toldos y hamacas. **Rufina** y **Harry** atienden bajo sus toldos (Harry ya vende la Megapoción). Los **Vapores** han tapado las pozas con tablones y toallas: **Toalla** y **Rodaja** vigilan el camino y **Bruma** (jefa, habla antes de sacar a su Angusurus) solo lucha tras ellos desde la Gran Terma. Al vencerla, el dibujo pasa poco a poco a las pozas destapadas, sube el vapor de todas y el pueblo corre a bañarse: desde entonces **bañarse en cualquier poza cura al equipo**. **Lumbre** toma el sol junto a su hamaca y no lucha "sin su baño" (la espera en Ciudad Ceniza). **Greda**, metida en su poza de barro, **cambia un dino por uno de Tierra al azar** según el que se ofrece (grupos de mundo.md 12.1; sin legendarios, sin repetir especie ni dar evoluciones por debajo de su nivel). El vecino arrugado y la señora del espejo cambian lo que dicen al abrirse las termas. Hierba de ceniza con Arctodus, Carnivex y, raro, Meganflow. El camino de abajo del dibujo ahora acaba en las rocas (retoque de Gemini); arriba, la escalera al Risco de las Fumarolas (próximamente). Prueba nueva `prueba_termas.gd`. |
| 2026-12-20 | **Hito 26 · Risco de las Fumarolas** ✅ (mundo.md 12, mapa 3; historia.md cap. 5, escena 4): la escalera de arriba de las Termas sube al Risco y se llega por el camino de abajo (y al bajar se vuelve a la escalera de las Termas). Subida en terrazas entre cinco fumarolas, sin pueblo: el **Vigía de las fumarolas** y el **Domador del viento** vigilan el camino (no se pueden esquivar) y una **Bañista** toma vapor junto a la fumarola de abajo. Por un desvío de escaleras se llega a la meseta de las banderas, donde **Céfira**, la domadora del viento, lucha **solo si se lo pides** y al perder regala una **Raíz vigorosa** (objeto nuevo: restaura los PA de todos los ataques, en combate y en la mochila; Harry la vende desde el 5.º líder a 300). Los **dinos voladores juegan en las corrientes**: Hieratorei y Argelenken suben con el vapor y bajan planeando. Hierba de ceniza en dos parches con Hieratorei, Titanis y Dracobeast; el **Argelenken**, raro, solo en la hierba pegada a las fumarolas. Personajes y hojas de Gemini; retratos sin chibi. La mochila ahora muestra también el Sol de arena y el Martillo de obsidiana. Arriba a la derecha, Ciudad Ceniza (próximamente). Prueba nueva `prueba_risco_fumarolas.gd`. |
| 2026-12-20 | **Hito 27 · Ciudad Ceniza** ✅ (mundo.md 12, mapa 4; historia.md cap. 5, escenas 5-7): desde lo alto del Risco se llega por la escalera de abajo a la ciudad de piedra volcánica. Plaza con **Rufina** y **Harry** bajo sus toldos (Harry ya vende la Raíz vigorosa) y una **poza que cura** al bañarse (el baño de las pozas ahora está en `NivelVolcan`). El Joven presumido, el Abuelo de la hamaca y la Niña de las pozas. El **rival** (5.ª batalla: 5 dinos, su inicial del todo evolucionado de as a 28) espera en la escalera del templo, reta al verte y, gane o pierda, se va a bañar a la poza. Arriba, el **Guerrero** y la **Guerrera de la Lava** (diseños nuevos de Gemini para sus retratos) y **Lumbre**, líder 8, en su terraza sobre el río de lava (fondo de combate propio; no lucha antes que sus guerreros). Al vencerla da la **Brasa eterna** (trofeo nuevo, icono de Gemini), las **ocho piedritas se encienden** alrededor del jugador, se abre la **cueva de los cristales** (el dibujo pasa al de la grieta abierta; Pueblo Espejismo, próximamente) y Lumbre sale al borde de la terraza: en el cielo del norte suben **señales de humo** de tres en tres. La guía del mapa de mamá manda volver a casa (el vuelo de noche, próximamente). Lumbre ya no está en las Termas cuando se llega a la ciudad. El puente sobre la lava lleva a la Subida a Tova (próximamente). Hierba de las afueras con Dracobeast, Arctodus y Carnopress. Prueba nueva `prueba_ciudad_ceniza.gd`. |
| 2026-12-20 | **Hito 28 · La vuelta a casa** ✅ (historia.md cap. 5, escena 7): tras las señales de humo, el pterosaurio del Vuelo recoge al jugador en Ciudad Ceniza (`Vuelo.recoger`) y la cinemática `vuelo_a_casa` lo lleva de noche y rápido hacia el norte: debajo pasan los mapas de verdad de cada zona en orden inverso (Ciudad Ceniza, Campos de Ceniza, Dunas, Río Grande, Bosque Hondo, Deshielo, Velecium) con bancos de nubes entre ellas, la lava que brilla y las bocanadas de mamá delante. Baja junto a la hoguera de Velecium (punto `Hoguera`; `NivelDD2.aterrizado`), de noche: la madre aviva el fuego y lo tapa y destapa con una piel mojada (pixel-draw), la quita, cuenta lo de Sekita y marca Pueblo Espejismo en el Mapa (`mapa_espejismo_marcado`, `vuelta_a_casa`); amanece y vuelve a la cueva. Si se llega andando, espera en la hoguera a que le hablen. `prueba_vuelta_a_casa` 31/0. |
| 2026-12-20 | **Hito 29 · Subida a Tova y Cráter** ✅ (mundo.md 12, mapa 5, y 5; historia.md cap. 5, escena 8 y leyenda de Ceniza Vieja): vencida Lumbre, el puente de Ciudad Ceniza (arriba a la derecha) lleva a la **Subida a Tova**: camino en zigzag entre ríos de lava con dos puentes, tres parches de ceniza (Dracobeast, Arctodus, Angusurus, Pyrobeast y, solo aquí, Jabalodon y Entherror, 27–30), los guardianes de la lava (Dracobeast 28 + Pyrobeast 29; Arctodus 28 + Angusurus 29) y el Explorador (Carnopress 29, Meganflow 29), y el refugio de **Ceniza Vieja** (hoja de Gemini), que cuenta la leyenda. Arriba, entre dos rocas, el **Cráter de Tova**: lago de lava con la isla de las piedras talladas; **Lavasuchus** nada medio hundido en la lava del oeste (`Legendario`, nivel 30) y se lucha sobre `combate_crater`. Mapas de Gemini (`subida_tova`, el anterior guardado como `subida_tova_v1`; `crater_tova`). `prueba_tova` 34/0. |
| 2026-12-20 | **Hito 30 · Arreglos del autor** ✅: Sables de historia y Mordida certera roban el 50 % del daño y RompeHuesos el 40 %. **Cráneo de capturado** en el recuadro del rival (20 familias dibujadas por el autor). Retrato de Bruma recortado de nuevo del dibujo del autor (con su espejo, sin alas de vapor). Hojas de caminar **chibi** para los guardianes jaguar y águila, la Madre Musgo, Tonalli y los recolectores. La cuerda abierta de la Boca del Gran Lago ya no tapa el paso. **Cañón de los Huesos**: sin el esqueleto gigante de abajo y con un sendero hasta la salida a la Forja. **Ciudad Ceniza** rehecha: la cueva de los cristales (a Pueblo Espejismo) a la derecha, escalera al puente de Tova, casas con su puerta a ras de suelo, Rufina bajo su toldo y un nido con un huevo de Pyrobeast junto al templo. |
| 2026-12-20 | **Hito 31 · Pueblo Espejismo** ✅ (mundo.md 13, mapa 1; historia.md cap. 6, escenas 1-2): vencida Lumbre, la cueva de los cristales de Ciudad Ceniza lleva al pueblo, dentro de una cueva enorme de rocas que brillan (las gemas laten, cada una con su color). Se entra por la boca de abajo y ahí espera el **rival** (6.ª y última batalla: 6 dinos, as 30), que después se queda cuidando la entrada. Dos escaleras suben a la plaza de la gema grande, con **Rufina** y **Harry** en su versión de gemas. El Anciano de las gemas, la Anciana tejedora, el Pulidor, la Niña de la cueva y la Guardiana del camino alto repiten la frase del espejismo y cuentan la leyenda de Sekita. El túnel de arriba a la derecha sube al Camino alto (próximo hito). Mapa, hojas de caminar (chibi) y fondo de combate de Gemini. `prueba_pueblo_espejismo` 34/0. |
| 2026-12-20 | **Hito 32 · Camino alto** ✅ (mundo.md 13, mapa 2; historia.md cap. 6, escena 3): el túnel de arriba de Pueblo Espejismo sube al Camino alto, que se entra por abajo a la izquierda. Sube en terrazas y escaleras entre cristales enormes hasta la salida de la cima, arriba en el centro. Las gemas brillan más cuanto más arriba está el jugador y, en la última subida, se oye el eco: «…caerán… en caos…». Dos **Guardianes de las gemas** vigilan el camino (Ankylomaza 29 + Stygiferro 29; Glacitaurus 29 + Argelenken 30), y en los tres parches de cristales salen Ankylomaza, Stygiferro, Glacitaurus y Argelenken (28-30). Guardianes nuevos de Gemini (diseño y hoja chibi). La salida a la cima, en el próximo hito. `prueba_camino_alto` 23/0. |
| 2026-12-20 | **Hito 33 · Cima de las gemas** ✅ (mundo.md 13, mapa 3; historia.md cap. 6, escenas 3-4): por la salida de arriba del Camino alto se llega a la cima por la boca de una cueva. Escaleras a los lados suben a la plaza de la piedra roja. Al mirarla, los ocho premios salen de la mochila, flotan, lanzan hilos de luz a la piedra y se forma el espejismo de Sekita (holograma). Combate final: 6 dinos a nivel 30, el primero fuerte contra el inicial del jugador (T-Rey → Deprax, Mozza → Styleaf, Trice → T-Doom), y el rival se ve como espejismo en el combate. Si se pierde, los premios vuelven a la mochila, el equipo se cura y Sekita espera. Si se gana, Sekita se despide y se desvanece, y los premios quedan para siempre al pie de la piedra, transparentes. |
| 2026-12-20 | **Hito 34 · Los finales** ✅ (historia.md cap. 6, escenas 4a y 4b): tras el combate con Sekita (al perder, solo la primera vez), el pterosaurio vuela al atardecer de Pueblo Espejismo a Velecium, sobre los mapas de cada zona. Mamá recibe al jugador junto a la hoguera y sale la pantalla final en pixel art (Gemini): al perder, el jugador y su madre junto a la hoguera en una montaña de la tundra; al ganar, los dos en la cima, reflejados en la piedra roja, con los ocho premios al pie, y ahí habla mamá. Hay versión de chico y de chica. Los dinos del equipo están alrededor, vivos. Luego el texto final y «Continuar», que guarda y empieza el postgame en Velecium. |
| 2026-12-20 | **Hito 35 · El postgame** ✅ (historia.md cap. 6, escena 5): tras ver un final, el protagonista y su madre visten la ropa de Espejismo en todo el juego (caminar, reacciones y vuelo; decisión del autor). Vencido Sekita, cada líder acepta revancha («¿Revancha? Esta vez, con todo.») con su equipo en su última evolución y a nivel 30: da monedas, no trofeo, y se puede repetir. El rival se queda en Pueblo Espejismo para retarlo cuando se quiera (6 dinos a nivel 30), y el tipo raro vuelve a Velecium, frente a la cueva del jugador. Si se perdió contra Sekita, se le puede volver a retar; al ganarle se ve el final de ganar. |
| 2026-12-20 | **Hito 36 · Pulido para el postgame** ✅ (pedidos del autor tras jugar la historia): fondos de combate en HD; diálogos sin caracteres que la letra no tiene; se pasa por detrás de la piedra de Pueblo Espejismo; los dinos de Sekita menos transparentes; cráneo de paquicefalosaurio; el estado del rival debajo del cráneo; la Red de hierro se compra en el postgame (1500) y no falla. El tipo raro avisa al empezar el postgame ("me faltan cinco…") y, desde que se le vence en las dunas, enseña en la tienda del profesor los ataques del dino o de su línea evolutiva. Farmsworth evalúa la Dinorecorder en 5 tramos. Los legendarios se ven haciendo lo suyo (Lavasuchus sumergido y salta al despertar; Silvatherium y Yutyrano dormidos; Gigantopitlán sentado), y un cartel en el Bosque Hondo indica el camino al Bosque encantado. |
| 2026-12-20 | **Hito 37 · El arco del rival y cinemáticas** ✅ (pedidos del autor): tras perder en la nieve, el rival se va a explorar y en cada aparición (Puerto Junco, dunas, Ciudad Ceniza, Pueblo Espejismo) cuenta un trozo de la leyenda de Sekita. Postgame: con un legendario en el equipo, el rival reta en Velecium para verlo; con uno en la Dinorecorder, Farmsworth grita y el rival entra a pedirlo (una vez por legendario). Cinemáticas de Sekita: los ocho premios lanzan su luz a la piedra y Sekita sale de ella; al ganar se deshace en chispas mientras se despide; al perder se ríe a carcajadas (pose nueva) y amenaza con volver con el caos; sonidos propios (retumbo, estallido con coro torcido, carcajada con eco). Los vuelos normales se ven como el vuelo a casa, de día, con un sitio de cada región que se cruza. La intro tiene un zoom lento en cada escena. El Lago de la Cumbre se puede volar desde que se tiene VOLAR y lleva una corona en el Mapa hasta atrapar al Yutyrano; el mapa pasa a 720×480 (45×30: la choza quedaba del alto del jugador), un alud dibujado tapa el sendero del sur y el Abuelo Nevisca es más alto. La mesa del laboratorio de Farmsworth ya no muestra restos de los rollos de red del dibujo (mesa vacía de Gemini). El fondo del combate cubre toda la pantalla. En Ciudad Ceniza el rival se va tras el combate (ya no tapa la escalera). Tras el primer legendario (Velecium), el rival espera en Pueblo Espejismo y reta con cada legendario nuevo ("¿Otro? ¡A probarlo!"). |
