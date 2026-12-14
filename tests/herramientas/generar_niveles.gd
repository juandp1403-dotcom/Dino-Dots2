extends SceneTree
## Herramienta: genera el TileSet del prado y las escenas de los niveles a partir de sus
## mapas en texto.
## Uso (desde la raíz):  godot --headless --path . -s res://tests/herramientas/generar_niveles.gd [-- Nombre ...]
## Con nombres después de `--`, solo genera esos niveles (p. ej. `-- Velecium Deshielo`).
## OJO: sobrescribe assets/sprites/tiles/prado.tres y las escenas de scenes/niveles/
## (los cambios hechos a mano en el editor se pierden). Ejecutar antes:
##   python tests/herramientas/pintar_mapas.py   (pinta el fondo de cada nivel desde estos mapas)
##   godot --headless --import
## Las casillas solo ponen las colisiones: en el juego se ve el fondo pintado.

const RUTA_ATLAS: String = "res://assets/sprites/tiles/prado.png"
const RUTA_TILESET: String = "res://assets/sprites/tiles/prado.tres"
const RUTA_NIVEL_0: String = "res://scenes/niveles/nivel_0_prado.tscn"
const RUTA_NIVEL_1: String = "res://scenes/niveles/nivel_1_guanaco.tscn"
const RUTA_NIVEL_2: String = "res://scenes/niveles/nivel_2_tesos.tscn"
const RUTA_NIVEL_3: String = "res://scenes/niveles/nivel_3_ladera.tscn"
const RUTA_NIVEL_4: String = "res://scenes/niveles/nivel_4_cueva.tscn"
const RUTA_NIVEL_5: String = "res://scenes/niveles/nivel_5_cima.tscn"
const RUTA_NIVEL_5_POSTGAME: String = "res://scenes/niveles/nivel_5_postgame.tscn"
# Dino-dots 2 · Capítulo 1, la tundra (mundo.md 8). Fondos de Gemini a 480×320 (tests/herramientas/mapas_dd2.py):
# 30×20 casillas y la cámara sigue al jugador, con las proporciones de Dino-dots 1.
const RUTA_VELECIUM: String = "res://scenes/niveles/velecium.tscn"
const RUTA_VELECIUM_CUEVA: String = "res://scenes/niveles/velecium_cueva.tscn"
const RUTA_VELECIUM_TIENDA: String = "res://scenes/niveles/velecium_tienda.tscn"
const RUTA_DESHIELO: String = "res://scenes/niveles/deshielo.tscn"
const RUTA_BARRANCO: String = "res://scenes/niveles/barranco.tscn"
const RUTA_COLMILLO: String = "res://scenes/niveles/colmillo_blanco.tscn"
const RUTA_GLACIAR_1: String = "res://scenes/niveles/glaciar_1.tscn"
const RUTA_GLACIAR_2: String = "res://scenes/niveles/glaciar_2.tscn"
const RUTA_GLACIAR_3: String = "res://scenes/niveles/glaciar_3.tscn"
const RUTA_RAIZ_AFUERAS: String = "res://scenes/niveles/raiz_afueras.tscn"
const RUTA_ALDEA_RAIZ: String = "res://scenes/niveles/aldea_raiz.tscn"
const RUTA_GRAN_ARBOL: String = "res://scenes/niveles/gran_arbol_copa.tscn"
const RUTA_RISCO_SENDERO: String = "res://scenes/niveles/risco_sendero.tscn"
const RUTA_REFUGIO_RISCO: String = "res://scenes/niveles/refugio_risco.tscn"
const RUTA_RISCO_CIMA: String = "res://scenes/niveles/risco_cima.tscn"
const RUTA_BOSQUE_HONDO_1: String = "res://scenes/niveles/bosque_hondo_1.tscn"
const RUTA_BOSQUE_HONDO_2: String = "res://scenes/niveles/bosque_hondo_2.tscn"
## Interiores de las casas abiertas (Hito 11): carpas de Rufina y Harry y las cuevas del refugio.
const RUTA_ALDEA_CARPA_RUFINA: String = "res://scenes/niveles/aldea_carpa_rufina.tscn"
const RUTA_ALDEA_CARPA_HARRY: String = "res://scenes/niveles/aldea_carpa_harry.tscn"
const RUTA_REFUGIO_CARPA_RUFINA: String = "res://scenes/niveles/refugio_carpa_rufina.tscn"
const RUTA_REFUGIO_CARPA_HARRY: String = "res://scenes/niveles/refugio_carpa_harry.tscn"
const RUTA_REFUGIO_CUEVA_1: String = "res://scenes/niveles/refugio_cueva_1.tscn"
const RUTA_REFUGIO_CUEVA_2: String = "res://scenes/niveles/refugio_cueva_2.tscn"
const RUTA_REFUGIO_CUEVA_3: String = "res://scenes/niveles/refugio_cueva_3.tscn"
const SCRIPT_CASA: String = "res://scripts/niveles/casa_dd2.gd"
const RUTA_PERSONAJES: String = "res://assets/sprites/personajes/%s.png"
const ESCENA_JUGADOR: String = "res://scenes/entidades/jugador.tscn"
const ESCENA_NPC: String = "res://scenes/entidades/npc.tscn"
const SCRIPT_INTERACTUABLE: String = "res://scripts/entidades/interactuable.gd"
const SCRIPT_SALIDA: String = "res://scripts/entidades/salida.gd"
const SCRIPT_LLAMA: String = "res://scripts/entidades/llama.gd"
## Nombre que se ve al hablar, si no es el del nodo.
const NOMBRES: Dictionary[String, String] = {"Rosendo": "Jefe Rosendo", "Lucia": "Lucía", "Sekita": "Profesor Sekita"}
const RUTA_FONDOS: String = "res://assets/sprites/mapas/%s.png"
const T: int = 16
const COLUMNAS_ATLAS: int = 8
const CAPA_INTERACTUABLES: int = 1 << 3
const CAPA_SALIDAS: int = 1 << 4

## Casillas sueltas del atlas, en el orden de generar_sprites_mapa.py.
enum Casilla {
	PASTO, FLORES, PASTO_2, COPA, TRONCO, BOSQUE, ROCA, ARBUSTO, COSTILLAS, CRANEO, HUEVO,
	TIENDA_AI, TIENDA_AD, TIENDA_BI, TIENDA_BD, FOGATA,
}
## Camino y agua tienen 16 variantes con bordes: índice base + máscara de vecinos (N=1, E=2, S=4, O=8).
const CAMINO_BASE: int = 16
const AGUA_BASE: int = 32
const BLOQUEAN: Array[int] = [
	Casilla.COPA, Casilla.TRONCO, Casilla.BOSQUE, Casilla.ROCA,
	Casilla.ARBUSTO, Casilla.COSTILLAS, Casilla.CRANEO,
	Casilla.TIENDA_AI, Casilla.TIENDA_AD, Casilla.TIENDA_BI, Casilla.TIENDA_BD, Casilla.FOGATA,
]
const VECINOS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

## Leyenda de los mapas (15x10 mínimo o mapas amplios de 45x30 / 75x50 casillas):
##   T bosque denso   A árbol (copa; el tronco va en la casilla de abajo, marcada con |)
##   . pasto   , flores   = camino   ~ agua   o roca   b arbusto
##   r costillas de dino   c cráneo de dino   e huevo roto (decorado, no bloquea)
##   P p / Q q  tienda de pieles de 2x2 (arriba izq./der., abajo izq./der.)   f fogata
##   R roble (tronco; la copa va sobre el bosque)   G roble grande (abajo a la izquierda) con sus casillas g
##   O montón de rocas   M muro de rocas   B arbusto quemado   h H matas de pasto (no bloquean)
##   L lava   X roca de 2x2 donde está una bestia
##   N U S  camino con salida o inicio (las salidas y los puntos se definen en NIVELES)
## Dino-dots 2 (el dibujo es el fondo de Gemini; las letras solo dicen por dónde se camina):
##   M no se pasa (roca, árbol, tienda, mueble…)   . se camina   w hierba alta (salen dinos salvajes)
##   i hielo resbaladizo (el jugador patina hasta chocar o pisar suelo firme; capa Hielo)
const CAMINO: String = "=NSU"
const SUELO: Dictionary = {",": Casilla.FLORES}
const OBSTACULOS: Dictionary = {
	"T": Casilla.BOSQUE, "M": Casilla.ROCA, "A": Casilla.COPA, "|": Casilla.TRONCO, "o": Casilla.ROCA, "b": Casilla.ARBUSTO,
	"r": Casilla.COSTILLAS, "c": Casilla.CRANEO, "e": Casilla.HUEVO,
	"P": Casilla.TIENDA_AI, "p": Casilla.TIENDA_AD, "Q": Casilla.TIENDA_BI, "q": Casilla.TIENDA_BD,
	"f": Casilla.FOGATA, "R": Casilla.TRONCO, "G": Casilla.TRONCO, "g": Casilla.COPA, "O": Casilla.ROCA, "B": Casilla.ARBUSTO, "L": Casilla.ROCA, "X": Casilla.ROCA,
}

## Puntos: nombre → [casilla, dirección]. Salidas: nombre → [casilla, destino, punto de destino].
const NIVELES: Array[Dictionary] = [
	{
		"nombre": "Nivel0Prado",
		"escena": RUTA_NIVEL_0,
		"script": "res://scripts/niveles/nivel_0_prado.gd",
		"mapa": [
			"TTTTTTANATTTTTT",
			"TARAR,|=|R,ARAT",
			"T|.|.e.=...|.|T",
			"T.c....=....ObT",
			"T..,...=.....rT",
			"T.~~...=......T",
			"T~~~...=...eggT",
			"T.~~..,=..o.ggT",
			"T.....,S....GgT",
			"TTTTTTTTTTTTTTT",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Norte": [Vector2i(7, 1), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(7, 0), RUTA_NIVEL_1, "Sur"],
		},
	},
	{
		"nombre": "Nivel1Guanaco",
		"escena": RUTA_NIVEL_1,
		"script": "res://scripts/niveles/nivel_1_guanaco.gd",
		# Steller tapa la salida en (7,1) y al perder se aparta al hueco (6,1), cerrado por el
		# cráneo y la roca para que el jugador no pueda ocuparlo antes.
		"mapa": [
			"TTTTTTTNTTTTTTT",
			"TA.R.c.=..Rr.AT",
			"T|...,o=.....|T",
			"T.Pp...=...Pp.T",
			"TTQq...=...QqTT",
			"T..,=======.,.T",
			"T.b....=....e.T",
			"Tr..f..=..o.bTT",
			"TT,..o.=...,.TT",
			"TTTTTTTUTTTTTTT",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
			"Norte": [Vector2i(7, 1), Vector2i.DOWN],
			"JuntoJosefina": [Vector2i(10, 5), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(7, 0), RUTA_NIVEL_2, "Sur"],
			"SalidaSur": [Vector2i(7, 9), RUTA_NIVEL_0, "Norte"],
		},
	},
	{
		"nombre": "Nivel2Tesos",
		"escena": RUTA_NIVEL_2,
		"script": "res://scripts/niveles/nivel_2_tesos.gd",
		# Los 5 subordinados tapan el hueco entre los árboles, (5..9, 1); Rosendo está en (7,2).
		# Por el camino de la izquierda llega y se va la contraparte.
		"mapa": [
			"TAAAANNNNNAAAAT",
			"T||||=====||||T",
			"T....o.=...c.bT",
			"T.Pp...=......T",
			"T.Qq...=......T",
			"========.....rT",
			"T.b....=..~~~.T",
			"T...f..=..~~~.T",
			"To.....=..~~~.T",
			"TTTTTTTUTTTTTTT",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
			"Norte": [Vector2i(7, 1), Vector2i.DOWN],
			"JuntoJosefina": [Vector2i(4, 5), Vector2i.UP],
		},
		# Cuarto valor: ancho en casillas (centrada).
		"salidas": {
			"SalidaNorte": [Vector2i(7, 0), RUTA_NIVEL_3, "Sur", 5],
			"SalidaSur": [Vector2i(7, 9), RUTA_NIVEL_1, "Norte"],
			"SalidaOeste": [Vector2i(0, 5), "", ""],
		},
	},
	{
		"nombre": "Nivel3Ladera",
		"escena": RUTA_NIVEL_3,
		"script": "res://scripts/niveles/nivel_3_ladera.gd",
		# Ladera en tres escalones. La contraparte cierra el primer paso, (7,6); Lucía y Alfi, el
		# segundo, (6..8, 3). El fuego tapa (5..9, 1) hasta vencer a Kelvin.
		"mapa": [
			"MMMMMMMNMMMMMMM",
			"MAAAA..=..AAAAM",
			"M||||..=..||||M",
			"MMMMMM.=.MMMMMM",
			"M.Pp...=....A.M",
			"M.Qq...=..r.|.M",
			"MMMMMMM=MMMMMMM",
			"M~~~~B.=.h.o..M",
			"M~~~~H.=...c.OM",
			"MMMMMMMUMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
			"Norte": [Vector2i(7, 1), Vector2i.DOWN],
			"JuntoJosefina": [Vector2i(4, 5), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(7, 0), RUTA_NIVEL_4, "Sur"],
			"SalidaSur": [Vector2i(7, 9), RUTA_NIVEL_2, "Norte"],
		},
	},
	{
		"nombre": "Nivel4Cueva",
		"escena": RUTA_NIVEL_4,
		"script": "res://scripts/niveles/nivel_4_cueva.gd",
		# Cueva en zigzag, de sur a norte. Albeiro tapa la salida hacia la cima en (7,1).
		"mapa": [
			"MMMMMMMNMMMMMMM",
			"MLL.o..=..O.LLM",
			"MLLL...=...LLLM",
			"MMMM.o.======.M",
			"MMMMMMMMMMM.=.M",
			"Mo===========oM",
			"M.=.MMMMMMMMMMM",
			"Mo======.c.LLLM",
			"MM...o.=.oLLLLM",
			"MMMMMMMUMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
			"Norte": [Vector2i(7, 1), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(7, 0), RUTA_NIVEL_5, "Sur"],
			"SalidaSur": [Vector2i(7, 9), RUTA_NIVEL_3, "Norte"],
		},
	},
	{
		"nombre": "Nivel5Cima",
		"escena": RUTA_NIVEL_5,
		"script": "res://scripts/niveles/nivel_5_cima.gd",
		# La boca del volcán arriba, las bestias sobre dos rocas y Sekita en medio. Sin salidas.
		"mapa": [
			"MMMLLLLLLLLLMMM",
			"MMMLLLLLLLLLMMM",
			"M...LLLLLLL...M",
			"M.XX..LLL..XX.M",
			"M.XX...=...XX.M",
			"M......=......M",
			"Mo.....=.....rM",
			"MM.....=....OMM",
			"MMM....=...MMMM",
			"MMMMMMMUMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {},
	},
	# La cima otra vez, para el postgame: lo que no diga aquí es igual que en el nivel que copia.
	{
		"nombre": "Nivel5Postgame",
		"copia": "Nivel5Cima",
		"escena": RUTA_NIVEL_5_POSTGAME,
		"script": "res://scripts/niveles/nivel_5_postgame.gd",
		"salidas": {
			"SalidaSur": [Vector2i(7, 9), RUTA_NIVEL_4, "Norte"],
		},
	},
	# --- Dino-dots 2 · Capítulo 1: la tundra (mundo.md 8.1 y 8) ---
	{
		"nombre": "Velecium",
		"escena": RUTA_VELECIUM,
		"script": "res://scripts/niveles/velecium.gd",
		# Ladera nevada: la cueva del jugador (puerta en 8-9,4), la tienda del profesor (puerta en 20-21,12),
		# la hoguera casi apagada (13-16,10-11) y el camino que baja al Deshielo (14-15,19).
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMM..MMMMMMMMMMMMMMMMMMMM",
			"MMMMMM.M..M.MMMM.MMMMM...MMMMM",
			"MMMMMMMM..MM.............MMMMM",
			"MMMMMMMM..............M..MMMMM",
			"MM..................MMMMM...MM",
			"MMMM...............MMMMMMM..MM",
			"MM...........MMMM..MMMMMMMMMMM",
			"MM...........MMMM..MMMMMMMMMMM",
			"MMMM...............M..MMMMMMMM",
			"MMMM....................MMMMMM",
			"MMMM........................MM",
			"MMMMMM..................MMMMMM",
			"MMMMMMMMMMM............MMMMMMM",
			"MMMMMMMMMMMM........MMMMMMMMMM",
			"MMMMMMMMMMMMMM...MMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(9, 5), Vector2i.DOWN],
			"Cueva": [Vector2i(9, 5), Vector2i.DOWN],
			"Tienda": [Vector2i(20, 13), Vector2i.DOWN],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
		},
		"salidas": {
			"PuertaCueva": [Vector2i(8, 4), RUTA_VELECIUM_CUEVA, "Sur"],
			"PuertaCueva2": [Vector2i(9, 4), RUTA_VELECIUM_CUEVA, "Sur"],
			"PuertaTienda": [Vector2i(20, 12), RUTA_VELECIUM_TIENDA, "Sur"],
			"PuertaTienda2": [Vector2i(21, 12), RUTA_VELECIUM_TIENDA, "Sur"],
			"SalidaSur": [Vector2i(14, 19), RUTA_DESHIELO, "Norte"],
			"SalidaSur2": [Vector2i(15, 19), RUTA_DESHIELO, "Norte"],
		},
		"npcs": {
			"TipoRaro": [Vector2i(9, 7), "tipo_raro", Vector2i.UP, "Tipo raro"],
			"VecinaTejedora": [Vector2i(4, 8), "vecina_tejedora", Vector2i.DOWN, "Vecina tejedora"],
			"NinoConMocos": [Vector2i(12, 12), "nino_con_mocos", Vector2i.RIGHT, "Niño"],
			"VecinoSalida": [Vector2i(15, 18), "vecino_de_la_salida", Vector2i.UP, "Vecino"],
		},
	},
	{
		"nombre": "VeleciumCueva",
		"escena": RUTA_VELECIUM_CUEVA,
		"script": "res://scripts/niveles/velecium_cueva.gd",
		# Interior de una pantalla (240×160, como Dino-dots 1): la cama (2-5,3-4), la fogata (9-10,4-5)
		# con su tronco (9-10,6) y la salida abajo (7-8,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM..MMM..MM",
			"MM......MMM..MM",
			"MM.......MM..MM",
			"MM...........MM",
			"MMMMMMM..MMMMMM",
			"MMMMMMM..MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(4, 5), Vector2i.DOWN],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
			"JuntoMadre": [Vector2i(11, 6), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_VELECIUM, "Cueva"],
			"Salida2": [Vector2i(8, 9), RUTA_VELECIUM, "Cueva"],
		},
		"npcs": {
			"Madre": [Vector2i(11, 5), "madre", Vector2i.LEFT, "Madre"],
		},
	},
	{
		"nombre": "VeleciumTienda",
		"escena": RUTA_VELECIUM_TIENDA,
		"script": "res://scripts/niveles/velecium_tienda.gd",
		# Interior de una pantalla (240×160): la mesa con las 3 redes de los iniciales (6-8,4-5),
		# las pieles y cestas a los lados y la puerta abajo (7-8,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM....MMMMM",
			"MMMMMMMMM...MMM",
			"MMM...MMM...MMM",
			"MMMM.........MM",
			"MMMM.........MM",
			"MMMMMMM..MMMMMM",
			"MMMMMMM..MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_VELECIUM, "Tienda"],
			"Salida2": [Vector2i(8, 9), RUTA_VELECIUM, "Tienda"],
		},
		"npcs": {
			"Farmsworth": [Vector2i(9, 4), "farmsworth", Vector2i.DOWN, "Profesor Farmsworth"],
			"Rival": [Vector2i(-4, -4), "rival_chico", Vector2i.UP, "Rival"],
		},
	},
	{
		"nombre": "Deshielo",
		"escena": RUTA_DESHIELO,
		"script": "res://scripts/niveles/deshielo.gd",
		# Campamento del Deshielo: entra arriba (14-15,0), gira a la derecha por las filas 10-11 y sale por
		# la derecha (29,10-11) hacia el Barranco. Tiendas de Rufina (3-8,5-9) y de Harry (20-25,3-8), la
		# hoguera (8-10,10-11) y el lago helado. Hierba alta: el parche obligatorio al bajar (10-19,4-7), el
		# grande junto a las tiendas (4-11,12-17) y el de la orilla helada (16-21,12-17).
		"mapa": [
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMM............MMMMMMMM",
			"MMMMM.....wwwwwwwwww.MMM..MMMM",
			"MMMM.MM...wwwwwwwwwwMMMMMMMMMM",
			"MM.MMMMMM...ww..ww..MMMMMMMMMM",
			"MM.MMMMMM...ww..ww..MMMMMMMMMM",
			"MM.MMMMMM...........MMMMMMMMMM",
			"MM.MMMMMM...............MMMMMM",
			"MMMM....MMM...................",
			"MMMM....MMM...................",
			"MMMMwwww..........wwww......MM",
			"MMMMwwww..........wwwwMMMMMMMM",
			"MMMMwwwwwwww....wwww.MMMMMMMMM",
			"MMMMwwwwwwww....wwwwMMMMMMMMMM",
			"MMMMMMwwwwMM....ww.MMMMMMMMMMM",
			"MMMMMMwwwwMM....wwMMMMMMMMMMMM",
			"MMMMMMMMMMMMM.....MMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 1), Vector2i.DOWN],
			"Norte": [Vector2i(14, 1), Vector2i.DOWN],
			"Este": [Vector2i(28, 10), Vector2i.LEFT],
			"JuntoRufina": [Vector2i(6, 11), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(14, 0), RUTA_VELECIUM, "Sur"],
			"SalidaNorte2": [Vector2i(15, 0), RUTA_VELECIUM, "Sur"],
			"SalidaEste": [Vector2i(29, 10), RUTA_BARRANCO, "Oeste"],
			"SalidaEste2": [Vector2i(29, 11), RUTA_BARRANCO, "Oeste"],
		},
		"npcs": {
			"Rufina": [Vector2i(6, 10), "rufina_tundra", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(21, 9), "harry_tundra", Vector2i.DOWN, "Harry"],
			"TipoRaro": [Vector2i(15, 3), "tipo_raro", Vector2i.DOWN, "Tipo raro"],
			"CazadoraDePaso": [Vector2i(17, 9), "cazadora_de_paso", Vector2i.DOWN, "Cazadora de paso"],
			"ViejoPescador": [Vector2i(20, 14), "viejo_pescador", Vector2i.RIGHT, "Viejo pescador"],
			"Cazador": [Vector2i(11, 8), "cazador", Vector2i.DOWN, "Cazador"],
			"NinoDeLaTribu": [Vector2i(13, 15), "nino_de_la_tribu", Vector2i.LEFT, "Niño de la tribu"],
			"PescadoraDelHielo": [Vector2i(23, 12), "pescadora_del_hielo", Vector2i.LEFT, "Pescadora del hielo"],
		},
	},
	{
		"nombre": "Barranco",
		"escena": RUTA_BARRANCO,
		"script": "res://scripts/niveles/barranco.gd",
		# Barranco Humeante: el camino cruza de oeste (0,10-11, desde el Deshielo) a este (29,10-11, hacia
		# Colmillo Blanco). Arriba, entre paredes de roca, la hoguera enorme de los Tizones (13-16,3-8) con
		# sus montones de leña (10-13 y 17-20). Hierba alta: un parche junto a las rocas de la izquierda
		# (4-10,7-9) y el grande junto a las rocas de abajo (17-24,12-15), donde sale Mamuthus.
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMM...MMMMMM",
			"MMMM..wwwww..MMMMMMMM...MMMMMM",
			"MMMMwwwwwwMM.MMMM........MMMMM",
			".MMMwwwwwwMM.........MMMM...M.",
			"......................MM......",
			"..............................",
			"M..................wwwwww.....",
			"MM..M............wwwwwwww..MMM",
			"MMMMM............wwwwwww.MMMMM",
			"MMMMMM.....MMM....wwww...MMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 10), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 10), Vector2i.RIGHT],
			"Este": [Vector2i(28, 10), Vector2i.LEFT],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 10), RUTA_DESHIELO, "Este"],
			"SalidaOeste2": [Vector2i(0, 11), RUTA_DESHIELO, "Este"],
			"SalidaEste": [Vector2i(29, 10), RUTA_COLMILLO, "Oeste"],
			"SalidaEste2": [Vector2i(29, 11), RUTA_COLMILLO, "Oeste"],
		},
		"npcs": {
			"PastorDeMamuts": [Vector2i(8, 13), "pastor_de_mamuts", Vector2i.UP, "Pastor de mamuts"],
			"Chispa": [Vector2i(12, 7), "chispa", Vector2i.DOWN, "Chispa"],
			"Hollin": [Vector2i(19, 8), "hollin", Vector2i.DOWN, "Hollín"],
			"Brasa": [Vector2i(15, 9), "brasa", Vector2i.DOWN, "Brasa"],
		},
	},
	{
		"nombre": "ColmilloBlanco",
		"escena": RUTA_COLMILLO,
		"script": "res://scripts/niveles/colmillo_blanco.gd",
		# Campamento Colmillo Blanco: se llega por el oeste (0,10-11, desde el Barranco). Tiendas de pieles en
		# las esquinas (3-7,4-7; 4-8,13-16; 23-27,5-8; 23-27,12-14), arcos de colmillo de mamut (2-3,8-11 y
		# 19-21,4-7), la hoguera de piedras apagada (7-10,10-11) y el lago helado con el círculo de hielo en
		# el centro (13-22,9-14), que se pisa. Arriba a la derecha, la boca de la cueva del Paso del Glaciar
		# (23-24,3). Sin hierba alta: aquí no salen salvajes.
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMM..MMMMM",
			"MMMM.MMMMMMMM...MMMMMM...MMMMM",
			"MM.MMMMMMMM.............MMMMMM",
			"MM.MMMMMMM.........M...MMMMMMM",
			"MM.MMMMM.............M.MMMMMMM",
			"MM.....................MMMMMMM",
			"MMM........................MMM",
			".......MMMM...............MMMM",
			"...M...MMMM...............MMMM",
			"M.MM....................MMM.MM",
			"MMMM.MM................MMMMMMM",
			"MMMMMMMMM..............MMMMMMM",
			"MMMMMMMMM...................MM",
			"MMMMMMMMM...M...........MMMMMM",
			"MMMMMMM...MM.MM.MMMMM...MMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 10), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 10), Vector2i.RIGHT],
			"Glaciar": [Vector2i(23, 4), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 10), RUTA_BARRANCO, "Este"],
			"SalidaOeste2": [Vector2i(0, 11), RUTA_BARRANCO, "Este"],
			"SalidaGlaciar": [Vector2i(23, 3), RUTA_GLACIAR_1, "Sur"],
			"SalidaGlaciar2": [Vector2i(24, 3), RUTA_GLACIAR_1, "Sur"],
		},
		"npcs": {
			"NinaDelHielo": [Vector2i(5, 11), "nina_del_hielo", Vector2i.LEFT, "Niña de la tribu"],
			"Nevra": [Vector2i(11, 11), "nevra", Vector2i.LEFT, "Nevra"],
			"Guerrero": [Vector2i(14, 10), "guerrero_del_hielo", Vector2i.LEFT, "Guerrero de la tribu"],
			"Guerrera": [Vector2i(14, 13), "guerrera_del_hielo", Vector2i.LEFT, "Guerrera de la tribu"],
			"Guardian": [Vector2i(22, 4), "guardian_del_glaciar", Vector2i.DOWN, "Guardián del glaciar"],
		},
	},
	{
		"nombre": "Glaciar1",
		"escena": RUTA_GLACIAR_1,
		"script": "res://scripts/niveles/glaciar_1.gd",
		# Paso del Glaciar 1 · Entrada: se entra por abajo (13-15,19, desde Colmillo Blanco) a un suelo de roca y
		# arriba se abre un lago de hielo azul (`i`, resbaladizo: el jugador patina hasta chocar o pisar suelo
		# firme) con rocas que frenan (8-9,7; 18-19,6; 20-21,9; 12-13,11; 6-7,13) y huesos (5-7,5; 24-26,6-7).
		# Arriba, el túnel hacia la Sala de los cráneos (14-15,2). Escarcha: junto a la pared izquierda (3-7,9-13)
		# y abajo a la derecha (21-26,12-15).
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMM....MMMMMMMMMMMMM",
			"MMMMMMMMiiiii....iiiiiiiiMMMMM",
			"MMMiiiiiiiiiiiiiiiMMiiiiMMMMMM",
			"MMMiiiiiMMiiiiiiiiiiiiiiMMMMMM",
			"MMMiiiiiiiiiiiiiiiiiiiiiiiiiMM",
			"MMMwwwwwiiiiiiiiiiiiMMiiiiiMMM",
			"MMMMwwwwiiiiiiiiiiiiiiiiiiiMMM",
			"MMMMwwwwiiiiMMiiiiiiiiiiiiiMMM",
			"MMMMwwiiiiiiiiiiiiiiiiiwwwwMMM",
			"MMMMiiMMiiiiiiiiiiiiiwwwwwwMMM",
			"MMMM..iiiiii......iiiwwwwwwMMM",
			"MMM...................wwwwMMMM",
			"MM.........................MMM",
			"MMMM.......................MMM",
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.UP],
			"Sur": [Vector2i(14, 17), Vector2i.UP],
			"Norte": [Vector2i(14, 4), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(13, 19), RUTA_COLMILLO, "Glaciar"],
			"SalidaSur2": [Vector2i(14, 19), RUTA_COLMILLO, "Glaciar"],
			"SalidaSur3": [Vector2i(15, 19), RUTA_COLMILLO, "Glaciar"],
			"SalidaNorte": [Vector2i(14, 2), RUTA_GLACIAR_2, "Sur"],
			"SalidaNorte2": [Vector2i(15, 2), RUTA_GLACIAR_2, "Sur"],
		},
		"npcs": {},
	},
	{
		"nombre": "Glaciar2",
		"escena": RUTA_GLACIAR_2,
		"script": "res://scripts/niveles/glaciar_2.gd",
		# Paso del Glaciar 2 · Sala de los cráneos: suelo de roca, las ruinas de piedra de un refugio de la época
		# volcánica (4-11,5-10) y, en la pared, pinturas de humanos y dinos huyendo de la lava (sin texto). Los
		# 4 cráneos del dibujo (4,11; 13,9; 19,6; 25,13) guardan objetos. Escarcha abajo a la izquierda, junto a
		# la pared (5-10,12-15), y arriba a la derecha (17-24,7-11). Túnel al norte (14-15,2).
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMM.MMMMM................MMMM",
			"MMM.MMMMMMMM...............MMM",
			"MM..MMMMMMMM.......wwwww....MM",
			"MM..MMMMMMMM.....wwwwwwww..MMM",
			"MMM.MMMMMMMM.....wwwwwwww..MMM",
			"MMM..MMMMMMM.....wwwwwwww..MMM",
			"MMM.................www....MMM",
			"MMM..wwwwww................MMM",
			"MMM..wwwwww................MMM",
			"MMM..wwwwww................MMM",
			"MM...wwwwww................MMM",
			"MM........................MMMM",
			"MMMM......................MMMM",
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.UP],
			"Sur": [Vector2i(14, 17), Vector2i.UP],
			"Norte": [Vector2i(14, 4), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(13, 19), RUTA_GLACIAR_1, "Norte"],
			"SalidaSur2": [Vector2i(14, 19), RUTA_GLACIAR_1, "Norte"],
			"SalidaSur3": [Vector2i(15, 19), RUTA_GLACIAR_1, "Norte"],
			"SalidaNorte": [Vector2i(14, 2), RUTA_GLACIAR_3, "Sur"],
			"SalidaNorte2": [Vector2i(15, 2), RUTA_GLACIAR_3, "Sur"],
		},
		"npcs": {
			"Explorador": [Vector2i(18, 12), "explorador", Vector2i.LEFT, "Explorador"],
		},
	},
	{
		"nombre": "Glaciar3",
		"escena": RUTA_GLACIAR_3,
		"script": "res://scripts/niveles/glaciar_3.gd",
		# Paso del Glaciar 3 · Salida: el hielo se derrite en placas y charcos; un camino de tierra sube del sur
		# (13-15,19) al bosque, que se ve al fondo entre dos árboles (13-15,0). Escarcha a la izquierda, junto a
		# las rocas (6-13,7-10), y a la derecha (16-24,10-12). El rival espera a la salida (14,3).
		"mapa": [
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
			"MMMMMMMMMMMM.....MMMMMMMMMMMMM",
			"MMMMMMMMMMMM.....MMMMMMMMMMMMM",
			"MMMMMMMMMMMM......MMMMMMMMMMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MMMMMMMMMMMM.......MMMMMMMMMMM",
			"MMMMMMMwwwww.....MMMMMMMMMMMMM",
			"MMMMMMwwwwwww....MMMMMMMMMMMMM",
			"MMMMMMwwwwwwww.......MMMMMMMMM",
			"MMMMMMwwwwwwww....wwwwwwMMMMMM",
			"MMMMMMMMMM......wwwwwwwwwMMMMM",
			"MMMMMMMMMM.......wwwwwwwMMMMMM",
			"MMMMMMMMMM............MMMMMMMM",
			"MMMMMMMMMMM..........MMMMMMMMM",
			"MMMMMMMMMMM..........MMMMMMMMM",
			"MMMMMMMMMM...........MMMMMMMMM",
			"MMMMMMMMMM........MMMMMMMMMMMM",
			"MMMMMMMMMMMM.....MMMMMMMMMMMMM",
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.UP],
			"Sur": [Vector2i(14, 17), Vector2i.UP],
			"Norte": [Vector2i(14, 1), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(13, 19), RUTA_GLACIAR_2, "Norte"],
			"SalidaSur2": [Vector2i(14, 19), RUTA_GLACIAR_2, "Norte"],
			"SalidaSur3": [Vector2i(15, 19), RUTA_GLACIAR_2, "Norte"],
			"SalidaNorte": [Vector2i(13, 0), RUTA_RAIZ_AFUERAS, "Sur"],
			"SalidaNorte2": [Vector2i(14, 0), RUTA_RAIZ_AFUERAS, "Sur"],
			"SalidaNorte3": [Vector2i(15, 0), RUTA_RAIZ_AFUERAS, "Sur"],
		},
		"npcs": {
			"Rival": [Vector2i(14, 3), "rival_chico", Vector2i.DOWN, "Rival"],
		},
	},
	{
		"nombre": "RaizAfueras",
		"escena": RUTA_RAIZ_AFUERAS,
		"script": "res://scripts/niveles/raiz_afueras.gd",
		# Afueras de Aldea Raíz (mundo.md 9, mapa 1): la nieve se acaba de golpe (filas 16-19) y empieza el
		# bosque. Un camino recto (14-15) va del Paso del Glaciar (abajo, 13-15,19) a la aldea (arriba, 14-15,0).
		# Helechos altos a cada lado: el izquierdo (4-13,6-13) y el derecho (16-23,4-9).
		"mapa": [
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMM.MMM..........MMMMMMMMM",
			"MMMMMMM...........wwwMMMMMMMMM",
			"MMMMM.............wwwwww.MMMMM",
			"MMMMM.wwww......wwwwwwww.MMMMM",
			"MMMMM.wwww......wwwwwwww.MMMMM",
			"MM..wwwwwwwwww....wwwwww.MMMMM",
			"MM..wwwwwwwwww....wwwwww..MMMM",
			"MMMMwwwwwwwwww..............MM",
			"MMMMwwwwwwwwww............MMMM",
			"MMMM..wwwwww..............MMMM",
			"MMMM..wwwwww..............MMMM",
			"MMMM........MM............MMMM",
			"MMMMMMM.....MM..........MMMMMM",
			"MMMMMMM.................MMMMMM",
			"MM......................MMMMMM",
			"MMMMM....................MMMMM",
			"MMMMMMMMMMMMM...MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.UP],
			"Sur": [Vector2i(14, 17), Vector2i.UP],
			"Norte": [Vector2i(14, 2), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(13, 19), RUTA_GLACIAR_3, "Norte"],
			"SalidaSur2": [Vector2i(14, 19), RUTA_GLACIAR_3, "Norte"],
			"SalidaSur3": [Vector2i(15, 19), RUTA_GLACIAR_3, "Norte"],
			"SalidaNorte": [Vector2i(14, 0), RUTA_ALDEA_RAIZ, "Sur"],
			"SalidaNorte2": [Vector2i(15, 0), RUTA_ALDEA_RAIZ, "Sur"],
		},
		"npcs": {
			"Recolectora": [Vector2i(17, 11), "recolectora", Vector2i.LEFT, "Recolectora"],
			"Cazador": [Vector2i(11, 4), "cazador_del_bosque", Vector2i.RIGHT, "Cazador"],
		},
	},
	{
		"nombre": "AldeaRaiz",
		"escena": RUTA_ALDEA_RAIZ,
		"script": "res://scripts/niveles/aldea_raiz.gd",
		# Aldea Raíz (mundo.md 9; historia.md, escenas 1-3): el camino (14-15) sube de las afueras (abajo) al
		# Gran Árbol, cuya escalera (14-15,5) lleva a la copa; cruza el huerto de las Raíces (10-13 y 16-19,6-9).
		# A la derecha (fila 9) sigue hacia la ladera: el Sendero del Risco. Tienda de Rufina (2-6,9-13), de Harry
		# (22-26,10-14), hogueras, rocas, troncos y el huerto de abajo (16-22,16-18). Las hamacas se cruzan
		# por debajo: solo sus postes tapan el paso. Sin hierba alta.
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMM.MMMM..MMMM.MMMMMMMMM",
			"MMMMMMMMM.MMMM..MMMM.MMMMMMMMM",
			"MM........MMMM..MMMM........MM",
			"MM........MMMM..MMMM........MM",
			"MM.M......MMMM..MMMM..........",
			"MMM.........................MM",
			"MMM.........................MM",
			"MMMMMMM.M...M.........MMMMM.MM",
			"MMMMM.M..MM...........MM.MM.MM",
			"MM.MM....MM.MM..M....MMM.MMM..",
			"MMM.........MM............MMMM",
			"MMM........MM...MMMMMMM...MMMM",
			"MMM........MM...MMMMMMM.MMMMMM",
			"MMM..M....M.....MMMMMMM.MMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.UP],
			"Sur": [Vector2i(14, 17), Vector2i.UP],
			"Escalera": [Vector2i(14, 6), Vector2i.DOWN],
			"Este": [Vector2i(28, 9), Vector2i.LEFT],
			"JuntoRufina": [Vector2i(7, 14), Vector2i.LEFT],
			"CarpaRufina": [Vector2i(5, 14), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(24, 14), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(14, 19), RUTA_RAIZ_AFUERAS, "Norte"],
			"SalidaSur2": [Vector2i(15, 19), RUTA_RAIZ_AFUERAS, "Norte"],
			"SalidaArbol": [Vector2i(14, 5), RUTA_GRAN_ARBOL, "Escalera"],
			"SalidaArbol2": [Vector2i(15, 5), RUTA_GRAN_ARBOL, "Escalera"],
			"SalidaEste": [Vector2i(29, 9), RUTA_RISCO_SENDERO, "Oeste"],
			"PuertaRufina": [Vector2i(5, 13), RUTA_ALDEA_CARPA_RUFINA, "Sur"],
			"PuertaHarry": [Vector2i(24, 13), RUTA_ALDEA_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(6, 14), "rufina_bosque", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(25, 15), "harry_bosque", Vector2i.DOWN, "Harry"],
			"RaizHombre": [Vector2i(13, 10), "raiz_hombre", Vector2i.RIGHT, "Raíz"],
			"RaizMujer": [Vector2i(16, 8), "raiz_mujer", Vector2i.LEFT, "Raíz"],
			"Bellota": [Vector2i(13, 7), "bellota", Vector2i.RIGHT, "Bellota"],
			"Vecino": [Vector2i(7, 10), "vecino_de_la_hamaca", Vector2i.DOWN, "Vecino"],
			"Nina": [Vector2i(18, 10), "nina_con_parasiphon", Vector2i.DOWN, "Niña"],
			"Abuelo": [Vector2i(23, 17), "abuelo_de_las_plantas", Vector2i.LEFT, "Abuelo"],
			"Musico": [Vector2i(6, 8), "musico", Vector2i.DOWN, "Músico"],
		},
		# Las puntas de las dos carpas (tests/herramientas/techos_dd2.py): encima del jugador.
		"techos": [Rect2i(3, 10, 4, 2), Rect2i(22, 10, 6, 2)],
	},
	{
		"nombre": "GranArbolCopa",
		"escena": RUTA_GRAN_ARBOL,
		"script": "res://scripts/niveles/gran_arbol_copa.gd",
		# La copa del Gran Árbol (historia.md, escena 3): la plataforma grande (9-21,6-12) con la hamaca de Olmo
		# arriba (15,6), dos plataformas a los lados unidas por puentes (2-5 y 24-28, 7-11) y el hueco de la
		# escalera (14-15,12-13), por donde se baja a la aldea.
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MM....MMM.............MM.....M",
			"MMMM..MMM.............MM..MM.M",
			"MM...........................M",
			"MMMM.........................M",
			"MM....MMMMM........MM.MM.....M",
			"MMMMMMMMMMMMM.....MMM.MMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 11), Vector2i.UP],
			"Escalera": [Vector2i(14, 11), Vector2i.UP],
		},
		"salidas": {
			"SalidaEscalera": [Vector2i(14, 13), RUTA_ALDEA_RAIZ, "Escalera"],
			"SalidaEscalera2": [Vector2i(15, 13), RUTA_ALDEA_RAIZ, "Escalera"],
		},
		"npcs": {
			"Olmo": [Vector2i(15, 6), "olmo", Vector2i.DOWN, "Olmo"],
			"Guerrero": [Vector2i(11, 9), "guerrero_del_bosque", Vector2i.RIGHT, "Guerrero"],
			"Guerrera": [Vector2i(19, 8), "guerrera_del_bosque", Vector2i.LEFT, "Guerrera"],
		},
	},
	{
		"nombre": "RiscoSendero",
		"escena": RUTA_RISCO_SENDERO,
		"script": "res://scripts/niveles/risco_sendero.gd",
		# Sendero del Risco (mundo.md 9, mapa 2): entra de Aldea Raíz por la izquierda (0,14-15), sigue el camino
		# de abajo y sube por los escalones de piedra (14-15,11-13 y 14-16,6-8) hasta salir por arriba (16-17,0)
		# hacia el Refugio. La meseta de la izquierda (escalones 5-7,10-12) tiene el parche grande de helechos
		# (2-9,4-9); el de la derecha (18-27,10-17) está junto al camino. El escondido (22-23,2-3) está detrás de
		# las rocas grandes de arriba (18-21,2-4): se llega rodeándolas por la fila 5. Paredes de roca, árboles,
		# rocas y el cielo de la derecha tapan el paso.
		"mapa": [
			"MMMMMMMMMMMMMMMM..MMMMMMMMMMMM",
			"...M..............MMMMMMMMMMMM",
			"..MM........MM....MMMMwwMMMMMM",
			"MMMMMMMMMMM..M....MMMMww....MM",
			"MM..wwww..MMMM....MMMM......MM",
			"MM.wwwwwwwMMMM..............MM",
			"MMwwwwwwwwMMMM...MMMMMMMMMMMMM",
			"MMwwwwwwwwMMMM...MMMMMMMMMMMMM",
			"MMwwwwwwwwMMMM...MMMMMMMMMMMMM",
			"....wwwwww.......MMM.........M",
			"MMMMM...MMMMM....MMM..wwww...M",
			"MMMMM...MMMMMM...MMM..wwww...M",
			"MMMMM...MMMMMM..MMMMwwwwwwww.M",
			"MM........MM....MMMMwwwwwwwwMM",
			"..................wwwwwwwwMMMM",
			"..................wwwwwwwwMMMM",
			"..................wwwwwwMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 14), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 14), Vector2i.RIGHT],
			"Norte": [Vector2i(16, 1), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 14), RUTA_ALDEA_RAIZ, "Este"],
			"SalidaOeste2": [Vector2i(0, 15), RUTA_ALDEA_RAIZ, "Este"],
			"SalidaNorte": [Vector2i(16, 0), RUTA_REFUGIO_RISCO, "Sur"],
			"SalidaNorte2": [Vector2i(17, 0), RUTA_REFUGIO_RISCO, "Sur"],
		},
		"npcs": {
			"Pastor": [Vector2i(11, 14), "pastor_de_cabras", Vector2i.LEFT, "Pastor"],
			"Vigia": [Vector2i(25, 5), "vigia_del_risco", Vector2i.LEFT, "Vigía"],
		},
	},
	{
		"nombre": "RefugioRisco",
		"escena": RUTA_REFUGIO_RISCO,
		"script": "res://scripts/niveles/refugio_risco.gd",
		# Refugio del Risco (mundo.md 9, mapa 2): el camino entra del sendero por abajo (14-15,19) y sube a la
		# plaza (8-26,8-10), al pie de la pared con las tres cuevas (10-12, 16-18 y 22-24, filas 5-7) y, encima,
		# las repisas de los nidos con los huertos (cerradas). Tienda roja y blanca de Rufina (2-7,9-13) y verde y
		# blanca de Harry (9-13,9-13), con su hoguera, tendederos, vasijas y un árbol abajo. Arriba a la
		# izquierda, la escalera de la pared (4-7,0-8) sube a lo alto del Risco. A la derecha, los escalones
		# (22-25,11-13) bajan hacia el Bosque Hondo (aún cerrado); más allá, el barranco y la vista de la montaña
		# de la cima helada. Sin helechos: es un pueblo. Las puntas de las carpas son techos (se pasa por detrás);
		# las tres cuevas y las dos carpas están abiertas y tienen interior.
		"mapa": [
			"MMMMM...MMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMM..MMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMM..MMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMM...MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMM.MMMMM.MMMMM.MMMMMM",
			"MMMMMM.....................MMM",
			"MMMM.......................MMM",
			"MMMM.......................MMM",
			"MMMMMMMMMMMMM............MMMMM",
			"MMMMMMMMMMMMMM....M......MMMMM",
			"MMMM..M..M.MMM..M.........MMMM",
			"MM.M........MM...MMMMMMMMMMMMM",
			"MM...MMMM........MMMMMMMMMMMMM",
			"MM...MM..........MMMMMMMMMMMMM",
			"MMMM...MMMMM.....MMMMMMMMMMMMM",
			"MMMMM...MMMMMM...MMMMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 18), Vector2i.UP],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
			"Escalera": [Vector2i(6, 1), Vector2i.DOWN],
			"Este": [Vector2i(24, 13), Vector2i.LEFT],
			"JuntoRufina": [Vector2i(7, 14), Vector2i.UP],
			"Cueva1": [Vector2i(11, 8), Vector2i.DOWN],
			"Cueva2": [Vector2i(17, 8), Vector2i.DOWN],
			"Cueva3": [Vector2i(23, 8), Vector2i.DOWN],
			"CarpaRufina": [Vector2i(4, 14), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(10, 14), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(14, 19), RUTA_RISCO_SENDERO, "Norte"],
			"SalidaSur2": [Vector2i(15, 19), RUTA_RISCO_SENDERO, "Norte"],
			"SalidaEscalera": [Vector2i(5, 0), RUTA_RISCO_CIMA, "Sur"],
			"SalidaEscalera2": [Vector2i(6, 0), RUTA_RISCO_CIMA, "Sur"],
			"SalidaEscalera3": [Vector2i(7, 0), RUTA_RISCO_CIMA, "Sur"],
			"SalidaEste": [Vector2i(25, 13), RUTA_BOSQUE_HONDO_1, "Oeste"],
			"PuertaCueva1": [Vector2i(11, 7), RUTA_REFUGIO_CUEVA_1, "Sur"],
			"PuertaCueva2": [Vector2i(17, 7), RUTA_REFUGIO_CUEVA_2, "Sur"],
			"PuertaCueva3": [Vector2i(23, 7), RUTA_REFUGIO_CUEVA_3, "Sur"],
			"PuertaRufina": [Vector2i(4, 13), RUTA_REFUGIO_CARPA_RUFINA, "Sur"],
			"PuertaRufina2": [Vector2i(5, 13), RUTA_REFUGIO_CARPA_RUFINA, "Sur"],
			"PuertaHarry": [Vector2i(10, 13), RUTA_REFUGIO_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(7, 13), "rufina_bosque", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(11, 14), "harry_bosque", Vector2i.DOWN, "Harry"],
			"Nino": [Vector2i(18, 9), "nino_con_plumas", Vector2i.UP, "Niño"],
			"Tejedora": [Vector2i(20, 12), "tejedora_de_cuerdas", Vector2i.LEFT, "Tejedora"],
		},
		# Las puntas de las carpas (tests/herramientas/techos_dd2.py): encima del jugador.
		"techos": [Rect2i(3, 9, 4, 2), Rect2i(9, 9, 4, 2)],
	},
	{
		"nombre": "AldeaCarpaRufina",
		"escena": RUTA_ALDEA_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_bosque",
		# Carpa de Rufina en la aldea (interior 240×160): camas de hojas (1-4,4-7), estantes y caldero (10-12,3-6), vasijas; la puerta en el marco (6-8,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMM.....MMMMM",
			"MMMMM......MMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_ALDEA_RAIZ, "CarpaRufina", 3],
		},
	},
	{
		"nombre": "AldeaCarpaHarry",
		"escena": RUTA_ALDEA_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_bosque",
		# Carpa-almacén de Harry: hamaca (2-4,4-5), cama de hojas, cajas, sacos y mostrador (10-13,3-7); la puerta en el marco (6-8,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMM.....MMMMM",
			"MMMMM.....MMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_ALDEA_RAIZ, "CarpaHarry", 3],
		},
	},
	{
		"nombre": "RefugioCarpaRufina",
		"escena": RUTA_REFUGIO_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_risco",
		# Carpa de pieles de Rufina en el refugio: camas de pieles (1-4,4-7), mesa con mortero (10-12,4), tendedero de pieles (12-13,5-6); la cortina abajo (9-10,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMM........MMM",
			"MMMMM.....MMMMM",
			"MM..........MMM",
			"MMMMM.......MMM",
			"MMMMM........MM",
			"MMMMMMMMM..MMMM",
			"MMMMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(9, 8), Vector2i.UP],
			"Sur": [Vector2i(9, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(9, 9), RUTA_REFUGIO_RISCO, "CarpaRufina"],
			"Salida2": [Vector2i(10, 9), RUTA_REFUGIO_RISCO, "CarpaRufina"],
		},
	},
	{
		"nombre": "RefugioCarpaHarry",
		"escena": RUTA_REFUGIO_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_bosque",
		# La carpa verde de Harry en el refugio: la misma carpa-almacén que trajo del bosque.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMM.....MMMMM",
			"MMMMM.....MMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_REFUGIO_RISCO, "CarpaHarry", 3],
		},
	},
	{
		"nombre": "RefugioCueva1",
		"escena": RUTA_REFUGIO_CUEVA_1,
		"script": SCRIPT_CASA,
		"fondo": "cueva_risco",
		# Primera cueva del refugio: camas de pieles (1-4,4-7), fogata con olla (10-11,4), telar (12-13,5-6), un paquete en la repisa (9,3); la cortina abajo (9-10,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMM....MMMMMMM",
			"MMMMM.....MMMMM",
			"MM..........MMM",
			"MMMMM.......MMM",
			"MMMMM........MM",
			"MMMMMMMMM..MMMM",
			"MMMMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(9, 8), Vector2i.UP],
			"Sur": [Vector2i(9, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(9, 9), RUTA_REFUGIO_RISCO, "Cueva1"],
			"Salida2": [Vector2i(10, 9), RUTA_REFUGIO_RISCO, "Cueva1"],
		},
	},
	{
		"nombre": "RefugioCueva2",
		"escena": RUTA_REFUGIO_CUEVA_2,
		"script": SCRIPT_CASA,
		"fondo": "cueva_risco_2",
		# Cueva de la plumera y sus hijos: camas (1-4,4-7), mesa de plumas y flechas (10-12,4-6), nidos en la pared, un paquete junto a la vasija (12,6).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMM....MMMMMMM",
			"MMMMM.....MMMMM",
			"MM........MMMMM",
			"MMMMM.....MMMMM",
			"MMMMM........MM",
			"MMMMMMMMM..MMMM",
			"MMMMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(9, 8), Vector2i.UP],
			"Sur": [Vector2i(9, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(9, 9), RUTA_REFUGIO_RISCO, "Cueva2"],
			"Salida2": [Vector2i(10, 9), RUTA_REFUGIO_RISCO, "Cueva2"],
		},
	},
	{
		"nombre": "RefugioCueva3",
		"escena": RUTA_REFUGIO_CUEVA_3,
		"script": SCRIPT_CASA,
		"fondo": "cueva_risco",
		# Tercera cueva del refugio (el mismo dibujo que la primera, otra familia).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMM....MMMMMMM",
			"MMMMM.....MMMMM",
			"MM..........MMM",
			"MMMMM.......MMM",
			"MMMMM........MM",
			"MMMMMMMMM..MMMM",
			"MMMMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(9, 8), Vector2i.UP],
			"Sur": [Vector2i(9, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(9, 9), RUTA_REFUGIO_RISCO, "Cueva3"],
			"Salida2": [Vector2i(10, 9), RUTA_REFUGIO_RISCO, "Cueva3"],
		},
	},
	{
		"nombre": "RiscoCima",
		"escena": RUTA_RISCO_CIMA,
		"script": "res://scripts/niveles/risco_cima.gd",
		# Lo alto del Risco (historia.md, escenas 5 y 6): la escalera llega del Refugio abajo a la izquierda
		# (6-7,16-19) a la explanada de abajo (1-24,14-16). Entre los bancales de huertos (tapan el paso) suben
		# los escalones (8-9,12-13 y 9-11,6-11) hasta la terraza más alta (7-14,3-5) con la Semilla Madre (9-12,2-4).
		# Por la fila 8 se va a la derecha, a la repisa de Aira (17-27,6-9), abierta al vacío, con el nido grande
		# (24-28,4-7). Las rocas de la pared, el cielo y el vacío tapan el paso.
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMM..MMMM..MMMMMMMMMMMMMMM",
			"MMMMMMM.MMMMMM.MMMMMMMMMMMMMMM",
			"MMMMMMM........MMMMMMMMMMMMMMM",
			"MMMMMMMMM...MMMMM.......MMMMMM",
			"MMMMMMMMM...MMMMM.......MMMMMM",
			"MMMMMMMMM...................MM",
			"MMMMMMMMM........MMM........MM",
			"MMMMMMMMM...MMMMMMMMMMMMMMMMMM",
			"MMMMMMMMM...MMMMMMMMMMMMMMMMMM",
			"MMMMMMMM..MMMMMMMMMMM...MMMMMM",
			"MMMMMMMM..MMMMMMMM......MMMMMM",
			"M.........MMMMMMMM.......MMMMM",
			"MM.......................MMMMM",
			"MMMM...........MM.....MMMMMMMM",
			"MMMMMM..MMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMM..MMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMM..MMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(6, 17), Vector2i.UP],
			"Sur": [Vector2i(6, 17), Vector2i.UP],
		},
		"salidas": {
			"SalidaSur": [Vector2i(6, 19), RUTA_REFUGIO_RISCO, "Escalera"],
			"SalidaSur2": [Vector2i(7, 19), RUTA_REFUGIO_RISCO, "Escalera"],
		},
		"npcs": {
			"TerrazaHombre": [Vector2i(3, 14), "terraza_hombre", Vector2i.RIGHT, "Terrazas"],
			"TerrazaMujer": [Vector2i(12, 15), "terraza_mujer", Vector2i.LEFT, "Terrazas"],
			"Terron": [Vector2i(10, 5), "terron", Vector2i.DOWN, "Terrón"],
			"Bellota": [Vector2i(9, 6), "bellota", Vector2i.RIGHT, "Bellota"],
			"Guerrero": [Vector2i(17, 7), "guerrero_del_cielo", Vector2i.DOWN, "Guerrero"],
			"Guerrera": [Vector2i(21, 7), "guerrera_del_cielo", Vector2i.DOWN, "Guerrera"],
			"Aira": [Vector2i(26, 8), "aira", Vector2i.LEFT, "Aira"],
		},
	},
	{
		"nombre": "BosqueHondo1",
		"escena": RUTA_BOSQUE_HONDO_1,
		"script": "res://scripts/niveles/bosque_hondo_1.gd",
		# Entrada del Bosque Hondo (mundo.md 9, mapa 3; historia.md, escena 7): el camino baja del Refugio por la
		# izquierda (0,6-7), entre las rocas rojizas de la ladera (arriba a la izquierda, cerradas), y gira hacia
		# abajo (14-15,9-19) hasta el bosque de la niebla. En el claro del rayo de luz (18-22,6-9), el hoyo
		# (19-21,7-8) donde Bellota y Terrón plantan la Semilla Madre. El parche grande de helechos (4-13,10-16)
		# está junto al camino. Los troncos y raíces de los árboles gigantes, el tronco caído (20-26,10-13), las
		# rocas y los arbustos tapan el paso.
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMM..MMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMM....MMMMMMMMM",
			"MMMMMMMMMMMMMMM......MMM.MMMMM",
			"MMMMMMMMMMMMMMM.....MMM..MMMMM",
			".........MMMMMM.............MM",
			"...................MMM......MM",
			"MMMM...............MMM....MMMM",
			"MMMM......................MMMM",
			"MMMMwwwwwwww...........MMM.MMM",
			"MMMMwwwwwwwwww.......MMMMMMMMM",
			"MMM.wwwwwwwwww......MMMMM...MM",
			"MMM.wwwwwwwwww......MM......MM",
			"MMM.wwwwwwwwww...........MMMMM",
			"MMMMwwwwwwwwww...........MMMMM",
			"MMMMM.wwwwwwww..........MMMMMM",
			"MMMM..wwwwww........MMMMMMMMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MMMMMMMMMMMMMM..MMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 7), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 7), Vector2i.RIGHT],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 6), RUTA_REFUGIO_RISCO, "Este"],
			"SalidaOeste2": [Vector2i(0, 7), RUTA_REFUGIO_RISCO, "Este"],
			"SalidaSur": [Vector2i(14, 19), RUTA_BOSQUE_HONDO_2, "Norte"],
			"SalidaSur2": [Vector2i(15, 19), RUTA_BOSQUE_HONDO_2, "Norte"],
		},
		"npcs": {
			"Bellota": [Vector2i(18, 8), "bellota", Vector2i.RIGHT, "Bellota"],
			"Terron": [Vector2i(20, 6), "terron", Vector2i.DOWN, "Terrón"],
			"Explorador": [Vector2i(7, 6), "explorador_del_bosque", Vector2i.DOWN, "Explorador"],
			"Cazador": [Vector2i(17, 13), "cazador_del_bosque", Vector2i.LEFT, "Cazador"],
		},
	},
	{
		"nombre": "BosqueHondo2",
		"escena": RUTA_BOSQUE_HONDO_2,
		"script": "res://scripts/niveles/bosque_hondo_2.gd",
		# El Bosque Hondo y la niebla (mundo.md 9, mapa 3): el camino entra por arriba (13-14,0) y baja
		# serpenteando hasta los ríos (13-14,19; cerrado hasta el capítulo 3). Dos parches grandes de helechos: a
		# la izquierda del camino (4-13,4-13) y a la derecha (14-23,10-17), más uno chico junto al río (16-17,6-7).
		# El río (18-24,3-12) se pierde en la niebla blanca del Bosque encantado (24-29,5-13): no se pasa. Los
		# árboles gigantes, sus raíces, las rocas y el tronco caído de abajo tapan el paso.
		"mapa": [
			"MMMMMMMMMMMMM..MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMM....MMMMMMMMMMMMMM",
			"MMMMMMMMMMMM.....MMMMMMMMMMMMM",
			"MMMMMMM.MMMM.......MMMMMMMMMMM",
			"MMMM....www...MMMMMMMMMMMMMMMM",
			"MMMMM...wwww..MMMMMMMMMMMMMMMM",
			"MMMMM.wwwwww....wwMMMMMMMMMMMM",
			"MMM...wwwwww....wwMMMMMMMMMMMM",
			"MM..wwwwwwwwww.....MMMMMMMMMMM",
			"MM..wwwwwwwwww......MMMMMMMMMM",
			"MMMMwwwwwwww....wwwwwMMMMMMMMM",
			"MMMMwwwwwwww....wwwwwMMMMMMMMM",
			"MMMM..wwwwww..wwwwwwww..MMMMMM",
			"MMMM..wwwwww..wwwwwwww..MMMMMM",
			"MMMMMM....MM..wwwwwwwwww.MMMMM",
			"MMMMMM....MM..wwwwwwwww..MMMMM",
			"MMMM............wwwwww..MMMMMM",
			"MMMMMMMMMMMM....wwwwww..MMMMMM",
			"MMMMMMMMMMMM...........MMMMMMM",
			"MMMMMMMMMMMMM..MMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(13, 1), Vector2i.DOWN],
			"Norte": [Vector2i(13, 1), Vector2i.DOWN],
			"Sur": [Vector2i(13, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(13, 0), RUTA_BOSQUE_HONDO_1, "Sur"],
			"SalidaNorte2": [Vector2i(14, 0), RUTA_BOSQUE_HONDO_1, "Sur"],
			"SalidaSur": [Vector2i(13, 19), "", ""],
			"SalidaSur2": [Vector2i(14, 19), "", ""],
		},
		"npcs": {
			"Nina": [Vector2i(15, 7), "nina_del_bosque", Vector2i.LEFT, "Niña del bosque"],
			"Recolectora": [Vector2i(22, 13), "recolectora", Vector2i.LEFT, "Recolectora"],
		},
	},
]


func _initialize() -> void:
	await process_frame
	var tileset: TileSet = _crear_tileset()
	var codigo: int = 0
	var elegidos: PackedStringArray = OS.get_cmdline_user_args()
	for propios: Dictionary in NIVELES:
		if not elegidos.is_empty() and propios["nombre"] not in elegidos:
			continue
		var datos: Dictionary = propios
		for otro: Dictionary in NIVELES:
			if otro["nombre"] == propios.get("copia"):
				datos = otro.merged({"fondo": otro["escena"]}).merged(propios, true)
		var mapa: PackedStringArray = datos["mapa"]
		if not _comprobar_mapa(mapa, datos["nombre"]):
			codigo = 1
			continue
		var raiz: Node2D = _crear_nivel(datos, tileset)
		var escena: PackedScene = PackedScene.new()
		var error: Error = escena.pack(raiz)
		if error == OK:
			error = ResourceSaver.save(escena, datos["escena"])
		print("Escena %s: %s" % [datos["escena"], error_string(error)])
		raiz.free()
		if error != OK:
			codigo = 1
	quit(codigo)


func _comprobar_mapa(mapa: PackedStringArray, nombre: String) -> bool:
	var ok: bool = true
	for y: int in mapa.size():
		if mapa[y].length() != mapa[0].length():
			printerr("%s, fila %d: mide %d y no %d" % [nombre, y, mapa[y].length(), mapa[0].length()])
			ok = false
		for x: int in mapa[y].length():
			var c: String = mapa[y][x]
			if c == "A" and _letra(mapa, Vector2i(x, y + 1)) != "|":
				printerr("%s: árbol en (%d,%d) sin tronco debajo" % [nombre, x, y])
				ok = false
			if c == "P" and (_letra(mapa, Vector2i(x + 1, y)) != "p" or _letra(mapa, Vector2i(x, y + 1)) != "Q" \
					or _letra(mapa, Vector2i(x + 1, y + 1)) != "q"):
				printerr("%s: tienda incompleta en (%d,%d) (debe ser Pp / Qq)" % [nombre, x, y])
				ok = false
	return ok


func _letra(mapa: PackedStringArray, celda: Vector2i) -> String:
	if celda.y < 0 or celda.y >= mapa.size() or celda.x < 0 or celda.x >= mapa[celda.y].length():
		return ""
	return mapa[celda.y][celda.x]


func _crear_tileset() -> TileSet:
	var tileset: TileSet = TileSet.new()
	tileset.tile_size = Vector2i(T, T)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)  # capa 1: Muros
	tileset.set_physics_layer_collision_mask(0, 0)
	var fuente: TileSetAtlasSource = TileSetAtlasSource.new()
	fuente.texture = load(RUTA_ATLAS)
	fuente.texture_region_size = Vector2i(T, T)
	tileset.add_source(fuente, 0)
	var mitad: float = T / 2.0
	var cuadrado: PackedVector2Array = [
		Vector2(-mitad, -mitad), Vector2(mitad, -mitad), Vector2(mitad, mitad), Vector2(-mitad, mitad),
	]
	var indices: Array[int] = []
	for i: int in Casilla.size():
		indices.append(i)
	for i: int in 16:
		indices.append(CAMINO_BASE + i)
		indices.append(AGUA_BASE + i)
	for i: int in indices:
		var coords: Vector2i = _coords_atlas(i)
		fuente.create_tile(coords)
		if i in BLOQUEAN or i >= AGUA_BASE:
			var datos: TileData = fuente.get_tile_data(coords, 0)
			datos.add_collision_polygon(0)
			datos.set_collision_polygon_points(0, 0, cuadrado)
	var error: Error = ResourceSaver.save(tileset, RUTA_TILESET)
	print("TileSet %s: %s" % [RUTA_TILESET, error_string(error)])
	return load(RUTA_TILESET)


func _coords_atlas(casilla: int) -> Vector2i:
	return Vector2i(casilla % COLUMNAS_ATLAS, casilla / COLUMNAS_ATLAS)


func _crear_nivel(datos: Dictionary, tileset: TileSet) -> Node2D:
	var mapa: PackedStringArray = datos["mapa"]
	var raiz: Node2D = Node2D.new()
	raiz.name = datos["nombre"]
	raiz.set_script(load(datos["script"]))

	var dibujo: String = String(datos.get("fondo", datos["escena"])).get_file().get_basename()
	if "L" in "".join(mapa):
		_lava(raiz, dibujo)
	var fondo: Sprite2D = Sprite2D.new()
	fondo.texture = load(RUTA_FONDOS % dibujo)
	fondo.centered = false
	_hijo(raiz, fondo, "Fondo", raiz)
	var suelo: TileMapLayer = _capa(raiz, "Suelo", tileset)
	var obstaculos: TileMapLayer = _capa(raiz, "Obstaculos", tileset)
	var hierba: TileMapLayer = _capa(raiz, "HierbaAlta", tileset) if "w" in "".join(mapa) else null
	var hielo: TileMapLayer = _capa(raiz, "Hielo", tileset) if "i" in "".join(mapa) else null
	var entidades: Node2D = _hijo(raiz, Node2D.new(), "Entidades", raiz)
	entidades.y_sort_enabled = true
	var primer_plano: Node2D = _hijo(raiz, Node2D.new(), "PrimerPlano", raiz)
	primer_plano.z_index = 6
	var puntos: Node2D = _hijo(raiz, Node2D.new(), "Puntos", raiz)
	var salidas: Node2D = _hijo(raiz, Node2D.new(), "Salidas", raiz)

	for y: int in mapa.size():
		for x: int in mapa[y].length():
			var c: String = mapa[y][x]
			var celda: Vector2i = Vector2i(x, y)
			suelo.set_cell(celda, 0, _coords_atlas(_casilla_suelo(mapa, celda)))
			if OBSTACULOS.has(c):
				obstaculos.set_cell(celda, 0, _coords_atlas(OBSTACULOS[c]))
			if c == "w":
				hierba.set_cell(celda, 0, _coords_atlas(Casilla.PASTO_2))
			if c == "i":
				hielo.set_cell(celda, 0, _coords_atlas(Casilla.PASTO_2))

	var jugador: Node2D = (load(ESCENA_JUGADOR) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	_hijo(entidades, jugador, "Jugador", raiz)
	jugador.position = _centro(datos["puntos"]["Inicio"][0])

	for nombre: String in datos["puntos"]:
		var punto: Array = datos["puntos"][nombre]
		var marcador: Marker2D = _hijo(puntos, Marker2D.new(), nombre, raiz)
		marcador.position = _centro(punto[0])
		marcador.set_meta(&"direccion", punto[1])

	for nombre: String in datos["salidas"]:
		var datos_salida: Array = datos["salidas"][nombre]
		var salida: Area2D = Area2D.new()
		salida.set_script(load(SCRIPT_SALIDA))
		salida.collision_layer = CAPA_SALIDAS
		salida.collision_mask = 0
		salida.monitoring = false
		_hijo(salidas, salida, nombre, raiz)
		salida.position = _centro(datos_salida[0])
		salida.set(&"destino", datos_salida[1])
		salida.set(&"punto_destino", StringName(datos_salida[2]))
		var ancho: int = datos_salida[3] if datos_salida.size() > 3 else 1
		_forma(salida, Vector2(T * ancho - 2, T - 2), raiz)

	# Dino-dots 2: nombre del nodo → [casilla, hoja de caminar, dirección, nombre que se ve].
	for nombre: String in datos.get("npcs", {}):
		var npc: Array = datos["npcs"][nombre]
		_npc(entidades, nombre, npc[0], RUTA_PERSONAJES % npc[1], raiz)
		var nodo: Node = entidades.get_node(nombre)
		nodo.set(&"direccion", npc[2])
		nodo.set(&"nombre", npc[3])

	# Techos (Hito 11): la parte alta de carpas y casas, recortada del dibujo (tests/herramientas/techos_dd2.py), va
	# encima del jugador; sus casillas son transitables y así se pasa por detrás.
	var techos: Array = datos.get("techos", [])
	for i: int in techos.size():
		var zona: Rect2i = techos[i]
		var techo: Sprite2D = Sprite2D.new()
		techo.texture = load(RUTA_FONDOS % (dibujo + "_techos"))
		techo.centered = false
		techo.region_enabled = true
		techo.region_rect = Rect2(zona.position * T, zona.size * T)
		techo.position = Vector2(zona.position * T)
		_hijo(primer_plano, techo, "Techo%d" % (i + 1), raiz)

	match datos["nombre"]:
		"Nivel0Prado":
			_entidades_nivel_0(entidades, raiz)
		"Nivel1Guanaco":
			_entidades_nivel_1(entidades, raiz)
		"Nivel2Tesos":
			_entidades_nivel_2(entidades, raiz)
		"Nivel3Ladera":
			_entidades_nivel_3(entidades, mapa, raiz)
		"Nivel4Cueva":
			_npc(entidades, "Albeiro", Vector2i(7, 1), "res://assets/sprites/personajes/albeiro.png", raiz)
			_brasas(raiz)
		"Nivel5Cima", "Nivel5Postgame":
			_entidades_nivel_5(entidades, raiz)
			_brasas(raiz)
	return raiz


## Nivel 0: el esqueleto con la bolsa, tendido junto al camino (ocupa 2 casillas).
func _entidades_nivel_0(entidades: Node2D, raiz: Node) -> void:
	var esqueleto: StaticBody2D = _interactuable(entidades, "Esqueleto", Vector2i(8, 5), raiz)
	esqueleto.position += Vector2(T / 2.0, 0)  # entre sus dos casillas
	_forma(esqueleto, Vector2(T * 2 - 2, T - 2), raiz)
	# 32x24: la base del dibujo queda en el borde inferior de la casilla.
	_sprite(esqueleto, "res://assets/sprites/mapas/objetos/esqueleto_bolsa.png", Vector2(0, -4), raiz)


## Nivel 1: Arthur y Josefina junto a sus tiendas, Steller en la salida norte y un cartel.
func _entidades_nivel_1(entidades: Node2D, raiz: Node) -> void:
	_npc(entidades, "Arthur", Vector2i(4, 4), "res://assets/sprites/personajes/arthur.png", raiz)
	_npc(entidades, "Josefina", Vector2i(10, 4), "res://assets/sprites/personajes/josefina.png", raiz)
	_npc(entidades, "Steller", Vector2i(7, 1), "res://assets/sprites/personajes/steller.png", raiz)
	var cartel: StaticBody2D = _interactuable(entidades, "Cartel", Vector2i(8, 1), raiz)
	_forma(cartel, Vector2(T - 2, T - 2), raiz)
	_sprite(cartel, "res://assets/sprites/mapas/objetos/cartel.png", Vector2(0, -0.5), raiz)


## Nivel 2: Josefina junto a su tienda, Albeiro junto a la charca, el Jefe Rosendo delante de
## sus 5 subordinados y la contraparte (escondida: su sprite depende del personaje elegido).
func _entidades_nivel_2(entidades: Node2D, raiz: Node) -> void:
	_npc(entidades, "Josefina", Vector2i(4, 4), "res://assets/sprites/personajes/josefina.png", raiz)
	_npc(entidades, "Albeiro", Vector2i(11, 4), "res://assets/sprites/personajes/albeiro.png", raiz)
	_npc(entidades, "Rosendo", Vector2i(7, 2), "res://assets/sprites/personajes/rosendo.png", raiz)
	for i: int in 5:
		_npc(entidades, "Subordinado%d" % (i + 1), Vector2i(5 + i, 1), "res://assets/sprites/personajes/subordinado.png", raiz)
	_npc(entidades, "Contraparte", Vector2i(-2, 5), "res://assets/sprites/personajes/mujer.png", raiz)


## Nivel 3: la contraparte y los amigos de Kelvin cierran los pasos; Kelvin y su Dracobeast
## están frente al fuego, que tapa el camino (nodo Fuego: las llamas y su muro).
func _entidades_nivel_3(entidades: Node2D, mapa: PackedStringArray, raiz: Node) -> void:
	_npc(entidades, "Josefina", Vector2i(4, 4), "res://assets/sprites/personajes/josefina.png", raiz)
	_npc(entidades, "Contraparte", Vector2i(7, 5), "res://assets/sprites/personajes/mujer.png", raiz)
	_npc(entidades, "Arthur", Vector2i(-2, 4), "res://assets/sprites/personajes/arthur.png", raiz)   # solo en el postgame
	_npc(entidades, "Lucia", Vector2i(6, 3), "res://assets/sprites/personajes/lucia.png", raiz)
	_npc(entidades, "Alfi", Vector2i(7, 3), "res://assets/sprites/personajes/alfi.png", raiz)
	_npc(entidades, "Kelvin", Vector2i(7, 2), "res://assets/sprites/personajes/kelvin.png", raiz)
	var dracobeast: StaticBody2D = _interactuable(entidades, "Dracobeast", Vector2i(8, 2), raiz)
	dracobeast.position += Vector2(T / 2.0, 0)  # entre sus dos casillas
	_forma(dracobeast, Vector2(T * 2 - 2, T - 2), raiz)
	_sprite(dracobeast, "res://assets/sprites/mapas/efectos/dracobeast.png", Vector2(2, -14), raiz)

	var fuego: Node2D = _hijo(entidades, Node2D.new(), "Fuego", raiz)
	fuego.y_sort_enabled = true
	var muro: StaticBody2D = _hijo(fuego, StaticBody2D.new(), "Muro", raiz)
	muro.collision_layer = 1
	muro.collision_mask = 0
	muro.position = _centro(Vector2i(7, 1))
	_forma(muro, Vector2(T * 5 - 2, T - 2), raiz)
	var llamas: Array[Vector2] = []
	for x: int in range(5, 10):
		llamas.append(Vector2(x * T + 4, 28))
		llamas.append(Vector2(x * T + 12, 31))
	for y: int in mapa.size():
		for x: int in mapa[y].length():
			if mapa[y][x] == "A":
				llamas.append_array([Vector2(x * T + 4, y * T + 13), Vector2(x * T + 11, y * T + 8), Vector2(x * T + 9, y * T + 20)])
	for objeto: Array in [["hoguera", Vector2(96, 32)], ["tronco_ardiendo", Vector2(146, 32)]]:
		var arde: Sprite2D = Sprite2D.new()
		arde.set_script(load(SCRIPT_LLAMA))
		arde.texture = load("res://assets/sprites/mapas/objetos/%s.png" % objeto[0])
		arde.offset = Vector2(0, -arde.texture.get_height() / 2.0)
		_hijo(fuego, arde, String(objeto[0]).to_pascal_case(), raiz)
		arde.position = objeto[1]
	for i: int in llamas.size():
		var llama: Sprite2D = Sprite2D.new()
		llama.set_script(load(SCRIPT_LLAMA))
		llama.texture = load("res://assets/sprites/mapas/efectos/llama.png")
		llama.hframes = 4
		llama.frame = i % 4
		llama.offset = Vector2(0, -8)
		_hijo(fuego, llama, "Llama%d" % (i + 1), raiz)
		llama.position = llamas[i]


## Nivel 5: SaberBeast y Mamuthus sobre sus rocas y Sekita mirándolos.
func _entidades_nivel_5(entidades: Node2D, raiz: Node) -> void:
	_npc(entidades, "Sekita", Vector2i(7, 4), "res://assets/sprites/personajes/sekita.png", raiz)
	for datos: Array in [["Saberbeast", Vector2(48, 64), true], ["Mamuthus", Vector2(192, 64), false]]:
		var bestia: Sprite2D = Sprite2D.new()
		bestia.texture = load("res://assets/sprites/mapas/efectos/%s.png" % String(datos[0]).to_lower())
		bestia.offset = Vector2(0, -bestia.texture.get_height() / 2.0)
		bestia.flip_h = datos[2]   # las dos miran hacia el camino
		_hijo(entidades, bestia, datos[0], raiz)
		bestia.position = datos[1]


## Lava animada: se ve por los huecos transparentes del fondo.
func _lava(raiz: Node, escena: String) -> void:
	var lava: Sprite2D = Sprite2D.new()
	lava.set_script(load(SCRIPT_LLAMA))
	lava.set(&"segundos_cuadro", 0.2)
	lava.texture = load("res://assets/sprites/mapas/efectos/lava_%s.png" % escena)
	lava.hframes = 8
	lava.centered = false
	_hijo(raiz, lava, "Lava", raiz)


## Chispas que suben despacio por toda la pantalla.
func _brasas(raiz: Node) -> void:
	var brasas: CPUParticles2D = CPUParticles2D.new()
	brasas.amount = 22
	brasas.lifetime = 5.0
	brasas.preprocess = 5.0
	brasas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	brasas.emission_rect_extents = Vector2(120, 70)
	brasas.direction = Vector2.UP
	brasas.spread = 25.0
	brasas.gravity = Vector2.ZERO
	brasas.initial_velocity_min = 6.0
	brasas.initial_velocity_max = 14.0
	brasas.color = Color("#FFA03C")
	_hijo(raiz, brasas, "Brasas", raiz)
	brasas.position = Vector2(120, 100)


func _npc(entidades: Node2D, nombre: String, celda: Vector2i, textura: String, raiz: Node) -> void:
	var npc: Node2D = (load(ESCENA_NPC) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	_hijo(entidades, npc, nombre, raiz)
	npc.position = _centro(celda)
	npc.set(&"textura", load(textura))
	npc.set(&"direccion", Vector2i.DOWN)
	var quien: String = nombre.rstrip("12345")
	npc.set(&"nombre", NOMBRES.get(quien, quien))
	# También en el Sprite, para que el NPC se vea en el editor.
	(npc.get_node("Sprite") as Sprite2D).texture = load(textura)


func _interactuable(entidades: Node2D, nombre: String, celda: Vector2i, raiz: Node) -> StaticBody2D:
	var cuerpo: StaticBody2D = StaticBody2D.new()
	cuerpo.set_script(load(SCRIPT_INTERACTUABLE))
	cuerpo.collision_layer = CAPA_INTERACTUABLES
	cuerpo.collision_mask = 0
	_hijo(entidades, cuerpo, nombre, raiz)
	cuerpo.position = _centro(celda)
	return cuerpo


func _sprite(padre: Node, textura: String, desplazamiento: Vector2, raiz: Node) -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load(textura)
	sprite.offset = desplazamiento
	_hijo(padre, sprite, "Sprite", raiz)


## Casilla de suelo: camino y agua eligen la variante según sus vecinos; el pasto alterna 2 dibujos.
func _casilla_suelo(mapa: PackedStringArray, celda: Vector2i) -> int:
	var c: String = mapa[celda.y][celda.x]
	if c in CAMINO:
		return CAMINO_BASE + _mascara(mapa, celda, CAMINO, true)
	if c == "~":
		return AGUA_BASE + _mascara(mapa, celda, "~", false)
	if SUELO.has(c):
		return SUELO[c]
	return Casilla.PASTO if (celda.x * 7 + celda.y * 13) % 5 != 0 else Casilla.PASTO_2


## Bits de los vecinos del mismo tipo. Fuera del mapa cuenta como `fuera` (el camino sigue).
func _mascara(mapa: PackedStringArray, celda: Vector2i, tipos: String, fuera: bool) -> int:
	var mascara: int = 0
	for i: int in VECINOS.size():
		var letra: String = _letra(mapa, celda + VECINOS[i])
		var igual: bool = fuera if letra == "" else letra in tipos
		if igual:
			mascara |= 1 << i
	return mascara


func _capa(raiz: Node, nombre: String, tileset: TileSet) -> TileMapLayer:
	var capa: TileMapLayer = TileMapLayer.new()
	capa.tile_set = tileset
	capa.visible = false
	return _hijo(raiz, capa, nombre, raiz)


func _forma(padre: Node, tam: Vector2, raiz: Node) -> void:
	var forma: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = tam
	forma.shape = rect
	_hijo(padre, forma, "Forma", raiz)


func _hijo(padre: Node, nodo: Node, nombre: String, raiz: Node) -> Node:
	nodo.name = nombre
	padre.add_child(nodo)
	nodo.owner = raiz
	return nodo


func _centro(celda: Vector2i) -> Vector2:
	return Vector2(celda * T) + Vector2.ONE * (T / 2.0)
