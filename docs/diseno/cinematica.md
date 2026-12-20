# Cinemática inicial — Dino-dots 2

> Cómo es la cinemática que cuenta la premisa del juego, escena por escena. Los subtítulos son el texto del autor (`historia.md`, Premisa).

**Leyenda:** ✅ definido por el autor · 🟡 propuesta · 🔴 pendiente

✅ **Lo que pidió el autor:**
- Una cinemática **detallada, con movimiento y viva**, como la de Dino-dots 1.
- **Que no sean imágenes pasando,** sino una cinemática de verdad.
- **Mantener la calidad de todo.**

---

## 1. Cómo se hacía en Dino-dots 1 (y qué se mejora)

La de Dino-dots 1 (`Juego Dino-dots/scripts/cinematicas/escena_intro.gd`, `escena_viva.gd`, `dino_vivo.gd`):
- **6 escenas,** cada una con **2 a 4 capas en paralaje** (lejos, medio, cerca, frente). La cámara se desliza a la derecha en una escena y a la izquierda en la siguiente.
- **Dinos vivos sin cuadros de animación:** el shader de `DinoVivo` mueve los píxeles para que **respiren, muevan el cuello, caminen y se agachen**.
- **Pasaban cosas:**
  - Un dino que salta del lago.
  - Una estrella fugaz.
  - Una pelea.
  - La captura con **cuerdas dibujadas** que tiran de la gente.
  - Un Estegostrius que arrastra a uno y luego vuelve domado.
  - Las bestias que aparecen entre rayos.
- **Partículas** (humo, lava, chispas), temblores de cámara y sonidos de ambiente.
- **Subtítulos:** salen letra a letra. Aceptar completa el subtítulo y luego pasa; mantener Aceptar 0.7 s o pulsar Menú salta toda la cinemática. Si no se toca nada, avanza sola.

🟡 **Qué se mejora en Dino-dots 2:**
- **Más capas** (4 o 5 por escena) y **cambios de luz dentro de la misma escena**: de día a ceniza, de noche a destello, de invierno a amanecer.
- **Escenas que se encadenan:** la cámara no corta. La última escena termina exactamente en la imagen de la **pantalla de título**.
- **Acciones que cuentan la historia,** no solo ambiente: construir el refugio, el choque de Arctodus, la erupción y la evolución.
- **Paleta y detalle** de `docs/diseno/guia_pixel_art.md`.

**Duración total:** unos 90 segundos, con 6 escenas de 12 a 18 s.

---

## 2. Las escenas

Cada escena tiene sus capas (de lejos a cerca), la cámara, lo que pasa (con el segundo en que pasa), los efectos y sonidos, y el subtítulo. Los tiempos son orientativos.

### Escena 1 · La caída (unos 14 s)
**Subtítulo:** "Esta historia se sitúa miles de años después de la primera. Sekita logró destrozar el mundo, que entró en una época volcánica."

| Capas | Cielo rojo oscuro · cordillera con 3 volcanes · la cima del volcán de Dino-dots 1 · rocas de primer plano |
|---|---|
| **Cámara** | Empieza cerca de la cima y se aleja despacio hacia atrás y hacia arriba |

**Qué pasa:**
- **0 s** · En la cima, **Sekita** montado en **Mamuthus**, con **SaberBeast** al lado. Las dos bestias están oscuras y con los ojos rojos, como en el final malo de Dino-dots 1 (`caida_mundo.gd`). Delante, de espaldas, cae de rodillas **el protagonista de Dino-dots 1**.
- **3 s** · Sekita levanta el brazo. Las bestias rugen (respiran fuerte con el shader, el cuello hacia arriba) y la pantalla tiembla.
- **5 s** · Uno tras otro, **los 3 volcanes del fondo entran en erupción**: columnas de lava en partículas, humo negro que sube y tapa el sol.
- **9 s** · El cielo pasa de rojo a gris ceniza. Llueven brasas.
- **12 s** · Funde con la ceniza que cae hacia la escena 2.

**Sonido:** el rugido de las dos bestias, tres explosiones graves y el viento caliente.

### Escena 2 · Los refugios (unos 16 s)
**Subtítulo:** "Por lo mismo, muchos humanos empezaron a aliarse con los dinos y a armar refugios…"

| Capas | Cielo gris con brillo naranja · ríos de lava lejos · la ladera donde se construye · rocas y huesos en primer plano |
|---|---|
| **Cámara** | Se desliza despacio de izquierda a derecha |

**Qué pasa** (todo a la vez; el refugio se va **completando** mientras pasa la cámara):
- Un **Brontopress** arrastra troncos atados con cuerda, y dos neandertales empujan detrás.
- Un **Mamuthus** levanta una piedra grande con la trompa y la coloca: la pared del refugio crece una fila.
- Un **T-Rey** enciende una hoguera de un soplido; los niños se acercan a calentarse.
- Un **Mozza** saca peces de un río humeante y se los da a una mujer.
- Al fondo, un río de lava avanza despacio; un **Arctodus** de pie, a lo lejos, vigila. Es el primer vistazo al héroe.
- **13 s** · El refugio está terminado: humanos y dinos entran juntos y la hoguera ilumina la entrada.

**Efectos:** brasas que flotan, ceniza fina y el brillo de la lava que late en el suelo.
**Sonido:** golpes de piedra, el chisporroteo del fuego y un tambor lejano (la música de la tribu).

### Escena 3 · Arctodus contra Sekita (unos 15 s)
**Subtítulo:** "…hasta un último día en que Arctodus enfrentó solo a Sekita…"

| Capas | Noche de tormenta con relámpagos · llanura de roca negra agrietada con lava · Sekita y las bestias a la derecha · Arctodus a la izquierda · lluvia de ceniza en primer plano |
|---|---|
| **Cámara** | Quieta y centrada; se acerca un poco en cada intercambio de miradas |

**Qué pasa:**
- **0 s** · Silencio. **Arctodus** de pie sobre las dos patas, solo, a la izquierda. Al otro lado, **Sekita** sobre Mamuthus y SaberBeast.
- **2 s** · Un **relámpago** ilumina la escena de blanco un instante y muestra todas las siluetas.
- **4 s** · Arctodus **ruge** (el cuello hacia atrás). La ceniza se aparta en un círculo.
- **6 s** · SaberBeast se agacha para saltar y Mamuthus baja los colmillos.
- **8 s** · **Los tres cargan.** La cámara se acerca deprisa al centro.
- **10 s** · **El choque:** destello blanco, la pantalla tiembla fuerte y una onda de choque sale del centro. La onda es un anillo que levanta polvo y lava.
- **11 s** · Funde a blanco.

**Sonido:** truenos, el rugido de Arctodus, las pisadas de la carga y, en el choque, **un silencio** de medio segundo seguido de un estruendo.

### Escena 4 · Tova (unos 16 s)
**Subtítulo:** "…y la explosión que generó dicha batalla activó a Tova, el Supervolcán. Cuando Tova hizo erupción, el mundo se sumió en terror, caos y lava…"

| Capas | Cielo · **Tova**, enorme, ocupando el fondo · bosques y aldeas en el valle · gente y dinos huyendo · rocas en primer plano |
|---|---|
| **Cámara** | Empieza abajo y **sube** por la ladera de Tova hasta el cráter |

**Qué pasa:**
- **0 s** · Desde el blanco aparece Tova, tranquilo, humeando un poco.
- **2 s** · El suelo tiembla. Salen grietas de lava por la ladera.
- **5 s** · **Erupción:** una columna de fuego y humo sale del cráter y sube fuera de la pantalla. El cielo se vuelve rojo.
- **7 s** · **Bombas de lava** caen como meteoritos (como en `caida_mundo.gd`) y dejan incendios en el valle.
- **9 s** · Abajo, **gente y dinos huyen** hacia la izquierda: un Veloraz con un niño encima, un Brontopress con tres personas, una mujer que tira de un Trice. Todos corren.
- **12 s** · Una **nube ardiente** baja por la ladera y tapa todo.
- **14 s** · Negro.

**Sonido:** el retumbar creciente, la explosión, gritos lejanos, rugidos que huyen y el viento de fuego.

### Escena 5 · El invierno volcánico (unos 18 s)
**Subtítulo:** "Después de la lava vino un invierno que obligó a humanos y dinos a evolucionar juntos durante miles de años, hasta el día de hoy…"

| Capas | Cielo gris oscuro · montañas cubiertas de nieve gris · la boca de una cueva-refugio · el grupo junto al fuego · nieve gris en primer plano |
|---|---|
| **Cámara** | Quieta. Es la escena del **paso del tiempo** |

**Qué pasa:**
- **0 s** · De la oscuridad sale una **nevada de ceniza**. En la boca de una cueva, un grupo de neandertales y dinos de **Dino-dots 1** se aprieta junto a un fuego pequeño. Los dinos rodean a la gente con el cuerpo, para darles calor.
- **4 s** · **Paso del tiempo.** La nieve se acumula en capas y el fuego se apaga y se enciende varias veces. El cielo pasa de gris a casi negro y vuelve a gris.
- **7–14 s** · **La evolución, en tres destellos suaves**, uno cada 2–3 s. En cada destello las figuras cambian un poco:
  - Los neandertales se vuelven los de Dino-dots 2: algo más altos, con ropa de pieles de la tundra.
  - Los dinos pasan a formas de Dino-dots 2: un T-Rey se convierte en **T-Doom**, una cría de Mamuthus en **Tundruthus**, un Veloraz en **Uthabite**, y aparecen **Criolophus** y **Voltardilla** nuevos.
  - Un contador tallado en piedra en una esquina marca el paso del tiempo: rayas que se multiplican.
- **15 s** · La nevada se aclara. Entra el primer **rayo de sol** por la boca de la cueva.

**Sonido:** el viento helado, el crepitar del fuego y, en cada destello, una nota grave larga.

### Escena 6 · El mundo nuevo (unos 14 s) → pantalla de título
**Subtítulo:** "Después del invierno volcánico, provocado por la ceniza que se extendía por toda la atmósfera, los ahora Homo sapiens neandertales, junto con nuevos dinos, se asoman a explorar y pelear en un nuevo mundo, todo por el afán de sobrevivir."

| Capas | Cielo de amanecer · montañas nevadas · el valle verde con el río · el risco nevado · nieve fina en primer plano |
|---|---|
| **Cámara** | Sale de la cueva hacia fuera y termina **exactamente en el encuadre de la pantalla de título** |

**Qué pasa:**
- **0 s** · Desde dentro de la cueva, la luz del amanecer. Un **chico y una chica** (los protagonistas, de espaldas) salen al risco nevado. Detrás asoma un **Voltardilla**.
- **3 s** · La ceniza termina de despejarse: el sol sale entre las montañas y los rayos se abren en abanico. Es la misma luz de la pantalla de título.
- **5 s** · El valle se llena de color, desde el gris hasta el verde, como si la imagen se coloreara.
- **8 s** · Cruza el cielo la **bandada de Pterocatcher** de la pantalla de título.
- **10 s** · El Voltardilla se sube de un salto al hombro del chico (o de la chica).
- **12 s** · El subtítulo se va. Cae la **tabla del logo** colgada de sus cuerdas, se balancea, y aparece "PULSA ACEPTAR". **Ya es la pantalla de título**, sin corte.

**Sonido:** el viento que se calma, pájaros y la música del título que empieza.

---

## 3. Reglas de toda la cinemática

- ✅ **Se ve viva en todo momento:**
  - Siempre hay algo que se mueve.
  - Ningún dino está quieto: como mínimo **respira** (shader de `DinoVivo`).
  - Las personas parpadean y miran.
- 🟡 **Saltar:** como en Dino-dots 1.
  - **Aceptar** completa el subtítulo y luego pasa a la siguiente escena.
  - **Mantener Aceptar 0.7 s o pulsar Menú** salta toda la cinemática y lleva a la pantalla de título.
  - Si no se pulsa nada, avanza sola.
- 🟡 **Subtítulos:** en una barra de **pergamino** abajo (estilo de `interfaz.md`), letra a letra, con la fuente DinoPixel. Las frases largas se reparten entre dos escenas, como en Dino-dots 1.
- 🟡 **Cuándo sale:** al elegir **Nueva partida**, antes de elegir chico o chica (como en Dino-dots 1). En el menú de opciones se puede **volver a ver**.
- 🟡 **Música:** una sola pieza que crece:
  - Grave y tensa en las escenas 1–4.
  - Fría y lenta en la 5.
  - Se abre en la 6 hasta enlazar con la música del título.

---

## 4. Lo que hay que preparar (arte nuevo)

Todo según `docs/diseno/guia_pixel_art.md`, con la paleta de cada momento: rojo y ceniza (1–4), gris helado (5) y amanecer (6).

| Escena | Fondos por capas | Personajes y dinos |
|---|---|---|
| 1 | Cielo rojo, cordillera con 3 volcanes, cima de Dino-dots 1 | Sekita (de Dino-dots 1), Mamuthus y SaberBeast oscuros, protagonista de Dino-dots 1 de espaldas |
| 2 | Cielo de ceniza, ríos de lava, ladera del refugio (con el refugio por partes) | Brontopress, Mamuthus, T-Rey, Mozza, Arctodus lejos; 5–6 neandertales de Dino-dots 1 |
| 3 | Noche de tormenta, llanura negra con lava | Arctodus, Sekita sobre Mamuthus, SaberBeast; onda de choque |
| 4 | Tova enorme por partes (cráter, ladera, valle) | Gente y dinos huyendo (siluetas en movimiento); bombas de lava |
| 5 | Cueva-refugio con nieve gris | Grupo de Dino-dots 1 y su versión de Dino-dots 2 (T-Doom, Tundruthus, Uthabite, Criolophus, Voltardilla) |
| 6 | El fondo del título, por capas, más el interior de la cueva | Chico y chica de espaldas, Voltardilla |

🟡 **Para la escena 6:** la imagen del título debe estar separada en **capas**: cielo, montañas, valle, risco y personajes. Así sirven tanto para la cinemática como para el título animado (`arte/maqueta_titulo/`).

---

## 5. Cinemáticas durante el juego ✅/🟡

✅ **Lo que pidió el autor:** cinemáticas cuando pasa algo en el mundo (por ejemplo, **una roca que se mueve: que se vea**), en el final al **subir a la cima de Espejismo**, y una en la que **se vea al personaje llegando**, antes de empezar la historia con Sekita.

### 5.1 Reglas de todas las cinemáticas cortas 🟡
- **Se hacen con el motor del juego**, en el mismo mapa: no son videos.
- **Bandas negras:** al empezar, entran dos bandas negras de 12 px arriba y abajo. El jugador sabe que mira y no controla.
- **La cámara se mueve sola** con frenada suave hasta lo que pasa, y al terminar vuelve al jugador.
- **Duran de 3 a 8 segundos.** Las frases van en la caja de pergamino, cortas.
- **Aceptar las acelera.** La primera vez no se pueden saltar; si se repiten (al volver al sitio), sí.
- **Siempre con movimiento y sonido:** si algo se abre, se ve abrirse; si algo se enciende, la luz se extiende; la pantalla tiembla con lo pesado.

### 5.2 Los jefes de banda antes de su último dino ✅
✅ Como **Kelvin** en Dino-dots 1: cuando al jefe de banda solo le queda un dino, **antes de sacarlo**, el combate se para un momento.
1. El jefe **entra en la pantalla de combate** deslizándose desde la derecha, donde estaba su dino.
2. Dice **una o dos frases** en la caja de texto, con su nombre.
3. **Sale**, y su último dino aparece con su entrada de siempre. Sigue el combate.

Dura unos 2–3 segundos; Aceptar pasa las frases.

| Jefe | Su último dino | Qué dice |
|---|---|---|
| Brasa (Tizones) | Criolophus | "¡¿Qué?! ¡Mi hoguera no se apaga así como así!" / "¡Criolophus! …Ya sé que eres de hielo. ¡Pero lucha igual!" |
| Bellota (Raíces) | Brontopress | "¡Ni se te ocurra pisar mi huerto!" / "¡Brontopress! ¡Siéntate encima si hace falta!" |
| Terrón (Terrazas) | SaberBeast | "Ni el viento me ha movido nunca de esta terraza." / "¡SaberBeast! ¡Enséñale lo que es estar arriba!" |
| Bombo (Tres Ríos) | Ictiorey | "¡¡ESTO ES EL GRAN FINAL!!" / "¡¡REDOBLE DE TAMBOR!!" *(toca un redoble)* "¡¡ICTIOREY!!" |
| Bombo (Pantano) | Ferroboa | "¡¡QUE SE APAGUEN LAS LUCES!!" / "…No, espera, que no se apaguen. ¡¡FERROBOA, AL ESCENARIO!!" |
| Espina (Buitres) | Titanis | "¿Sabes qué pasa aquí cuando pierdes? Que nadie viene a buscarte." / "Titanis. Termina esto." |
| Bruma (Vapores) | Angusurus | "¡Me estás haciendo sudar! ¡Y el sudor da arrugas!" / "¡Angusurus, rápido, que se me corre la mascarilla!" |
| Sekita (final) 🟡 | Tundruthus | "Las dos bestias, otra vez… como aquel día. Tú no lo recuerdas. Yo sí." / "¡Vamos, viejo Mamuthus!" |

🟡 **Música:** al entrar el jefe, la música baja; con el último dino vuelve más rápida.

### 5.3 Cinemáticas de la historia, por capítulo 🟡
Cada vez que el mundo cambia, se ve cómo cambia:

| Capítulo | Momento | Qué se ve |
|---|---|---|
| Tundra | **Los Tizones devuelven la leña** | Chispa y Hollín sacan haces de leña de la hoguera gigante y se los cargan a la espalda; la hoguera del barranco se hace pequeña |
| Tundra | **La hoguera de Colmillo Blanco vuelve a arder** | El jugador echa la leña; una chispa, una llama, y la luz naranja se extiende por la nieve. La tribu se acerca a calentarse y Nevra da un paso adelante |
| Tundra | **Se abre el Paso del Glaciar** | El guardián empuja con su lanza una **losa de hielo** que tapa la cueva. Se desliza con un crujido, la pantalla tiembla y cae nieve del techo |
| Bosque | **Las Terrazas liberan los nidos** | Los de las Terrazas arrancan las coles de las repisas; los Pterocatcher bajan en círculos y se posan |
| Bosque | **Plantan la Semilla Madre** | Bellota y Terrón cavan a la vez (y chocan las palas); la Semilla baja al hoyo y asoma un brote verde que se abre en dos hojas |
| Ríos | **Se quitan las redes** | Los Estruendo tiran de las redes; los peces saltan río arriba en fila, brillando |
| Ríos | **Primer viaje en dino acuático** | Tu dino de Agua sale del río, el jugador se sube y la cámara se abre al Río Grande mientras arrancan |
| Ríos | **El pantano se ilumina** | Los Estruendo replantan los hongos y la luz verde y azul se **extiende de hongo en hongo** por los caminos hasta el escenario |
| Ríos | **El concierto** | El pantano entero bailando; Bombo toca y los hongos laten al ritmo |
| Desierto | **Se abre la presa** ✅ | Al vencer a los Buitres, **las rocas de la presa ruedan una a una**, cada vez más deprisa; el agua rompe por el hueco, baja por el canal y el oasis se llena. Las palmas se mecen |
| Desierto | **Tova despierta** | El suelo tiembla; a lo lejos, Tova echa humo. Cuatro vistazos rápidos: la cima helada, la niebla del bosque, la pirámide en el lago y el cráter |
| Desierto | **Primer vuelo** | El jugador sube a su dino volador, que despega levantando arena; la cámara lo sigue hacia arriba y se ve el desierto desde el cielo |
| Desierto | **Se abren las jaulas** | Las puertas de ramas caen; los dinos robados salen corriendo hacia sus dueños, que los abrazan |
| Desierto | **Los hornos se encienden** | Los dinos de Fuego vuelven a la Forja y, uno a uno, los hornos se iluminan de naranja por la calle |
| Desierto | **Los mellizos** | Ocre llega con los cántaros, Óxido deja el martillo y los dos se quedan frente a frente; se tocan la cicatriz de la barbilla a la vez |
| Volcanes | **Se destapan las termas** | Los Vapores quitan las piedras y las toallas; el vapor sale de las pozas una tras otra, como una escalera de nubes |
| Volcanes | **Señales de humo** ✅ | Al salir del templo de Lumbre, nubecitas de humo suben en el cielo del norte. El jugador vuela de noche siguiendo la columna; debajo pasan los volcanes, el desierto, los ríos, el bosque y la tundra. Aterriza junto a la hoguera de Velecium, donde la madre retira la piel mojada (`historia.md`, cap. 5, escena 7) |

### 5.4 Los santuarios de los legendarios 🟡
| Santuario | Al llegar | El legendario aparece |
|---|---|---|
| **Bosque encantado** | La **niebla se levanta** desde el suelo hacia arriba, mostrando árboles gigantes con flores que brillan | Silvatherium **camina** entre los árboles y a cada paso brotan flores; se para y mira al jugador |
| **Pirámide** | Los guardianes empujan la **puerta de piedra**, que baja con polvo y temblor | Gigantopitlán **salta** desde lo alto de la pirámide, cae de pie (la pantalla tiembla) y se golpea el pecho |
| **Cima helada** | Ventisca que se calma | Yutyrano **baja** del pico entre la nieve, ruge y su cresta de hielo brilla |
| **Cráter de Tova** | La lava burbujea | Lavasuchus **emerge** despacio de la lava (primero los ojos, luego el lomo) y abre las fauces |

### 5.5 La subida a la cima de Espejismo ✅
✅ La subida por el Camino alto es una cinemática.
- El jugador camina solo por la senda de la cueva.
- Las gemas de las paredes **se encienden a su paso**, una tras otra, y se apagan detrás.
- Se oye el eco de la frase, cada vez más claro: «…caerán… en caos…».
- La senda sube y la cámara se eleva con ella.

### 5.6 La llegada a la cima ✅ (antes de Sekita)
✅ **Se ve al personaje llegando**, y después empieza la historia con Sekita. Unos 14 segundos:
1. **0 s** · El jugador sale del último escalón a la **cima de las gemas**. La cámara lo sigue desde atrás.
2. **2 s** · La cámara se aparta y se abre: la cima entera, cubierta de gemas de colores, y en el centro la **piedra grande que parece un rubí**. Arriba, el cielo abierto.
3. **4 s** · El jugador se acerca despacio a la piedra. En ella se ven **su reflejo** y el de sus dinos.
4. **6 s** · ✅ La mochila **vibra**. Los ocho premios salen uno a uno y se ponen **en fila encima del protagonista**, flotando y mirando hacia la piedra. 🟡 Cada uno suena con una nota distinta al ocupar su sitio.
5. **9 s** · 🟡 La gema de cada premio lanza un hilo de luz a la piedra. Detrás del reflejo aparece **otra figura**, una silueta con lentes. El jugador se gira, pero no hay nadie.
6. **11 s** · La luz de todas las gemas y de los premios viaja hacia el centro y se junta. Empieza a formarse **el espejismo de Sekita** (`historia.md`, capítulo 6).

**Sonido:** el viento de la cima, un zumbido de cristal que crece y, cuando aparece la silueta, el silencio.
