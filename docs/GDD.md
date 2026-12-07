# GDD — Dino-dots 2: La evolución inminente

> **Documento de diseño del juego (Game Design Document).** Es un documento vivo, igual que el de Dino-dots 1.
> Ubicación: `Dino-Dots2/docs/GDD.md`.
> Documentos del autor para esta parte (son la fuente de verdad de su contenido):
> - `historia.md`: la historia y los diálogos.
> - `personajes.md`: el diseño de los personajes.
> - `DiseñoDinos.md`: el diseño de los dinos (parte de los de Dino-dots 1).
> - `Diseñoataques.md`: los ataques, los tipos y los estados (parte de los de Dino-dots 1).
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
| Plataformas | Windows, web (Docker/Coolify) y Android 🟡 (las tres que ya tuvo Dino-dots 1) |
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
- 🔴 ¿Siguen existiendo los 15 dinos de Dino-dots 1? 🟡 Propuesta: son los **ancestros** de los dinos nuevos (sección 8.2).
- 🟡 Los lugares de la primera parte pueden aparecer **enterrados en ceniza o roca volcánica**, como ruinas o fósiles reconocibles: el esqueleto del prado, la boca del volcán, el trono de Sekita.

---

## 3. Historia

### 3.1 Premisa ✅
Está escrita por el autor en `historia.md`. Se explica en la **primera cinemática**.

### 3.2 Cinemática inicial ✅/🟡
✅ Cuenta la premisa con imágenes y subtítulos, como en Dino-dots 1.
🟡 Pantallas propuestas (en `historia.md`): Sekita y el mundo volcánico → humanos y dinos en refugios → Arctodus frente a Sekita → la erupción de Tova → el invierno volcánico (pasan miles de años) → un neandertal y un dino nuevo se asoman al mundo nuevo.
🟡 Se hace con las piezas animadas de Dino-dots 1 (`EscenaIntro`, `EscenaViva`, `DinoVivo` y `CaidaMundo`), no con video. La erupción y la ceniza, con partículas 2D.

### 3.3 El protagonista 🔴
Un ***Homo sapiens* neandertal** del mundo nuevo. 🟡 Como en Dino-dots 1, se elige Hombre o Mujer y se escribe un nombre de hasta 8 letras. Su diseño va en `personajes.md`.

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

- Los dinos empiezan en **nivel 5** y llegan como máximo a **nivel 30** 🟡.
- Ganan experiencia **al vencer** a un dino rival. Solo la gana el dino que luchó 🟡 (sin repartir, para que sea simple).
- Las estadísticas crecen con el nivel respetando el **total y el perfil** de la especie (el generador de Dino-dots 1 se reutiliza: se genera el reparto una vez por partida y se escala con el nivel).
- 🟡 Fórmula de partida: `stat_en_nivel = round(stat_base × (1 + (nivel − 5) × 0.04))`. Los PS máximos siguen siendo `PS + 30`.

### 6.2 Evolución
✅ En la historia, humanos y dinos **evolucionaron juntos**. 🟡 En el juego, eso se ve en que los dinos del jugador evolucionan:
- Cada dino que evoluciona tiene una **especie siguiente** con su propio total, perfil y ataques (los diseña el autor en `DiseñoDinos.md`).
- Al llegar a cierto nivel **al final de un combate**, el dino evoluciona con una animación (destello, silueta, nueva forma) y su grito nuevo.
- 🔴 ¿El jugador puede cancelarla, como en Rojo Fuego?
- Al evolucionar, el dino **conserva** su nivel y sus PS y PA en proporción; cambia de sprite, de estadísticas y de ataques.

### 6.3 Objetos 🔴
| Objeto | Qué hace |
|---|---|
| Poción / Superpoción / Hierba Med. | Igual que en Dino-dots 1 ✅ |
| **Ámbar** 🟡 | Evoluciona a un dino que ya tiene el nivel, si el jugador había cancelado la evolución |
| 🟡 Objetos del mundo nuevo (ceniza, obsidiana, hielo) | Por definir |

### 6.4 Lo que se hereda sin cambios ✅
Tabla de tipos y estadísticas por tipo, fórmula de daño, golpe crítico (7.8 %, ×1.5), etapas, estados (quemadura, retroceso, recarga, no consecutivo, aturdir), PA, IA del rival, equipo de hasta **5 dinos**, acciones **LUCHAR / DINOS / MOCHILA** (sin Huir), −15 monedas al perder, curación, guardado en `user://save.json`, pantalla de combate estilo GBA, animación y sonido propios de cada ataque.

🔴 **¿Tipos nuevos?** Dino-dots 1 tiene Fuego, Agua, Planta y Tierra (más Normal para ataques). Un mundo que pasó por la lava y un invierno volcánico da para tipos como **Hielo** o **Ceniza** 🟡; si el autor los añade, se amplía la tabla de `Diseñoataques.md` y la de la sección 9.

---

## 7. Niveles 🔴
Dependen de la historia. Reglas heredadas de Dino-dots 1 🟡: **una pantalla fija de 15×10 casillas por nivel**, las salidas que hacen avanzar la historia **siempre al norte**, y una salida al sur para volver al nivel anterior.

🟡 Paisajes que salen de la premisa:
- Campos de **ceniza** y **roca volcánica** enfriada (obsidiana), con restos del invierno: nieve gris, hielo.
- **Refugios** de las tribus, excavados en la roca o hechos con huesos y pieles.
- Bosques y praderas **nuevos** que vuelven a crecer.
- **Ruinas** del mundo de Dino-dots 1 asomando entre la roca.
- La **caldera de Tova**.

🟡 La paleta ocre y tierra de Dino-dots 1 se amplía con grises de ceniza, azules fríos del invierno y el verde del mundo que renace.

### 7.1 Equipos de los rivales 🔴
Cuando estén la historia y los dinos. 🟡 Los niveles de los rivales suben con el avance (de nivel 5 al principio hasta unos 25 al final).

### 7.2 Finales y postgame 🔴
🟡 Como en Dino-dots 1: dos finales según el combate final, y un postgame al pulsar Continuar.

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

### 8.2 Los dinos de Dino-dots 1 🔴
Sus diseños están en `DiseñoDinos.md` como base. Pasaron miles de años, así que falta decidir si siguen existiendo:

| Tipo | Dinos de Dino-dots 1 |
|---|---|
| Fuego | T-Rey, Veloraz, Carnivex, Dracobeast |
| Agua | Mozza, Ictiorey, Dunkletipus, Spirokraken |
| Planta | Trice, Parasiphon, Brontopress, Estegostrius |
| Tierra | SaberBeast, Mamuthus, Arctodus |

🟡 Propuesta: son los **ancestros** de los dinos nuevos. Cada dino nuevo puede descender de uno de ellos (por ejemplo, un descendiente de Mozza adaptado al hielo), y así el jugador reconoce a los de la primera parte.

### 8.3 Dinos nuevos 🔴
| # | Hueco (propuesta) | Diseño |
|---|---|---|
| 1–3 | Tres iniciales (uno de Fuego, uno de Agua y uno de Planta, como en Dino-dots 1) | 🔴 |
| 4–6 | Sus evoluciones | 🔴 |
| 7+ | El resto de dinos nuevos (Tierra necesitaba más especies) | 🔴 |
| — | ¿Un legendario nuevo? | 🔴 |

Los huecos son una propuesta: el autor manda.

### 8.4 Arte de los dinos ✅ (como en Dino-dots 1)
- Sprites de combate de frente, entre **52 y 92 px**, apoyados abajo (`SpriteDino`). Si no hay sprite de espalda, se usa el de frente reflejado.
- El autor entrega pixel art (aunque esté ampliado): `importar_arte_gemini.py` encuentra la cuadrícula y usa los píxeles originales.
- Cada especie necesita su **grito** (`assets/audio/gritos/<id>.wav`, sintetizado con `generar_sonidos.py`).
- Cada ataque nuevo necesita su **animación** (`AnimacionAtaque._<id>`) y su **sonido** (`efectos/ataque_<id>.wav`).

---

## 9. Tipos ✅ (heredados)
Ver `Diseñoataques.md` y Dino-dots 1, sección 9. Fuego ×1.5 contra Planta y ×0.75 contra Agua; Agua ×1.5 contra Fuego y ×0.75 contra Planta; Planta ×1.5 contra Agua y ×0.75 contra Fuego; Tierra ×1.25 contra Tierra. 🔴 Cambia si el autor añade tipos (6.4).

## 10. Combate ✅ (heredado) + 🟡 lo nuevo
Igual que Dino-dots 1, más:
- Mensaje de experiencia al vencer a un dino y de subida de nivel.
- Barra de experiencia bajo la de PS del dino del jugador.
- Evolución al terminar el combate (6.2).

## 11. Economía 🟡
Heredada (monedas por vencer líderes, −15 al perder, tienda y curación). Se añade el **Ámbar** (6.3). 🔴 ¿Hay combates salvajes para ganar experiencia y monedas? Sin ellos, la experiencia solo sale de la historia y los niveles deben calcularse para que alcance.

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
- **Web:** `despliegue/` con Docker Compose y PostgreSQL por `DATABASE_URL` (nunca en el código).
- **Android:** los cambios de `Dino-APK` (`scripts/movil/`, controles táctiles, icono) entran **desde el principio** en el proyecto, no en una copia aparte. 🔴 Firma: ¿la misma llave que Dino-dots 1 o una nueva? (Es otra app, así que puede ser nueva.)

---

## 13. Fuera de alcance en esta versión
- Captura de dinos (los dinos se consiguen con la historia, como en Dino-dots 1) 🟡.
- Multijugador, mundo abierto, mapas aleatorios, diálogos con ramas.
- Importar la partida de Dino-dots 1.

---

## 14. Micro-hitos 🟡 (un commit por hito)

| Hito | Qué se construye | Criterio de aceptación |
|---|---|---|
| **0 · Proyecto** | Copia del proyecto de Dino-dots 1, renombrado; Android integrado; `PROJECT_CONTEXT.md` nuevo; todas las pruebas heredadas pasan | F5 abre el título de Dino-dots 2 y `bash tests/ejecutar_pruebas.sh` pasa |
| **1 · Experiencia y niveles** | `experiencia`, `nivel`, fórmula de 6.1, barra de experiencia, mensajes | Prueba: un dino sube de nivel tras ganar y sus stats respetan el perfil |
| **2 · Evolución** | `evoluciona_a`, animación de evolución, Ámbar | Prueba: un dino evoluciona al nivel indicado y conserva PS y PA en proporción |
| **3 · Dinos nuevos (datos)** | Las especies y ataques del autor en `.tres` | `prueba_catalogo.gd` comprueba todos contra `DiseñoDinos.md` y `Diseñoataques.md` |
| **4 · Arte y sonido de los dinos nuevos** | Sprites del autor, gritos, animación y sonido de cada ataque | `prueba_sonido.gd` pasa; tiras de captura de los ataques nuevos |
| **5 · Cinemática inicial** | La premisa de `historia.md`: refugios, Arctodus contra Sekita, Tova, el invierno, el mundo nuevo | Se ve completa y se puede saltar |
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
- [ ] ¿Siguen existiendo los dinos de Dino-dots 1? (2.3 y 8.2)
- [ ] El protagonista: su diseño y su origen (3.3, `personajes.md`).
- [ ] La aventura completa con diálogos (`historia.md`).
- [ ] Finales y postgame (7.2).

**Dinos y combate:**
- [ ] Diseños de los dinos nuevos (`DiseñoDinos.md`) y sus ataques (`Diseñoataques.md`).
- [ ] ¿Hay tipos nuevos, como Hielo o Ceniza? (6.4)
- [ ] ¿Se puede cancelar una evolución? (6.2)
- [ ] ¿Hay combates salvajes? (11)
- [ ] Nivel máximo y niveles de los rivales (6.1 y 7.1).

**Técnico:**
- [ ] Llave de firma de Android (12.3).

### 15.1 Decisiones tomadas durante la implementación
| Hito | Decisión |
|---|---|
| — | (vacío) |

---

## 16. Registro de cambios
| Fecha | Cambio |
|---|---|
| 2026-12-07 | **GDD v0** de Dino-dots 2, armado después de revisar Dino-dots 1 (GDD, historia, diseños, código y versión Android). Definido por el autor: segunda parte que parte del final en que Sekita gana. |
| 2026-12-07 | El autor fija el canon: **solo el final malo**, sin el postgame. |
| 2026-12-07 | `DiseñoDinos.md` y `Diseñoataques.md` creados con la base de `Diseños Juego Dino.docx`. |
| 2026-12-07 | **Premisa del autor** (`historia.md`): miles de años después, época volcánica, refugios, Arctodus contra Sekita, erupción de Tova, invierno volcánico, evolución conjunta de humanos y dinos, *Homo sapiens* neandertales y dinos nuevos. Se reescriben las secciones 1 a 4, 6.2, 7 y 8, y se quitan las propuestas anteriores que ya no encajaban (salto de 10 años, resistencia contra Sekita, evolución forzada, laboratorio, personajes de Dino-dots 1 vivos). Se crea `personajes.md`. |
