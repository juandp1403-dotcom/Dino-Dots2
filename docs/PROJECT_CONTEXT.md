# PROJECT_CONTEXT — Dino-dots 2: La evolución inminente

Resumen corto para retomar el trabajo en otra conversación. La fuente de verdad es `docs/GDD.md`.

## Entorno
- Godot **4.7.2 estable** (no está en el PATH):
  - Editor: `C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe`
  - Consola (pruebas headless): `...\Godot_v4.7.2-stable_win64_console.exe`
- Pruebas: `godot_console --headless --path . -s res://tests/<prueba>.gd`
- **Exportar:** `godot_console --headless --path . --export-release "Windows" build/Dino-dots-2.exe` (`export_presets.cfg`; hace falta la plantilla de Windows de Godot 4.7.2). `build/` no se sube a Git y `tests/` no entra en el `.exe`: ningún script del juego puede depender de `res://tests/`. El icono lo pinta `tests/herramientas/pintar_icono.py`.
- **Producción (Coolify):** `docker-compose.yml` construye `despliegue/Dockerfile`: `servidor.mjs` (Node) entrega `despliegue/web` y guarda las partidas en PostgreSQL con la variable de entorno `DATABASE_URL` (nunca va en el código). El juego solo le habla desde el navegador: `EstadoJuego.guardar()` → `POST /api/partida`. Tablas en `despliegue/base_de_datos.sql`; `DinoEspecie.numero` es el id del dino y `EstadoJuego.ESCENARIOS`, el texto de la columna `escenario`. Tras cambiar el juego hay que volver a exportar: `godot_console --headless --path . --export-release "Web" despliegue/web/index.html`, y subir esa carpeta a Git.
- **Página web:** `despliegue/plantilla.html` (pantalla de carga; Godot la usa al exportar). Sus imágenes: `python tests/herramientas/pintar_carga.py` y `pintar_mozza.py`.
- Captura de pantalla (con ventana): `godot_console --path . -s res://tests/herramientas/captura.gd -- <escena.tscn> <salida.png> [cuadros]`
- `despliegue/web` no se copió de Dino-dots 1: se vuelve a exportar en el hito Exportar (hasta entonces el Dockerfile no construye).
- El logo del título lo pinta `logo()` de `tests/herramientas/generar_ui.py` ("DINO-DOTS 2"); el subtítulo "La evolución inminente" está en `titulo.gd`.
- Git: solo commits locales, sin push. Un commit por hito: "Hito N: ...".

## Estado actual
- Último hito completado: **3 · Dinos nuevos (datos)** ✅ (GDD 14). Antes, **0 · Proyecto**, **1 · Experiencia y niveles** y **2 · Evolución** ✅.
- El proyecto es una **copia de Dino-dots 1** (`C:\Users\ASUS\Documents\Juego Dino-dots`, commit `9b9654d`) con la versión Android integrada. Todo lo que se describe abajo viene de allí y funciona igual.
- **Todavía es contenido de Dino-dots 1** y se irá reemplazando en los hitos siguientes: los Niveles 0 a 5, la cinemática inicial, los finales, el postgame, los textos de la historia y los equipos de los líderes (sortean solo entre las 15 especies de Dino-dots 1: `Catalogo.especies_de_tipo(tipo, true)`). Sus pruebas (`prueba_nivel_*`, `prueba_postgame`, `prueba_inicio`) se mantienen mientras ese contenido exista.
- Lo nuevo de Dino-dots 2 está en los documentos del autor (raíz del repositorio) y en `docs/GDD.md`.

| Hito | Estado |
|---|---|
| 0 · Proyecto | ✅ (todas las pruebas heredadas; manual: F5 → título "DINO-DOTS 2") |
| 1 · Experiencia y niveles | ✅ (`tests/prueba_experiencia.gd`; capturas: `captura_experiencia.gd -- <carpeta>`) |
| 2 · Evolución | ✅ (`tests/prueba_evolucion.gd`; capturas: `captura_evolucion.gd -- <carpeta> [cancelar]`) |
| 3 · Dinos nuevos (datos) | ✅ (`tests/prueba_catalogo.gd` contra los documentos; `prueba_tabla_tipos.gd`) |
| 3b · Combate con los efectos nuevos | 🔴 siguiente (GDD 14) |

## Niveles y experiencia (GDD 6.1)
- `Niveles` (`scripts/datos/niveles.gd`): `factor(nivel)` = (nivel + 20) / 50, `stat_en_nivel(maxima, nivel)`, `exp_para_subir(nivel)` = 3 × n² (0 en el 30), `exp_por_vencer(vencido, nivel_ganador, de_entrenador)` y `parte_equipo(puntos)`. Las constantes están en `Balance` (`NIVEL_MINIMO` 5, `NIVEL_MAXIMO` 30, `EXP_POR_NIVEL`…).
- `DinoInstancia`: `nivel` y `experiencia` (puntos hacia el siguiente nivel). **`stats` es el reparto de nivel 30**; en el combate y en la interfaz se usan `stat_actual(stat)` y `ps_max()`, ya escaladas. `ps_max_total()` son los PS de nivel 30 (Embestida y ataques Normal). `ganar_experiencia(puntos) -> niveles subidos`, `subir_nivel()`, `exp_para_subir()` y `en_nivel_maximo()`. `DinoInstancia.crear(especie, stats)` sin nivel deja el dino a **nivel 30** (las pruebas de fórmula lo usan así); `EstadoJuego.crear_dino(id, nivel = 5)`.
- Daño: la fórmula de Dino-dots 1 × `Niveles.factor(nivel del atacante)` (`MotorCombate.calcular_dano_bruto`).
- `MotorCombate`: opción `salvaje` (sin el ×1.5). Al debilitar a cada rival reparte la experiencia (`_repartir_experiencia`): señales `experiencia_cambiada(indice, desde, hasta, maximo)` (un tramo de barra por nivel) y `nivel_subido(indice, nivel, ps, ps_max)`, y los mensajes "¡X ganó N puntos de experiencia!", "El resto del equipo también ganó experiencia." y "¡X subió al nivel N!". `experiencia_repartida[i]` es para las pruebas.
- Interfaz: `BarraExp` (`scripts/ui/barra_exp.gd`) bajo los PS del jugador (`CajaJugador/Experiencia`) y en la hoja de datos; "Nv5" en `CajaRival/Nivel`, `CajaJugador/Nivel`, la pantalla del equipo y la hoja. Sonidos `efectos/experiencia.wav` y `subir_nivel.wav` (`generar_sonidos.py --efectos experiencia subir_nivel`).
- Guardado: `VERSION_GUARDADO` = 3 (con `nivel`, `experiencia` y `evolucion_pendiente`); también lee la versión 1.

## Evolución (GDD 6.2)
- `DinoEspecie`: `evoluciona_a` (id de la especie siguiente) y `nivel_evolucion`; `evoluciona()`. Desde el hito 3 vienen de `aprendizaje.md` (25 evoluciones; T-Rey → T-Doom al 16…).
- `DinoInstancia`: `evolucion_pendiente` (se pone en `subir_nivel()` si `puede_evolucionar()`), `puede_evolucionar()` y `evolucionar(especie, stats)` (conserva nivel y experiencia; PS y PA de cada hueco en proporción; nunca deja debilitado a un dino con PS).
- `EstadoJuego.evolucionar(dino) -> bool`: busca la especie en `Catalogo` y sus stats en `stats_especies` (si faltan, las sortea y las guarda).
- `PantallaEvolucion` (`scripts/ui/pantalla_evolucion.gd`, CanvasLayer capa 13): `await evolucionar(dino, permite_cancelar = true) -> bool`. Textos por `Dialogo`. `cancelar` durante el cambio la detiene y borra la marca. `fase` ("inicio", "cambio", "final", "terminada") es para las pruebas.
- `PantallaCombate.evolucionar_pendientes(equipo, padre)` (estática): la llama `combatir()` al final, tras el fundido; solo los dinos con la marca y en pie.
- **Ámbar** (`Objetos.AMBAR`): solo fuera de combate (`Objetos.EN_COMBATE` es la lista de la mochila de combate; `MotorCombate.puede_usar_objeto()` rechaza los demás). En `MenuPausa`, la evolución se ve sin poder cancelarla y el Ámbar se gasta al terminar.
- `Sonido.efecto()` devuelve su `AudioStreamPlayer` (para cortarlo). Sonidos `efectos/evolucion.wav` (3,9 s) y `evolucion_fin.wav`.
- En los scripts `-s`, `PantallaEvolucion` y `PantallaCombate` se cargan con `load(...)`: usan autoloads.

## Dino-dots 2: archivos propios
- **Documentos del autor** (fuente de verdad del contenido): `historia.md`, `personajes.md`, `DiseñoDinos.md`, `Diseñoataques.md`, `tipos.md`, `objetos.md`, `aprendizaje.md` y `mundo.md`.
- **Arte de los dinos nuevos:** `arte/dinos/<id>.png` (55 sprites ya reducidos) y `arte/dinos_vista.png`. Se generan con `python herramientas/recortar_referencias.py "<carpeta Dinos>"` y `python herramientas/sprites_dinos.py` (GDD 8.4). `arte/` y `herramientas/` llevan `.gdignore`: Godot no los importa; los sprites entran en `assets/sprites/dinos/` en el hito 4.
- **Imágenes del autor:** `C:\Users\ASUS\Pictures\Imagenes Dino-dots\Imagenes evolucion` (fuera del repositorio): `Dinos/` (9 hojas con los nombres de sus dinos) y `Pj tundra/` (hojas de personajes de la tundra: jugador y jugadora, rival, Farmsworth, Harry, Rufina, Nevra, los Tizones, la gente de Velecium y de Colmillo Blanco). Los `.jpg` traen el fondo de cuadros pintado; se usan los `.png`.
- El guardado sigue en `user://save.json`, pero `user://` es otra carpeta porque el proyecto se llama "Dino-dots 2": no se mezcla con las partidas de Dino-dots 1.

## Android (integrado, GDD 12.3)
- Autoload `Movil` (`scripts/movil/movil.gd`), el último. **Solo se activa con la característica `mobile`** (`Movil.activo`); en PC y web no hace nada y el juego funciona como siempre.
- En el celular: el juego corre dentro de un SubViewport dibujado a un múltiplo entero de 240×160, con el fondo desenfocado a los lados y los controles táctiles (`ControlesTactiles`, `scripts/movil/controles_tactiles.gd`: cruceta, A, B, START, SELECT, L = velocidad ×2, R = transparencia). La escena principal en móvil es `scenes/movil/arranque.tscn` (`run/main_scene.mobile`).
- `Transicion` cambia de escena con `Movil.cambiar_escena(ruta)` y `Movil.escena_actual()`: **ningún otro script debe usar `get_tree().change_scene_to_file()` ni `current_scene` directamente**.
- Textos de ayuda con teclas: `Movil.tecla("Z")` y `Movil.ayuda("Z: seguir   Esc: saltar")` los cambian a A / B / START / Cruceta en el celular.
- Presets `Android` y `Android Emulador` en `export_presets.cfg`: paquete `com.juanes.dinodots2` (otra app distinta de Dino-dots 1), versión 0.1 (código 1), solo arm64 (y x86_64 en el emulador). La llave de firma está pendiente (GDD 15); el `compilar_apk.bat` de `Dino-APK` muestra cómo se pasa con variables de entorno.

## Configuración del proyecto
- GL Compatibility, viewport de 240×160, ventana de 960×640, stretch `viewport`, aspecto `keep`, escala `integer`, filtro Nearest y ajuste de 2D al píxel.
- Acciones: mover_arriba/abajo/izquierda/derecha (flechas, WASD, cruceta), aceptar (Z, Espacio, Enter, A), cancelar (X, Retroceso, B) y menu (Esc, Tab, Start).
- Capas físicas 2D: 1 Muros, 2 Jugador, 3 NPC, 4 Interactuables, 5 Salidas.

## Autoloads
- `Catalogo` (`scripts/autoload/catalogo.gd`): carga `data/especies` y `data/movimientos` con `ResourceLoader.list_directory`. API: `obtener_especie(id)`, `obtener_movimiento(id)`, `ids_especies()`, `especies_de_tipo(tipo)`, `movimiento_forcejeo()`.
- `EstadoJuego` (`scripts/autoload/estado_juego.gd`): personaje, nombre, monedas, mochila, equipo (`Array[DinoInstancia]`), `stats_especies`, `equipo_steller`, `equipo_rosendo`, `equipo_kelvin`, `equipo_sekita`, banderas (`bolsa_abierta`, `tutorial_hecho`, `steller_vencido`, `regalo_nivel_2`, `subordinado_vencido`, `rosendo_vencido`, `regalo_nivel_3`, `amigos_vencidos`, `kelvin_vencido`, `albeiro_cueva`, `final_bueno`, `final_malo`), escena, posición y dirección. API: `nueva_partida()`, `dar_dino_inicial()`, `crear_dino()`, `crear_equipo_steller()`, `crear_equipo_rosendo()`, `crear_equipo_subordinado()`, `crear_equipo_kelvin()`, `crear_equipo_sekita(bestia)`, `crear_equipo_de_tipos(tipos, excluidas)` (Alfi y Lucía), `agregar_dino(id) -> bool` (máximo `Balance.MAX_EQUIPO` = 5), `equipo_lleno()`, `intercambiar_dinos(a, b)`, `equipo_puede_luchar()`, `curar_equipo()`, `sumar_monedas()`/`restar_monedas()` (mínimo 0), `comprar()`, `quitar_objeto()`, `bandera()`/`poner_bandera()`, `guardar()`/`cargar()`/`existe_partida()`. Señales: `monedas_cambiadas` y `mochila_cambiada`. `ruta_guardado` se puede cambiar en las pruebas. `nueva_partida()` lee el guardado anterior para no repetir los equipos de los líderes (`MAX_REPETIDOS`) ni los regalos (`regalos_ofrecidos`, `regalos_anteriores`).
- `Transicion` (`scripts/autoload/transicion.gd`, capa 100): `await cambiar_escena(ruta, resumen)` (se cierra en un círculo sobre el jugador, o con un fundido si no hay; `resumen` se lee sobre la escena nueva), `a_negro()`, `desde_negro()`. `ocupada` es true durante el cambio.
- `Dialogo` (`scripts/autoload/dialogo.gd`, capa 20): `await decir(texto o [textos], quien)`, `await preguntar(texto, opciones, permite_cancelar, quien) -> int` (−1 = cancelado) y `await subtitulo(texto)` (texto centrado sobre la pantalla oscurecida). `activo` es true mientras está abierto.
- `Sonido` (`scripts/autoload/sonido.gd`): `escena(nombre)` (tabla `ESCENAS`), `musica(id)`, `ambiente(id)`, `grito(especie, herido)` (en cola: nunca se mezclan), `efecto(id)` y `suceso(id, segundos)`. Los volúmenes están en los canales de `default_bus_layout.tres` (Ambiente al 75 %; Musica baja sola con los gritos).
- Orden de los autoloads: Sonido → Catalogo → EstadoJuego → Transicion → Dialogo → Movil.
- `EstadoJuego.punto_entrada` (no se guarda): marcador por el que se entra al siguiente nivel.

## Datos (hito 3: los documentos del autor)
- **Los `.tres` salen de los documentos del autor**: `godot --headless --path . -s res://tests/herramientas/generar_datos_dd2.gd` los crea o actualiza leyendo `DiseñoDinos.md`, `Diseñoataques.md` y `aprendizaje.md` con `LectorDiseno` (`tests/herramientas/lector_diseno.gd`). Los efectos de los ataques nuevos están en `efectos()` del generador (el documento los cuenta en palabras). Las especies de Dino-dots 1 conservan número, nombre, color, sprite y `es_inicial`. **Si el autor cambia un documento, `prueba_catalogo.gd` falla hasta regenerar.**
- 55 especies (1–15 de Dino-dots 1, 16–55 nuevas en el orden de `DiseñoDinos.md`; 4 legendarios) y 119 ataques (118 del documento + Forcejeo). Dracobeast e Ictiorey no dicen su tipo en `DiseñoDinos.md`: conservan el de Dino-dots 1.
- `scripts/datos/movimiento.gd` (`Movimiento`): los 11 tipos (`TIPOS`, `TIPO_HIELO`, `TIPO_ELECTRICO` = "Eléctrico", `TIPO_DRAGON` = "Dragón"…), categorías, `emblema` (★) y los efectos, también los nuevos (`paralizar`, `congelar`, `envenenar`, `atrapar`, `aturdir`, `carga`, `critico_alto`, `ignora_defensa`, `siempre_ultimo`, `potencia_si` con `CONDICION_*`, `devolver_dano`, `manada`, `nunca_poco_eficaz`, `criticos_si_aturdido`), con su texto en `describir()`. **Los efectos nuevos aún no hacen nada en combate (hito 3b)**, salvo `aturdir`, que por ahora funciona como el retroceso.
- `scripts/datos/dino_especie.gd` (`DinoEspecie`): `STATS = [ps, atq, def, atqe, defe, vel]`, perfil alta/normal/baja, 4 movimientos, `tipo` + `tipo_secundario` (`tipos()`, `tiene_tipo()`, `texto_tipos()` = "Fuego/Hierro"), `es_inicial`, `es_legendario`, `color_principal`, evolución y `aprendizaje` (`[{nivel, movimiento}]`, solo los de su forma; aún no se usa en el juego, hito 3b).
- `scripts/datos/balance.gd` (`Balance`): TODAS las constantes de balance y economía.
- `scripts/datos/generador_stats.gd` (`GeneradorStats`): `generar(especie, rng)`, `generar_todas()`, `es_valido()`, `cumple_perfil()` y `ps_maximos()` (= PS + 30).
- `scripts/datos/dino_instancia.gd` (`DinoInstancia`): especie, nivel, stats, `ps_actual` y `pa_actuales`, con `a_diccionario()` y `desde_diccionario()`.
- `scripts/datos/objetos.gd` (`Objetos`): `POCION` y `SUPERPOCION` (nombre y cura).
- Ids en snake_case sin tildes ni eñes (`t_rey`, `golpe_otonal`, `puno_colosal`): `LectorDiseno.id_de(nombre)`.
- `despliegue/base_de_datos.sql`: los 55 dinos, con la columna nueva `tipo_secundario`.

## Combate (scripts/combate/)
- `tabla_tipos.gd` (`TablaTipos`): la tabla de `tipos.md` (×2 / ×½ / ×0). `efectividad(tipo_ataque, tipo)` y `efectividad_contra(tipo_ataque, tipos)` (multiplica los dos tipos: ×4, ×¼, ×0), `no_afecta()`, `es_inmune(tipos, efecto)` (Fuego/quemar, Hielo/congelar, Hierro/envenenar), `ataque_efectivo()` y `defensa_efectiva()` para los 11 tipos (Diseñoataques.md, con etapas). El motor dice "No afecta a X…" y no hace daño con ×0.
- 🟡 Hasta el hito 4, un ataque sin animación usa una de Dino-dots 1 según su categoría (`AnimacionAtaque.PROVISIONAL`), un dino sin grito no suena y uno sin sprite se ve como una caja de su `color_principal`.
- `luchador.gd` (`Luchador`): DinoInstancia + etapas, `quemadura_turnos`, `debe_recargar`, `retrocedio`, `bloqueado` (no consecutivo) y `etiqueta` ("T-REY" / "TRICE rival").
- `ia_rival.gd` (`IaRival`): `elegir(modo, propio, oponente, disponibles, rng)`, con los modos `suave`, `entrenador` (50 % el mejor), `lider` (70 %) y `azar`. Los rivales nunca cambian de dino.
- `motor_combate.gd` (`MotorCombate`, RefCounted): `MotorCombate.new(equipo_jugador, rivales, opciones, rng)` (los dos son `Array[DinoInstancia]`), con las opciones `modo_ia`, `nombre_entrenador`, `textos_entre_dinos` (`{n: [textos]}`: lo que dice el entrenador después de que cae su dino n, desde 0) y `criticos` (true por defecto; las pruebas de daño exacto lo apagan). Ya no se puede huir. Después `iniciar()` y `elegir_accion({"tipo":"movimiento","indice":i} | {"tipo":"objeto","id":&"pocion","indice":dino} | {"tipo":"cambio","indice":dino})`. Un cambio no válido se ignora sin gastar el turno. El cambio y los objetos van primero. Corrige la acción solo si toca recargar o usar Forcejeo. Estado `CAMBIO_OBLIGADO` cuando cae el dino del jugador y le quedan otros: `esperando_cambio_obligado()` y `elegir_cambio_obligado(i)`. `equipo`, `indice_activo` y `jugador` (el activo). Señales: `mensaje`, `ps_cambiado`, `golpe_recibido`, `movimiento_usado`, `estado_cambiado`, `etapa_cambiada`, `dino_debilitado`, `rival_enviado`, `jugador_retirado`, `jugador_enviado`, `entrenador_habla(textos)`, `objeto_usado` y `combate_terminado(Resultado)`. Consultas: `movimientos_disponibles()`, `movimiento_seleccionable()`, `debe_usar_forcejeo()`, `jugador_debe_recargar()`, `puede_usar_objeto(id, indice)`, `puede_cambiar_a(i)`, `dinos_para_cambio()`, `estado_equipo_jugador()`/`estado_equipo_rival()` y `ha_terminado()`.
- Al cambiar de dino, el que sale pierde la recarga y el bloqueo; las etapas (hasta acabar el combate) y la quemadura se quedan con él.
- Golpe crítico (diseño del autor): 7.8 % por golpe que hace daño (`Balance.PROB_CRITICO`), ×1.5 (`MULTIPLICADOR_CRITICO`) y el mensaje "¡Un golpe crítico!" justo después del golpe. No aplica a curas, quemadura, retroceso ni al golpe propio.
- OJO: si una lambda conectada a una señal del motor captura el propio motor, se forma un ciclo de referencias y se pierde memoria.

## Interfaz (scripts/ui/)
- `caja_texto.gd` (`CajaTexto`, Panel): `await mostrar(texto, ancho, auto, esperar_final, quien)` escribe letra por letra en páginas de 2 líneas (con `quien`, cada página empieza por "Nombre:" en color), `fijar(texto)` lo muestra sin esperar y `limpiar()` lo borra. `esperando` es true mientras espera `aceptar` (las pruebas pulsan solo entonces).
- `menu_opciones.gd` (`MenuOpciones`, Control): `configurar(opciones, columnas, habilitadas)` y `await elegir()`, que devuelve el índice o −1. Ignora la entrada en el cuadro en que se activa, para que el `aceptar` que cerró un texto no elija nada. `cancelar()` lo cierra desde fuera.
- `menu_pausa.gd` (`MenuPausa`, CanvasLayer capa 15, `scenes/ui/menu_pausa.tscn`): `await abrir()`. DINOS (pantalla del equipo con DATOS / MOVER / VOLVER), MOCHILA (el objeto se usa eligiendo el dino y, con la Hierba Med., el ataque), TIPOS (tabla), GUARDAR, SALIR y CERRAR. `pantalla_equipo` mientras está abierta.
- `pantalla_equipo.gd` (`PantallaEquipo`, Panel 240×160): `configurar(dinos, activo)`, `await elegir(texto, permite_cancelar) -> int`, `await elegir_opcion(opciones) -> int` (submenú), `await elegir_ataque(i) -> int`, `await avisar(texto)`, `esperando_aviso()` y `await ver_datos(i)`. Filas con nombre, tipo, LUCHANDO/DEBILITADO y barra de PS. La usan el combate y el menú de pausa.
- `hoja_dino.gd` (`HojaDino`, Panel): carta a la derecha; nombre, tipo, PS, ataques y stats a la izquierda. `aceptar` en un ataque muestra lo que hace (`Movimiento.describir()`). `mostrar(dino)`, señal `cerrada`, `HojaDino.insignia()`.
- `panel_tipos.gd` (`PanelTipos`, Panel): tabla de tipos (fuerte y débil). `resaltar(tipo)`. La usan el Nivel 0 y el menú de pausa.
- `puntos_equipo.gd` (`PuntosEquipo`): un punto por dino (lleno = puede luchar). `fijar(estados)`.
- `carta_dino.gd` (`CartaDino`, Control 72×100): `mostrar(especie)`, `seleccionada` y `apagada`. `CartaDino.color_de_tipo(tipo)`. Fuera del combate, los dinos se ven así.
- `elegir_inicial.gd` (`ElegirInicial`, CanvasLayer capa 12, `scenes/ui/elegir_inicial.tscn`): `await elegir([ids]) -> StringName`, con las cartas, el texto del tipo y la confirmación SÍ/NO. `ElegirInicial.descripcion_tipo(tipo)`.
- `tienda.gd` (`Tienda`, CanvasLayer capa 12, `scenes/ui/tienda.tscn`): `await abrir([{"id": Objetos.POCION, "precio": 50}])`. Lista con precios, monedas, "Tienes: N", cantidad (arriba/abajo ±1 con vuelta, izquierda/derecha ±10, hasta lo que alcance) y confirmación SÍ/NO. La cantidad se lee en `_process`.
- `barra_ps.gd` (`BarraPS`): `fijar()` y `await animar_a()`. Emite la señal `valor_mostrado`.
- La entrada se lee con `Input.is_action_just_pressed` dentro de corrutinas y de `_process`.
- `scenes/combate/pantalla_combate.tscn` (`PantallaCombate`, CanvasLayer): `await pantalla.combatir(equipo, rivales, opciones)` devuelve `MotorCombate.Resultado`. Acciones LUCHAR / DINOS / MOCHILA (el menú recuerda la última). Opciones extra: `mensajes_primer_turno`, `premios_victoria` (String, `{"monedas":n}` o `{"objeto":id}`), `monedas_derrota`, `quien` (nombre que se ve cuando habla el entrenador), `textos_derrota` (lo que dice el entrenador si el jugador pierde) y `retrato_entrenador` (Texture2D: entra cuando el entrenador habla entre dinos y al ganar). Descuenta los objetos de `EstadoJuego` al usarlos. El fondo es `assets/sprites/ui/combate_<escena>.png` (tabla `FONDOS` de `generar_ui.py`) o, si no existe, `combate_fondo.png`. Los eventos del motor se encolan y se reproducen después; por eso "enviado" lleva los PS del momento en que salió el dino.
- `scripts/combate/sprite_dino.gd` (`SpriteDino`): dibuja `sprite_frente` a tamaño real (52 a 92 px), apoyado abajo. Con `de_espaldas`, usa `sprite_espalda` o el frente reflejado. Sin imagen, dibuja la caja de color.

## Sonido
- Todo se sintetiza con Python (numpy y scipy), sin grabaciones: `python tests/herramientas/generar_musica.py [canción]` (partituras en texto) y `generar_sonidos.py [ataque…]` (gritos, efectos y ambiente). `chip.py` tiene los instrumentos. Salida: WAV de 8 bits en `assets/audio/`; los bucles llevan su marca dentro del archivo.
- Una especie nueva necesita `assets/audio/gritos/<id>.wav`. Los dibujos en pequeño (Continuar, equipo, curación) son `DinoFino`: el mismo sprite, reducido.
- Para ejecutar capturas sin que suenen: `--audio-driver Dummy`.

## Pruebas
- `tests/prueba_sonido.gd`: existen todos los sonidos que pide el código, los bucles se repiten, los gritos esperan su turno y suenan en orden en un combate.
- Pruebas de interfaz: simula teclas con `Input.parse_input_event(InputEventAction)`, NO con `Input.action_press()`, porque desde una corrutina la pulsación puede no verse. No pongas tipos de clases que usan autoloads (p. ej. `PantallaCombate`) en scripts `-s`: usa `Node`.
- En Windows, `timeout` de Git Bash no mata el Godot hijo. Las pruebas largas deben limitarse a sí mismas (MAX_SEGUNDOS).
- **Animación de cada ataque:** `scripts/combate/animacion_ataque.gd` (`AnimacionAtaque`), con un método por ataque (`_<id>`) armado con piezas de `assets/sprites/ui/ataques/` (`python tests/herramientas/pintar_ataques.py`). Suena `efectos/ataque_<id>.wav` (`ATAQUES` en `generar_sonidos.py`). **Un ataque nuevo necesita su método y su sonido** (lo comprueba `prueba_sonido.gd`). Para verlos en tiras: `godot_console --audio-driver Dummy --path . -s res://tests/herramientas/captura_ataques.gd -- <carpeta> [ataque…]`.
- Capturas de combate: `godot_console --path . -s res://tests/herramientas/captura_combate.gd -- <carpeta>`.
- Todas: `bash tests/ejecutar_pruebas.sh [filtro]` (importa y ejecuta `tests/prueba_*.gd`; falla si hay errores o advertencias).
- En los scripts `-s`, los autoloads NO existen como identificadores globales al compilar: usa `autoload("Nombre")` de `PruebaBase`.
- `tests/prueba_base.gd` (`PruebaBase`): base con `comprobar()`. Sale con código 1 si algo falla.
- `tests/prueba_catalogo.gd`: compara los 119 ataques y las 55 especies con `DiseñoDinos.md`, `Diseñoataques.md` y `aprendizaje.md` (valores, efectos frente al texto, columna "Lo usan", evoluciones y reglas de los ataques extra) y con la base de datos.
- `tests/prueba_generador_stats.gd`: 1000 generaciones por especie (suma, mínimo y perfil).
- `tests/prueba_guardado.gd`: guardar, instancia nueva, cargar y comparar; equipo de 5 (límite, orden e intercambio); monedas ≥ 0; guardado dañado.
- `tests/prueba_tabla_tipos.gd`: la tabla de `tipos.md` celda por celda, tipos combinados, ×0, inmunidades, estadísticas de los 11 tipos y etapas.
- `tests/prueba_sonido.gd`: 🟡 hasta el hito 4 solo exige gritos, sonidos y animaciones de las especies y ataques de Dino-dots 1.
- `tests/prueba_combate.gd`: fórmula, golpe único, quemadura, retroceso, recarga, no consecutivo, robo de vida, multigolpe, Forcejeo, golpe propio de Cuello hoja, objetos sobre cualquier dino del equipo, cambio voluntario y obligado, textos entre dinos, etapas, cambio de rival, curación y 100 combates simulados con equipos de 1 a 3 dinos.
- `tests/prueba_mapa.gd`: Nivel 0 con teclas simuladas: giro, choques, 220 pulsaciones al azar sin quedar entre casillas ni pisar obstáculos, esqueleto, salida norte (cerrada; luego ida y vuelta al Nivel 1), menú de pausa y posición guardada.
- `tests/prueba_nivel_1.gd`: Nivel 1 con teclas simuladas: distribución (tiendas de pieles junto a Arthur y Josefina, no junto a Steller), tienda (cantidad, NO, cancelar, sin monedas), curar, perder contra Steller (−15, curado, junto a Josefina), ganar (+100, Superpoción, Steller se aparta), salida al Nivel 2, guardar y cargar.
- Ayudantes de las pruebas de interfaz: espera 2 cuadros tras activarse un menú antes de pulsar (ignoran su cuadro de activación) y, en una pregunta, pulsa `aceptar` solo cuando la página está completa; si no, la pulsación puede elegir la primera opción.
- Capturas del mapa: `godot_console --path . -s res://tests/herramientas/captura_mapa.gd -- <carpeta>`. Del evento del Nivel 0: `captura_nivel_0.gd -- <carpeta>`. Del Nivel 1 (Arthur, tienda, Josefina, Steller): `captura_nivel_1.gd -- <carpeta>`.
- `tests/base_prueba_nivel.gd` (`PruebaNivel`): teclas, diálogos y combates para las pruebas de los niveles con Josefina. La usan `prueba_nivel_1.gd`, `prueba_nivel_2.gd` y `prueba_nivel_3.gd` (cada nivel de la entrada a la salida). Capturas: `captura_nivel_2.gd`, `captura_nivel_3.gd` y `captura_nivel_5.gd -- <carpeta>` (cueva y cima).
- `tests/prueba_nivel_0.gd`: el Nivel 0 de inicio a fin con los 3 iniciales (cartas, NO en la confirmación, tutorial hasta ganar, monedas, banderas, salida abierta). Variables de entorno: `SOLO_INICIAL=t_rey` y `DEPURAR_PRUEBA=1`.
- `tests/prueba_pantalla_combate.gd`: combates completos en la interfaz con teclas al azar (tutorial, líder y 3 contra 3); cambio por teclado (avisos, cancelar, poción a un dino del banco), cambio obligado y entrenador que habla entre dinos; premios, castigos y objetos.
- `tests/prueba_menu_equipo.gd`: menú de pausa → DINOS (DATOS, MOVER) y MOCHILA (elegir el dino).
- `tests/prueba_inicio.gd`: título → cinemática (avanzar y saltar) → personaje y nombre → Nivel 0, con teclas simuladas. Capturas: `captura_inicio.gd -- <carpeta>`.
- Capturas de la hoja de datos, la tabla de tipos y la Hierba Med.: `captura_datos.gd -- <carpeta>`.
- Capturas del equipo (3 contra 3 con Steller): `captura_equipo.gd -- <carpeta>`.

## Escenas principales
- `scenes/ui/titulo.tscn`: escena principal (F5). Nueva partida → cinemática → elegir personaje → Nivel 0; Continuar (lista con la última partida, `EstadoJuego.partida_guardada()`, con los dinos en `DinoFino`: el sprite completo en pequeño, a la resolución de la ventana; y después `ultima_visita()` sobre el nivel), Probar combate (→ `tests/escenas/prueba_pantalla_combate.tscn`) y Salir. Guía de teclas que se iluminan.
- `scenes/cinematicas/intro.tscn` (`scripts/cinematicas/intro.gd`): 6 escenas animadas con subtítulos en la franja negra. El guion está en `EscenaIntro` (qué pasa y cuándo), las piezas en `EscenaViva` (capas, gente, efectos; también la usan los finales) y los dinos son `DinoVivo` (un solo sprite que respira, camina y se agacha con un shader). Paisajes: `python tests/herramientas/pintar_cinematica.py`.
- `scenes/cinematicas/final.tscn` (`scripts/cinematicas/final.gd`, `CinematicaFinal`): los 5 finales (`tipo`: BUENO, MALO, POSTGAME, RENACER, RUINA) según las banderas; `aceptar` acorta las esperas. Al terminar guarda en `escena_actual` por dónde sigue "Continuar" y vuelve al título. Fondos: `python tests/herramientas/pintar_finales.py`. Capturas: `captura_finales.gd -- <carpeta> [dinos…]`.
- Los finales con paisaje son `PanoramaFinal` (un sitio para cada dino, sin taparse). El final malo empieza con `CaidaMundo` (3 escenas con los paisajes de la cinemática inicial). Paisajes: `pintar_finales.py`.
- `scripts/cinematicas/cinematica.gd` (`Cinematica`): base de los finales y del inicio del postgame (fondo, objetos, personajes, letreros y tiempo).
- `scenes/cinematicas/postgame.tscn`: inicio del postgame. Final bueno: nota de Arctodus → Nivel 3. Final malo: la contraparte toma el equipo → Nivel 4. Postgame ganado: frase y `final.tscn`.
- `scenes/niveles/nivel_5_postgame.tscn` (`scripts/niveles/nivel_5_postgame.gd`, extiende `nivel_5_cima.gd`): la cima en el postgame, con las dos rutas. En `generar_niveles.gd` es una `copia` de Nivel5Cima. Los Niveles 3 y 4 cambian solos según `final_bueno` / `final_malo`.
- Después del final malo se juega con la contraparte: usa `EstadoJuego.personaje_visible()` y `nombre_visible()` para lo que se ve; `personaje` y `nombre_jugador` siguen siendo los del jugador.
- Capturas del postgame: `captura_postgame.gd -- <carpeta> <buena|mala> [gana|pierde]`.
- `scenes/ui/elegir_personaje.tscn` (`scripts/ui/elegir_personaje.gd`): Hombre/Mujer y nombre con `TecladoNombre` (`scripts/ui/teclado_nombre.gd`, `await escribir(inicial, textura) -> String`, "" = volver). Llama a `EstadoJuego.nueva_partida()`.
- Los niveles los genera `tests/herramientas/generar_niveles.gd` (TileSet y las dos escenas) a partir de mapas en texto de **15×10 casillas** (una pantalla fija). Volver a ejecutarlo sobrescribe las escenas.
- `scenes/niveles/nivel_0_prado.tscn` (script `scripts/niveles/nivel_0_prado.gd`, extiende `Nivel`): inicio en (7,8), esqueleto en (8,5)-(9,5) y salida norte en (7,0), cerrada hasta ganar el tutorial; lleva al Nivel 1 (punto `Sur`). Evento: bolsa → `ElegirInicial` → combate tutorial (IA suave, sin huir, sin perder monedas, se repite al perder) → subtítulo. `resultados_tutorial` guarda los resultados para las pruebas.
- `scenes/niveles/nivel_1_guanaco.tscn` (script `scripts/niveles/nivel_1_guanaco.gd`): entrada sur (7,8), salida sur (7,9) al Nivel 0 (punto `Norte`), Arthur (4,4) y Josefina (10,4) junto a sus tiendas de pieles, Steller (7,1) tapando la salida norte (7,0), que lleva al Nivel 2, cartel (8,1) y fogata. Al ganar, Steller camina a (6,1), un hueco cerrado por el cráneo y el arbusto, y se guarda `steller_vencido`. Al perder: negro, −15 monedas (lo hace la pantalla de combate), equipo curado y el jugador en el punto `JuntoJosefina` (10,5). `resultados_steller` guarda los resultados para las pruebas.
- `scripts/niveles/nivel_tribu.gd` (`NivelTribu`, extiende `Nivel`): base de los niveles con Josefina. Curar, `await _combatir(rivales, opciones)`, `_reaparecer_junto_a_josefina()` al perder y `_regalar_dino(excluidas, bandera)` para los regalos de la contraparte. La usan los Niveles 1, 2 y 3.
- `scenes/niveles/nivel_2_tesos.tscn` (script `scripts/niveles/nivel_2_tesos.gd`): entrada sur (7,8), salida sur al Nivel 1 (punto `Norte`), salida norte de 5 casillas (5..9,0) al Nivel 3. Contraparte al entrar (`en_escena`), Rosendo (7,2), `Subordinado1..5` en (5..9,1). `resultados_subordinado` y `resultados_rosendo` son para las pruebas.
- `scenes/niveles/nivel_3_ladera.tscn` (script `scripts/niveles/nivel_3_ladera.gd`): contraparte (7,5), Lucía (6,3), Alfi (7,3), Kelvin (7,2), Dracobeast (8..9,2) y el nodo `Fuego` (llamas `Llama` y un muro en (5..9,1)), que desaparecen al vencer a Kelvin. Salida norte (7,0) al Nivel 4. `rng` decide la piedra (las pruebas fijan su semilla).
- `scenes/niveles/nivel_4_cueva.tscn` (`scripts/niveles/nivel_4_cueva.gd`): sin combates. Albeiro (7,1) habla y se aparta; la salida norte pregunta antes de ir a la cima.
- `scenes/niveles/nivel_5_cima.tscn` (`scripts/niveles/nivel_5_cima.gd`): escena automática con Sekita (`_escena_final`): elegir bestia y combate final. `_terminar()` guarda el desenlace (bandera y `escena_actual` = el final) y va a la cinemática. `resultados_sekita` es para las pruebas.
- Los niveles con lava (letra `L`) tienen el fondo con huecos transparentes y detrás el nodo `Lava` (animado con `Llama`, 8 cuadros de `efectos/lava_<escena>.png`). Los Niveles 4 y 5 usan los píxeles de las imágenes retocadas del autor (`RETOQUES` en `importar_arte_mapas.py`).
- `Nivel._combatir()` y `Nivel._caminar()` están en la base: los puede usar cualquier nivel.
- OJO: no borres un NPC a mitad de su propia conversación (`accion`): la corrutina se corta y el jugador queda bloqueado. Escóndelo y bórralo al final.

## Mapa (scripts/niveles/ y scripts/entidades/)
- `nivel.gd` (`Nivel`): estructura `Suelo` y `Obstaculos` (TileMapLayer), `Entidades` (y_sort, con `Jugador`), `Puntos` (Marker2D con meta `direccion`) y `Salidas`. Coloca al jugador, ajusta la cámara y atiende interacciones, salidas y el menú de pausa. Guarda la casilla en `EstadoJuego` tras cada paso.
- `jugador.gd` (`Jugador`, CharacterBody2D capa 2, `scenes/entidades/jugador.tscn`): casillas de 16 px, Tween de 0.2 s, `colocar(casilla, dir)`, `casilla_libre()`, `await paso_forzado(dir)` (para escenas) y `bloqueado`. Señales: `paso_terminado`, `interaccion_pedida`, `salida_pisada` y `menu_pedido`. Sprite según `EstadoJuego.personaje`.
- `interactuable.gd` (`Interactuable`, StaticBody2D capa 4): `textos` o `accion` (corrutina que recibe al jugador).
- `npc.gd` (`Npc`, extiende `Interactuable` en la capa 3, `scenes/entidades/npc.tscn`): `textura` (hoja de 3×4 cuadros como la del jugador), `direccion`, `colocar()`, `mirar()` y `await caminar(dir)`. Al hablarle se gira hacia el jugador. Para que hable, usa `await npc.decir(...)` y `await npc.preguntar(...)`, NO `Dialogo`: muestran su `nombre` y, la primera vez, dicen su `presentacion` (bandera `presentado_<nombre>`).
- El jugador ignora `aceptar` y `menu` en el primer cuadro de física tras un texto, un menú o una transición: si la pantalla va más rápido que la física (144 Hz), la tecla que cerró el texto volvía a hablar con el NPC.
- `salida.gd` (`Salida`, Area2D capa 5): `destino`, `punto_destino`, `activa` y `mensaje_bloqueada`. Si no está activa, muestra el mensaje y el jugador retrocede.
- **Cómo se ve un nivel:** nodo `Fondo` con `assets/sprites/mapas/<escena>.png` (240×160). Las capas `Suelo` y `Obstaculos` están ocultas y solo ponen las colisiones (TileSet `assets/sprites/tiles/prado.tres`, colores planos). Para cambiar un mapa o crear un nivel: editar `NIVELES` en `generar_niveles.gd` → `python tests/herramientas/pintar_mapas.py` → `godot --headless --path . --import` → ejecutar `generar_niveles.gd`.
- **Arte del autor** (`C:\Users\ASUS\Pictures\Imagenes Dino-dots`, fuera del repositorio; allí también hay imágenes de Pokémon: NO usarlas). Son pixel art ampliado: `tests/herramientas/referencias.py` encuentra la cuadrícula y devuelve los píxeles originales. Siempre se usan esos píxeles, nunca una copia redibujada. Los tres importadores reciben la carpeta como argumento:
  - `importar_arte_gemini.py`: dinos de combate (52 a 92 px) y retratos de cuerpo entero (`assets/sprites/personajes/retratos/`, también los de los NPC de los Niveles 2 a 5).
  - `importar_personajes.py`: hojas del mapa (3 cuadros × 4 direcciones, celdas de 24×32; Arthur 32×32).
  - `importar_arte_mapas.py`: fondos de los Niveles 0 y 1, objetos del mapa, efectos (`mapas/efectos/`: llama, piedra y Dracobeast pequeño) y fondo del título.
- `generar_sprites_mapa.py` solo crea el atlas de colisiones y `pintar_mapas.py` compone los niveles sin imagen de referencia con los píxeles de las otras (`AMBIENTES`: árido en el Nivel 2, volcánico en el 3, cueva en el 4 y cima en el 5). Cada ambiente separa bien suelo, camino, muros y objetos: el autor pidió colores fáciles de distinguir.

## Interfaz
- Fuente pixel original `assets/fuentes/dino_pixel.fnt` (11 px de alto, línea de 13 px). Se regenera con `python tests/herramientas/generar_fuente_pixel.py`.
- Tema global `assets/tema_dino.tres` (`gui/theme/custom`): fuente DinoPixel de 11 px y texto color `#2B1D12`. Los `Panel` usan el marco de piedra; variaciones (`theme_type_variation`): `Marco` (madera con esquinas, sobresale 3 px), `Tecla` y `Fila` (borde fino). Marcos, logo y fondo de combate: `python tests/herramientas/generar_ui.py`.

## Decisiones
Ver GDD sección 15 (subsección "Decisiones tomadas durante la implementación").
