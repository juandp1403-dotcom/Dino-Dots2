# GUIA_ARTE_2D — Dino-Dots 2 (estilo GBA, Rojo Fuego)

Medidas y flujo reales del repo. Si algo aquí no coincide con el código, manda el código y se corrige esta guía.

## 1. Pantalla y nitidez
- **Viewport** `240×160`, `stretch/mode = "viewport"`, `scale_mode = "integer"`.
- **Filtro** `Nearest` en todo; sin escalas fraccionarias; posiciones en reposo con `.round()`.
- **Casilla** `16×16` (`Jugador.TAM_CASILLA`).

## 2. Mapas (la medida que manda)
| Tipo | Tamaño | Casillas | Nota |
|---|---|---|---|
| Normal (pueblo, ruta, interior) | `480×320` | 30×20 | el estándar; toda la tundra va así |
| Exterior grande (opcional) | `720×480` | 45×30 | anotarlo en `TAMANOS` de `mapas_dd2.py` |
| Más grande | — | — | no: se parte en varios mapas unidos por salidas (glaciar_1/2/3) |

- **Proporción como Dino-dots 1**: el personaje mide unas 2 casillas; un pino, unas 3; las puertas son más altas que él. Si algo se ve pequeño junto al jugador, se agranda el mapa, nunca se encoge el personaje.
- **La cámara sigue al jugador** y se limita al mapa (`suelo.get_used_rect()`); un mapa de 480×320 son 2×2 pantallas.
- **Arte**: lo dibuja Gemini (3:2, p. ej. 1536×1024, vista cenital 3/4, sin personajes ni texto) y `tests/herramientas/mapas_dd2.py` lo reduce por votación + paleta de 96 colores. **No se pintan fondos con código.**
  - Entrada: `~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Mapas <zona>/<nombre>.png`.
  - Salida: `assets/sprites/mapas/<nombre>.png`.
  - `--vista <carpeta>` deja `<nombre>_cuadricula.png` (×2 con casillas numeradas) para escribir colisiones.
- **Para un mapa de 720×480**, el dibujo debe traer más lugares a la misma escala, no los mismos lugares más grandes. Una sola imagen de Gemini; nada de piezas que se cosen.
- **Colisiones y escena**: se escriben a mano en `tests/herramientas/generar_niveles.gd` (filas de 30 o 45 caracteres):
  - `M` bloqueado, `.` caminable, `w` hierba alta (capa oculta `HierbaAlta`, encuentros salvajes).
  - `puntos`, `salidas` (destino + punto), `npcs` `{Nodo: [casilla, "hoja", dirección, "nombre"]}`.
  - Se genera con `-s res://tests/herramientas/generar_niveles.gd -- <Nivel> ...` (solo los nombrados).
- **Capas de la escena**: `Fondo` (la imagen) → `Suelo`/`Obstaculos`/`HierbaAlta` (ocultas) → `Entidades` (`y_sort`) → `PrimerPlano` opcional (`z_index 6`; se vuelve translúcido cuando el jugador pasa debajo).

## 3. Personajes del mapa
- **Hoja** `72×128`: 3 columnas (quieto, paso A, paso B) × 4 filas (abajo, arriba, izquierda, derecha); celda `24×32`. Las hojas de 96×128 o celdas de 32×32 ya no se usan.
- **Fuente**: Gemini a `864×1152` (3×4, fondo magenta `#FF00FF`) en `.../Pj tundra/caminar/<nombre>_caminar.png`.
- **Reducción**: `python tests/herramientas/hojas_jugador_dd2.py --tundra [--vista carpeta]`. En el dict `TUNDRA` va el alto de la figura de frente en px: adultos 27-31, niños 22-24. Pies en la última fila de la celda.
- **Poses (opcional)**: hoja aparte 4×2 (`textura_poses`) con `Npc.Pose` (sentado, arrodillado, caído, celebrando, trabajando ×2, sorpresa, herramienta).

## 4. Retratos y combate
- **Retrato de combate**: unos `88 px` de alto (niños 72), en `assets/sprites/personajes/retratos/<hoja>.png`.
  - Se hace con `python tests/herramientas/retratos_dd2.py --tundra`, desde el diseño aprobado (`NUEVOS_TUNDRA`) o la referencia (`NPC_TUNDRA`).
  - Lo usa `NivelDD2.luchar_entrenador` con el nombre de la hoja del NPC.
- **Retrato de diálogo**: no va por defecto. El marco es de 48×48 y los de combate no caben; solo se pone a mano en `Npc.retrato` si existe uno hecho a esa medida.
- **Fondo de combate**: `240×160`, `assets/sprites/ui/combate_<escenario>.png`, desde `Mapas <zona>/combate_<escenario>.png` con `mapas_dd2.py`. Las plataformas van pintadas en:
  - la del rival, centro `(186,72)`, radios `(46,10)`;
  - la del jugador, centro `(58,109)`, radios `(52,11)`.
  El escenario lo elige `_escenario_combate()` del nivel.

## 5. Estética
- **Luz** arriba a la izquierda. **Materiales**: piel, hueso, piedra, fibra, madera; nada metálico moderno.
- **Contorno** de color: un tono oscuro del propio color, no negro puro (lo hacen las herramientas).
- **UI**: marcos `NinePatchRect` de madera/hueso (`ui/marco*.png`).
- **Texto**: pergamino `#FBF3E0`, madera `#3A2414`, `fuente.png` con sombra de 1 px.

## 6. Vida en el mapa (código, no imágenes)
| Herramienta | Uso |
|---|---|
| `AtmosferaNivel` | `configurar(Bioma.TUNDRA, Rect2(0,0,480,320))` da nubes en multiply, partículas y tinte. `agregar_luz_fuego(pos, radio)` pone el parpadeo de hogueras. Biomas: `PRADO, VOLCAN, CUEVA, TUNDRA, BOSQUE, RIO, CIMA`. |
| Emotes | `npc.mostrar_emote(&"!")` / `jugador.mostrar_emote(...)` con `!`, `?`, `...`, `sudor`, `corazon`, `enojo`. |
| Cámara | `jugador.mover_camara_a(pos_mundo, s)` y luego `jugador.devolver_camara(s)` para mostrar algo lejos. |
| Coreografía | `await en_paralelo([func(): ..., func(): ...])` mueve varios a la vez; `npc.seguir_ruta(pasos, correr)`, `npc.saltar()`. |
| Ambiente | `npc.bucle_accion([4, 5], 0.4)` repite poses (necesita `textura_poses`). |
| Hierba alta | `NivelDD2` levanta un soplo de nieve al pisar `w` y saca el 10 % de encuentros (`Salvajes.tabla`). |
| Música | Cada nivel nuevo define `_zona()` (o llama `Sonido.zona()`). |

## 7. Reglas de trabajo
1. **Arte nuevo**: Gemini → herramienta de reducción → revisar a ×3 → recién entonces al juego. Nunca dibujos por código para mapas, personajes ni fondos.
2. **Cada mapa nuevo**: revisar colisiones sobre la cuadrícula, generar la escena, y comprobar en el juego que el personaje cabe por puertas y caminos.
3. **Ediciones** quirúrgicas: solo los bloques que cambian.
