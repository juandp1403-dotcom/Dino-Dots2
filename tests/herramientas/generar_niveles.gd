extends SceneTree
## Herramienta: genera el TileSet del prado y las escenas de los niveles a partir de sus
## mapas en texto.
## Uso (desde la raíz):  godot --headless --path . -s res://tests/herramientas/generar_niveles.gd [-- Nombre ...]
## Con nombres después de `--`, solo genera esos niveles (p. ej. `-- Velecium Deshielo`).
## OJO: sobrescribe assets/sprites/tiles/prado.tres y las escenas de scenes/niveles/
## (los cambios hechos a mano en el editor se pierden). Ejecutar antes `godot --headless --import`.
## Las casillas solo ponen las colisiones: en el juego se ve el fondo de Gemini (mapas_dd2.py / mapas_hd_dd2.py).

const RUTA_ATLAS: String = "res://assets/sprites/tiles/prado.png"
const RUTA_TILESET: String = "res://assets/sprites/tiles/prado.tres"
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
## Capítulo 3, los ríos (Hito 13).
const RUTA_PUERTO_JUNCO: String = "res://scenes/niveles/puerto_junco.tscn"
const RUTA_PUERTO_CARPA_RUFINA: String = "res://scenes/niveles/puerto_carpa_rufina.tscn"
const RUTA_PUERTO_CARPA_HARRY: String = "res://scenes/niveles/puerto_carpa_harry.tscn"
const RUTA_PUERTO_CABANA_REMO: String = "res://scenes/niveles/puerto_cabana_remo.tscn"
const RUTA_ALDEA_TRES_RIOS: String = "res://scenes/niveles/aldea_tres_rios.tscn"
const RUTA_TRES_RIOS_CARPA_RUFINA: String = "res://scenes/niveles/tres_rios_carpa_rufina.tscn"
const RUTA_TRES_RIOS_CARPA_HARRY: String = "res://scenes/niveles/tres_rios_carpa_harry.tscn"
const RUTA_RIO_GRANDE: String = "res://scenes/niveles/rio_grande.tscn"
const RUTA_PANTANO: String = "res://scenes/niveles/pantano_relampago.tscn"
const RUTA_BOCA_LAGO: String = "res://scenes/niveles/boca_gran_lago.tscn"
const RUTA_PIRAMIDE: String = "res://scenes/niveles/piramide_lago.tscn"
const RUTA_LAGO_CUMBRE: String = "res://scenes/niveles/lago_cumbre.tscn"
const RUTA_CIMA_HELADA: String = "res://scenes/niveles/cima_helada.tscn"
const RUTA_BOSQUE_ENCANTADO: String = "res://scenes/niveles/bosque_encantado.tscn"
const RUTA_PANTANO_CARPA_RUFINA: String = "res://scenes/niveles/pantano_carpa_rufina.tscn"
const RUTA_PANTANO_CARPA_HARRY: String = "res://scenes/niveles/pantano_carpa_harry.tscn"
const RUTA_DUNAS: String = "res://scenes/niveles/dunas_blancas.tscn"
const RUTA_OASIS: String = "res://scenes/niveles/oasis_hueso.tscn"
const RUTA_OASIS_CARPA_RUFINA: String = "res://scenes/niveles/oasis_carpa_rufina.tscn"
const RUTA_OASIS_CARPA_HARRY: String = "res://scenes/niveles/oasis_carpa_harry.tscn"
const RUTA_CANON: String = "res://scenes/niveles/canon_huesos.tscn"
const RUTA_FORJA: String = "res://scenes/niveles/forja_obsidiana.tscn"
const RUTA_FORJA_CARPA_RUFINA: String = "res://scenes/niveles/forja_carpa_rufina.tscn"
const RUTA_FORJA_CARPA_HARRY: String = "res://scenes/niveles/forja_carpa_harry.tscn"
const RUTA_CAMPOS_CENIZA: String = "res://scenes/niveles/campos_de_ceniza.tscn"
const RUTA_TERMAS: String = "res://scenes/niveles/termas_del_vapor.tscn"
const RUTA_RISCO_FUMAROLAS: String = "res://scenes/niveles/risco_fumarolas.tscn"
const RUTA_CIUDAD_CENIZA: String = "res://scenes/niveles/ciudad_ceniza.tscn"
const RUTA_SUBIDA_TOVA: String = "res://scenes/niveles/subida_tova.tscn"
const RUTA_CRATER_TOVA: String = "res://scenes/niveles/crater_tova.tscn"
const RUTA_PUEBLO_ESPEJISMO: String = "res://scenes/niveles/pueblo_espejismo.tscn"
const RUTA_CAMINO_ALTO: String = "res://scenes/niveles/camino_alto.tscn"
const RUTA_CIMA_GEMAS: String = "res://scenes/niveles/cima_de_las_gemas.tscn"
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
const SCRIPT_SALIDA: String = "res://scripts/entidades/salida.gd"
const SCRIPT_LLAMA: String = "res://scripts/entidades/llama.gd"
## Nombre que se ve al hablar, si no es el del nodo.
const NOMBRES: Dictionary[String, String] = {}
const RUTA_FONDOS: String = "res://assets/sprites/mapas/%s.png"
const T: int = 16
const COLUMNAS_ATLAS: int = 8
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
##   a agua (solo se cruza montado en un dino acuático; capa Agua)   d agua profunda (igual, y salen salvajes)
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
	# --- Dino-dots 2 · Capítulo 1: la tundra (mundo.md 8.1 y 8) ---
	{
		"nombre": "Velecium",
		"escena": RUTA_VELECIUM,
		"script": "res://scripts/niveles/velecium.gd",
		# Ladera nevada: la cueva del jugador (puerta en 8-9,4), la tienda del profesor (puerta en 20-21,12),
		# la hoguera casi apagada (13-16,10-11) y el camino que baja al Deshielo (14-15,19).
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMM..MMMMMM.MMMMM...MMMMM",
			"MMMMMMMM..MM.............MMMMM",
			"MMMMMMMM..............M..MMMMM",
			"MM..................MMMMMMMMMM",
			"MMMM...............MMMMMMMMMMM",
			"MM...........MMMM..MMMMMMMMMMM",
			"MM...........MMMM..MMMMMMMMMMM",
			"MMMM...............M..MMMMMMMM",
			"MMMM....................MMMMMM",
			"MMMM........................MM",
			"MMMMMM..................MMMMMM",
			"MMMMMMMMMMMMMM.........MMMMMMM",
			"MMMMMMMMMMMMMM......MMMMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(9, 5), Vector2i.DOWN],
			"Cueva": [Vector2i(9, 5), Vector2i.DOWN],
			"Tienda": [Vector2i(20, 13), Vector2i.DOWN],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
			# La vuelta a casa (Hito 28): el vuelo baja junto a la hoguera, delante de la madre.
			"Hoguera": [Vector2i(17, 13), Vector2i.DOWN],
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
			# Solo mientras llama con señales de humo (velecium.gd); si no, está en la cueva.
			"Madre": [Vector2i(17, 11), "madre", Vector2i.LEFT, "Madre"],
		},
		# La punta de la yurta grande (tests/herramientas/techos_dd2.py): encima del jugador.
		"techos": [Rect2i(20, 7, 5, 1)],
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
			"TipoRaro": [Vector2i(11, 4), "tipo_raro", Vector2i.DOWN, "Tipo raro"],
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMM............MMMMMMMM",
			"MMMMM.....wwwwwwwwww.MMMMMMMMM",
			"MMMMMMM...wwwwwwwwwwMMMMMMMMMM",
			"MMMMMMMMM...ww..ww..MMMMMMMMMM",
			"MMMMMMMMM...ww..ww..MMMMMMMMMM",
			"MMMMMMMMM...........MMMMMMMMMM",
			"MMMMMMMMMMM.............MMMMMM",
			"MMMM....MMM...................",
			"MMMM....MMM...................",
			"MMMMwwww..........wwww......MM",
			"MMMMwwww..........wwwwMMMMMMMM",
			"MMMMwwwwwwww....wwww.MMMMMMMMM",
			"MMMMwwwwwwww....wwwwMMMMMMMMMM",
			"MMMMMMwwwwMM....ww.MMMMMMMMMMM",
			"MMMMMMwwwwMM....wwMMMMMMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
		# Las puntas de las dos yurtas (tests/herramientas/techos_dd2.py): encima del jugador.
		"techos": [Rect2i(4, 4, 5, 2), Rect2i(20, 3, 4, 2)],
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMMMMMMMMMMMMMM..MMMMM",
			"MMMMMMMMMMMMM...MMMMMM...MMMMM",
			"MM.MMMMMMMM.............MMMMMM",
			"MM.MMMMMMM.........M...MMMMMMM",
			"MM.MMMMM.............M.MMMMMMM",
			"MM.....................MMMMMMM",
			"MMM........................MMM",
			".......MMMM...............MMMM",
			"...M...MMMM...............MMMM",
			"M.MM....................MMMMMM",
			"MMMM.MM................MMMMMMM",
			"MMMMMMMMM..............MMMMMMM",
			"MMMMMMMMM...................MM",
			"MMMMMMMMM...M...........MMMMMM",
			"MMMMMMM...MMMMM.MMMMM...MMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
		# El arco de colmillos y las puntas de las carpas (tests/herramientas/techos_dd2.py): encima del jugador.
		"techos": [Rect2i(19, 4, 3, 2), Rect2i(4, 4, 3, 1), Rect2i(23, 4, 4, 2), Rect2i(23, 11, 5, 1), Rect2i(4, 12, 4, 2)],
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
		# La parte alta de las rocas sobre el hielo (tests/herramientas/techos_dd2.py): por delante de quien pasa
		# justo encima de ellas; son "vallas", no se vuelven transparentes.
		"vallas": [Rect2i(8, 6, 2, 1), Rect2i(12, 10, 2, 1), Rect2i(20, 8, 2, 1), Rect2i(6, 12, 2, 1)],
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMMM..............MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMMMMMM......MMMMMMMMMMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MMMMMMMMMMMM.......MMMMMMMMMMM",
			"MMMMMMMMMMMM.......MMMMMMMMMMM",
			"MMMMMMMwwwww.....MMMMMMMMMMMMM",
			"MMMMMMwwwwwww....MMMMMMMMMMMMM",
			"MMMMMMwwwwwwww.......MMMMMMMMM",
			"MMMMMMMMMMwwww....wwwwwwMMMMMM",
			"MMMMMMMMMM......wwwwwwwwwMMMMM",
			"MMMMMMMMMM.......wwwwwwwMMMMMM",
			"MMMMMMMMMM............MMMMMMMM",
			"MMMMMMMMMMM..........MMMMMMMMM",
			"MMMMMMMMMMM..........MMMMMMMMM",
			"MMMMMMMMMM...........MMMMMMMMM",
			"MMMMMMMMMM........MMMMMMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MM........MMMM..MMMM........MM",
			"MM........MMMM..MMMM........MM",
			"MM.M......MMMM..MMMM..........",
			"MMM.........................MM",
			"MMM.....MMMMM...............MM",
			"MMMMMMM.M...M.........MMMMM.MM",
			"MMMMM.M..MM.....MMMMMMMM.MM.MM",
			"MMMMM....MM.MM..M....MMM.MMMMM",
			"MMM.........MM............MMMM",
			"MMM...MMMM.MM...MMMMMMM...MMMM",
			"MMM..M....MMM...MMMMMMM.MMMMMM",
			"MMM..M....M.....MMMMMMM.MMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MM....MMM............MMM.....M",
			"MMMM..MMM............MMM..MM.M",
			"MM...........................M",
			"MMMM..MMM............MMM.....M",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MMMMMMMMMMMMM.....MMMMMMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
		# La baranda del borde sur de las dos plataformas (tests/herramientas/techos_dd2.py): por delante de quien
		# camina junto a ella; son "vallas", no se vuelven transparentes.
		"vallas": [Rect2i(1, 10, 6, 1), Rect2i(23, 10, 6, 1)],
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
			"MMMM..............MMMMMMMMMMMM",
			"MMMM........MM....MMMMwwMMMMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
		# (22-25,11-13) bajan a una repisa; en su borde (27,13) hay una estaca con una liana que cuelga al barranco:
		# por ella se baja al Bosque Hondo (cerrado hasta vencer a Aira; refugio_risco.gd anima la bajada y la
		# subida). Más allá, el barranco y la vista de la montaña
		# de la cima helada. Sin helechos: es un pueblo. Las puntas de las carpas son techos (se pasa por detrás);
		# las tres cuevas y las dos carpas están abiertas y tienen interior.
		"mapa": [
			"MMMMM...MMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMMMMMMMMMMMMMMMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMM...MMMMMMMMMMMMMMMMMMMMMMM",
			"MMMMM..MMMM.MMMMM.MMMMM.MMMMMM",
			"MMMMMM.....................MMM",
			"MMMM.......................MMM",
			"MMMM...MM..................MMM",
			"MMMMMMMMMMMMM............MMMMM",
			"MMMMMMMMMMMMMM....M......MMMMM",
			"MMMM..M..M.MMM..M..........MMM",
			"MM.M........MM...MMMMMMMMMMMMM",
			"MM...MMMM........MMMMMMMMMMMMM",
			"MM...MM..........MMMMMMMMMMMMM",
			"MMMM...MMMMM.....MMMMMMMMMMMMM",
			"MMMMM...MMMMMM...MMMMMMMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 18), Vector2i.UP],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
			"Escalera": [Vector2i(6, 1), Vector2i.DOWN],
			"Este": [Vector2i(25, 13), Vector2i.LEFT],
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
			"SalidaEste": [Vector2i(26, 13), RUTA_BOSQUE_HONDO_1, "Oeste"],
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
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
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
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
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMMMMMMMM..MMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMM....MMMMMMMMM",
			"MMMMMMMMMMMMMMM......MMM.MMMMM",
			"MMMMMMMMMMMMMMM.....MMM..MMMMM",
			".........MMMMMM.............MM",
			"...................MMM......MM",
			"MMMM...............MMM....MMMM",
			"MMMM......................MMMM",
			"MMMMwwwwwwww...........MMMMMMM",
			"MMMMwwwwwwwwww.......MMMMMMMMM",
			"MMM.wwwwwwwwww......MMMMM...MM",
			"MMM.wwwwwwwwww......MM......MM",
			"MMM.wwwwwwwwww...........MMMMM",
			"MMMMwwwwwwwwww...........MMMMM",
			"MMMMM.wwwwwwww..........MMMMMM",
			"MMMM..wwwwww........MMMMMMMMMM",
			"MMMMMMMMMMM........MMMMMMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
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
			"Terron": [Vector2i(22, 7), "terron", Vector2i.LEFT, "Terrón"],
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
		# El río (20-29,5-18) se pierde en la niebla blanca del Bosque encantado (24-29,5-13): hasta el 6.º líder no se
		# pasa (muros bajo la niebla); luego la niebla se levanta y, en un dino de Agua desde la orilla (24,13), el río
		# sale por la derecha (29,13-18) al Bosque encantado. Los árboles gigantes, sus raíces, las rocas y el tronco
		# caído de abajo tapan el paso.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMM.MMMM.......MMMMMMMMMMM",
			"MMMM....www...MMMMMMMMMMMMMMMM",
			"MMMMM...wwww..MMMMMMaaMMMMMMMM",
			"MMMMM.wwwwww....wwMMaaaaMMMMMM",
			"MMM...wwwwww....wwMMaaaMMMMMMM",
			"MM..wwwwwwwwww.....MMaaaaMMMMM",
			"MM..wwwwwwwwww......MMaaaaMMMM",
			"MMMMwwwwwwww....wwwwwMMaaaaMMM",
			"MMMMwwwwwwww....wwwwwMMMaaaaMM",
			"MMMM..wwwwww..wwwwwwww..MaaaaM",
			"MMMM..wwwwww..wwwwwwww...aaaaa",
			"MMMMMM....MM..wwwwwwwwww.Maaaa",
			"MMMMMM....MM..wwwwwwwww..Maaaa",
			"MMMM............wwwwww..MMMaaa",
			"MMMMMMMMMMMM....wwwwww..MMMaaa",
			"MMMMMMMMMMMM...........MMMMaaa",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(13, 1), Vector2i.DOWN],
			"Norte": [Vector2i(13, 1), Vector2i.DOWN],
			"Sur": [Vector2i(13, 18), Vector2i.UP],
			"Este": [Vector2i(28, 15), Vector2i.LEFT],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(13, 0), RUTA_BOSQUE_HONDO_1, "Sur"],
			"SalidaNorte2": [Vector2i(14, 0), RUTA_BOSQUE_HONDO_1, "Sur"],
			"SalidaSur": [Vector2i(13, 19), RUTA_PUERTO_JUNCO, "Norte"],
			"SalidaSur2": [Vector2i(14, 19), RUTA_PUERTO_JUNCO, "Norte"],
			"SalidaEste1": [Vector2i(29, 13), RUTA_BOSQUE_ENCANTADO, "Oeste"],
			"SalidaEste2": [Vector2i(29, 14), RUTA_BOSQUE_ENCANTADO, "Oeste"],
			"SalidaEste3": [Vector2i(29, 15), RUTA_BOSQUE_ENCANTADO, "Oeste"],
			"SalidaEste4": [Vector2i(29, 16), RUTA_BOSQUE_ENCANTADO, "Oeste"],
			"SalidaEste5": [Vector2i(29, 17), RUTA_BOSQUE_ENCANTADO, "Oeste"],
			"SalidaEste6": [Vector2i(29, 18), RUTA_BOSQUE_ENCANTADO, "Oeste"],
		},
		"npcs": {
			"Nina": [Vector2i(15, 7), "nina_del_bosque", Vector2i.LEFT, "Niña del bosque"],
			"Recolectora": [Vector2i(22, 13), "recolectora", Vector2i.LEFT, "Recolectora"],
		},
	},
	{
		"nombre": "PuertoJunco",
		"escena": RUTA_PUERTO_JUNCO,
		"script": "res://scripts/niveles/puerto_junco.gd",
		# Puerto Junco (mundo.md 10, mapa 1): el camino baja del Bosque Hondo (13-15,0) entre dos parches de juncos
		# (8-11 y 17-23, filas 4-6) hasta el pueblo de cabañas sobre pilotes: la carpa de juncos blancos y telas
		# rojas de Rufina (3-7,7-10), la cabaña del barquero (8-12,7-10) y la carpa verde de conchas de Harry
		# (20-24,7-10); en medio, los tendederos de redes vacías y una fogata. La pasarela de tablones (fila 12)
		# cruza el pueblo; a la izquierda acaba en un poste y unos juncos altos cierran el sendero; por la derecha sigue río abajo, hacia Aldea Tres Ríos. El muelle (14-15,13-17) baja al río: a la izquierda, la balsa de troncos de la Niña; al
		# final, la balsa de conchas de Don Cambalache (16-18,17). Las tres casas están abiertas.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMMMMMM......MMMMMMMMMMMM",
			"MMMMMMMM..........MMMMMMMMMMMM",
			"MMMMMMMMwwww.....wwwwwww.MMMMM",
			"MMMMMMMMwwww.....wwwwwww.MMMMM",
			"MMMMMMMMMMMMM....wwwwwww..MMMM",
			"MMMMMMMMMMMMM.......MMMMM..MMM",
			"MMMMMMMMMMMMM...MMMMMMMMM..MMM",
			"MMMMMMMMMMMMM...MMMMMMMMM..MMM",
			"MMMM..MMMM.MM....MMMM..M..MMMM",
			"MMM.....MM.MM......M.......MMM",
			"MMM...........................",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMMaaa..aaaaaaaMMMMMMM",
			"MMMMMMaaaaaa....MaMMMaaaMMMMMM",
			"MMMMMaaaaaaa....MMMMMMMaaaaaMM",
			"aaaaaaaaaaaaaa......MMMaaaaaaa",
			"aaaaaaaaaaaaaaaaaMMMMMMaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 1), Vector2i.DOWN],
			"Norte": [Vector2i(14, 1), Vector2i.DOWN],
			"Este": [Vector2i(28, 12), Vector2i.LEFT],
			"JuntoRufina": [Vector2i(6, 11), Vector2i.LEFT],
			"CarpaRufina": [Vector2i(5, 11), Vector2i.DOWN],
			"CabanaRemo": [Vector2i(10, 11), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(22, 11), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(13, 0), RUTA_BOSQUE_HONDO_2, "Sur"],
			"SalidaNorte2": [Vector2i(14, 0), RUTA_BOSQUE_HONDO_2, "Sur"],
			"SalidaNorte3": [Vector2i(15, 0), RUTA_BOSQUE_HONDO_2, "Sur"],
			"SalidaEste": [Vector2i(29, 12), RUTA_ALDEA_TRES_RIOS, "Oeste"],
			"PuertaRufina": [Vector2i(4, 10), RUTA_PUERTO_CARPA_RUFINA, "Sur"],
			"PuertaRufina2": [Vector2i(5, 10), RUTA_PUERTO_CARPA_RUFINA, "Sur"],
			"PuertaRemo": [Vector2i(10, 10), RUTA_PUERTO_CABANA_REMO, "Sur"],
			"PuertaHarry": [Vector2i(21, 10), RUTA_PUERTO_CARPA_HARRY, "Sur"],
			"PuertaHarry2": [Vector2i(22, 10), RUTA_PUERTO_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(7, 11), "rufina_rio", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(24, 11), "harry_rio", Vector2i.DOWN, "Harry"],
			"Vendedora": [Vector2i(17, 11), "vendedora_de_pescado", Vector2i.DOWN, "Vendedora"],
			"Pescador": [Vector2i(26, 11), "pescador_del_muelle", Vector2i.DOWN, "Pescador"],
			"Nina": [Vector2i(13, 16), "nina_de_las_balsas", Vector2i.RIGHT, "Niña de las balsas"],
			"Cambalache": [Vector2i(19, 17), "don_cambalache", Vector2i.LEFT, "Don Cambalache"],
			"Rival": [Vector2i(15, 15), "rival_chico", Vector2i.UP, "Rival"],
		},
		# La baranda de postes y cuerda del borde de la pasarela (tests/herramientas/techos_dd2.py, solo sus
		# píxeles): va por delante de quien camina por la fila 12; el hueco del muelle (14-15) no tiene cuerda.
		"vallas": [Rect2i(3, 12, 27, 1)],
	},
	{
		"nombre": "PuertoCarpaRufina",
		"escena": RUTA_PUERTO_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_rio",
		# La carpa de juncos blancos y telas rojas de Rufina: esteras con mantas rojas (1-5,4-7), mesa con mortero
		# y conchas (10-13,3-5), ventana redonda al río (7-8,2), cestas y vasijas; la cortina roja abajo (6-8,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM....MMMMM",
			"MMMMMM....MMMMM",
			"MMMMM.......MMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_PUERTO_JUNCO, "CarpaRufina", 3],
		},
	},
	{
		"nombre": "PuertoCarpaHarry",
		"escena": RUTA_PUERTO_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_bosque",
		# La carpa verde de Harry en el puerto: la misma carpa-almacén de hojas enceradas que lleva a todas partes.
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
			"Salida": [Vector2i(7, 9), RUTA_PUERTO_JUNCO, "CarpaHarry", 3],
		},
	},
	{
		"nombre": "PuertoCabanaRemo",
		"escena": RUTA_PUERTO_CABANA_REMO,
		"script": "res://scripts/niveles/puerto_cabana_remo.gd",
		"fondo": "cabana_remo",
		# La cabaña del Abuelo Remo sobre pilotes: hamaca de red (1-4,3-5), remos de hueso tallados en la pared
		# (6-8,1-2 y 9-10,2-3), el nido con tres huevos de dino (6-8,3), la canoa a medio tallar (10-13,3-6), el
		# fogón apagado (5-6,5-6), nasas, cuerdas y vasijas; la puerta abierta abajo (6-8,9).
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM....MMMMM",
			"MMMM......MMMMM",
			"MM.........MMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_PUERTO_JUNCO, "CabanaRemo", 3],
		},
		"npcs": {
			"Remo": [Vector2i(9, 4), "abuelo_remo", Vector2i.DOWN, "Abuelo Remo"],
		},
	},
	{
		"nombre": "AldeaTresRios",
		"escena": RUTA_ALDEA_TRES_RIOS,
		"script": "res://scripts/niveles/aldea_tres_rios.gd",
		# Aldea Tres Ríos (mundo.md 10, mapa 2): tres ríos se juntan en una laguna. Arriba, la cabaña grande de
		# Caudal (12-17,1-4) entre dos cabañas sobre pilotes; dos puentes de tablones cruzan los arroyos hasta la
		# orilla de en medio. En la laguna, la plataforma de combate de la tribu (13-17,10-12), unida a las dos
		# orillas por una pasarela (fila 10) que sigue a la izquierda hacia Puerto Junco. Abajo a la izquierda, la
		# carpa de juncos de Rufina (2-6,11-14); a la derecha, la carpa verde de Harry (23-27,11-14). Canoas y balsas
		# amarradas y juncos altos en las dos orillas de abajo (los parches de hierba). Abajo, entre las balsas, el
		# río sigue hacia el Río Grande (agua: solo montado en un dino acuático). El agua (a) es solo la del dibujo:
		# alrededor de las canoas y de la plataforma y el río de abajo; las dos balsas se pisan y desde ellas, o
		# desde la orilla, se monta mirando al río.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMM..MMMMMMMM.MMMMMMMMMM",
			"MMMMMMMMM..MMMMMMM..MMMMMMMMMM",
			"MMMMMMMMMM.........MMMM.MMMMMM",
			"MMMMM...................MMMMMM",
			"MMMMM...MMMM.....MMMMM...MMMMM",
			"MMMMM....MMMMMMMMMMMM....MMMMM",
			"..MMMMM..MMMMMMMMMMMM....MM.MM",
			"..............................",
			".MMMMM..MMMMM.....MMM....M....",
			"wwMMMMM.MaaaM.....aaa...MMMM..",
			"wwMMMMM.Maaaaaaaaaaaa..MMMMM.w",
			"wwMM..M.MMMaaaaaaaMMM.MM..MMww",
			"wwMM.....MMMaaaaaMMMM.....MMww",
			"wwwwwww.....aaaaaa....wwwwwwww",
			"wwwwwww.....aaaaa.....wwwwwwww",
			"wwwwwww....aaaaaaa....wwwwwwww",
			"MMMMMM....M......MMMM.MMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 10), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 10), Vector2i.RIGHT],
			"JuntoRufina": [Vector2i(7, 11), Vector2i.LEFT],
			"CarpaRufina": [Vector2i(4, 15), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(24, 15), Vector2i.DOWN],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 10), RUTA_PUERTO_JUNCO, "Este"],
			"SalidaSur": [Vector2i(14, 19), RUTA_RIO_GRANDE, "Norte", 5],
			"PuertaRufina": [Vector2i(4, 14), RUTA_TRES_RIOS_CARPA_RUFINA, "Sur"],
			"PuertaRufina2": [Vector2i(5, 14), RUTA_TRES_RIOS_CARPA_RUFINA, "Sur"],
			"PuertaHarry": [Vector2i(24, 14), RUTA_TRES_RIOS_CARPA_HARRY, "Sur"],
			"PuertaHarry2": [Vector2i(25, 14), RUTA_TRES_RIOS_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(6, 11), "rufina_rio", Vector2i.RIGHT, "Rufina"],
			"Harry": [Vector2i(22, 13), "harry_rio", Vector2i.LEFT, "Harry"],
			"Nino": [Vector2i(8, 8), "nino_de_la_aldea", Vector2i.RIGHT, "Niño de la aldea"],
			"Tejedor": [Vector2i(24, 8), "tejedor_de_redes", Vector2i.DOWN, "Tejedor de redes"],
			"Platillo": [Vector2i(7, 9), "platillo", Vector2i.DOWN, "Platillo"],
			"Cascabel": [Vector2i(13, 12), "cascabel", Vector2i.UP, "Cascabel"],
			"Bombo": [Vector2i(15, 11), "bombo", Vector2i.DOWN, "Bombo"],
			"Caudal": [Vector2i(22, 9), "caudal", Vector2i.LEFT, "Caudal"],
			"Guerrero": [Vector2i(13, 12), "guerrero_del_rio", Vector2i.UP, "Guerrero del río"],
			"Guerrera": [Vector2i(17, 12), "guerrera_del_rio", Vector2i.UP, "Guerrera del río"],
		},
	},
	{
		"nombre": "RioGrande",
		"escena": RUTA_RIO_GRANDE,
		"script": "res://scripts/niveles/rio_grande.gd",
		# Río Grande (mundo.md 10, mapa 3): no es un pueblo; se recorre montado en un dino acuático. Baja de Aldea
		# Tres Ríos por el arroyo de arriba (14-16,0) y se ensancha entre orillas de juncos: dos balsas amarradas
		# (11-14,4 y 20-23,7-8), la isla de juncos del centro (12-18,9-12) y otra pequeña (20-25,12-13). Abajo a la
		# izquierda, en el Gran Lago, la isla de la pirámide (0-10,13-18) con las canoas de sus guardianes
		# (10-15,15-19): no se desembarca ahí. El agua oscura (d) es profunda: ahí salen los dinos de agua. Por
		# abajo (14-20,19) el río sigue hacia el Pantano Relámpago.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMM.....aaaaa.....MMMMMMM",
			"MMMMMMM....MMMMaaa...a..MMMMMM",
			"MMMMMwwww.aMMMaaaaaaa....MMMMM",
			"MMMMwwwww.adddaaaaaaaa....MMMM",
			"wwwwwwwww.adddaaaaaaaMMM..MMMM",
			"wwwwwwwM.aadddMMMMMaMMMM..MMMM",
			"wwwwww.aaddddMMwwwwdddddddMMMM",
			"wwM...adddddaMMwwwwdddddddMMMM",
			"dddddddddddd...wwwwddddMMaMMMM",
			"ddddddddddddMM....MaawwwwaMMMM",
			"aaaaMMMMddddaaaaaaaa..M..aMMMM",
			"MMMMMMMMMMaaaaaadddddaaaaaMMMM",
			"MMMMMMMMMMMaaMaadddddaawwwMMMM",
			"MMMMMMMMMMMMMMMMdddddawwwwwMMw",
			"MMMMMMMMMMMMMMMMaaaaawwwwwwwww",
			"MMMMMMMMMMMMMMaaaaaaawwwwwwwww",
			"MMMMMMMMMMMMMMaaaaaaawwwwwwwww",
		],
		"puntos": {
			"Inicio": [Vector2i(15, 1), Vector2i.DOWN],
			"Norte": [Vector2i(15, 1), Vector2i.DOWN],
			"Sur": [Vector2i(17, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(15, 0), RUTA_ALDEA_TRES_RIOS, "Sur", 3],
			"SalidaSur": [Vector2i(17, 19), RUTA_BOCA_LAGO, "Norte", 7],
		},
		"npcs": {
			"Remera": [Vector2i(12, 4), "remera", Vector2i.UP, "Remera de canoa"],
			"Pescador": [Vector2i(21, 7), "pescador_del_muelle", Vector2i.LEFT, "Pescador"],
			"Chaman": [Vector2i(17, 12), "chaman_de_la_tormenta", Vector2i.LEFT, "Chamán de la tormenta"],
			"Remera2": [Vector2i(24, 13), "remera", Vector2i.LEFT, "Remera de canoa"],
		},
	},
	{
		"nombre": "BocaGranLago",
		"escena": RUTA_BOCA_LAGO,
		"script": "res://scripts/niveles/boca_gran_lago.gd",
		# Boca del Gran Lago (entre el Río Grande y el Pantano Relámpago): el río baja por arriba (13-17,0-3) a un
		# remanso (11-19,7-14). A la izquierda se abre el Gran Lago, con la pirámide lejos en el horizonte: dos canoas
		# de los guardianes (5-10,9-10 y 5-10,12) y cuerdas entre cuatro postes con antorchas cierran la boca; la
		# casilla del medio (10,11) es la cuerda que se quita tras el 6.º líder. A la derecha, el canal del manglar
		# (18-29,9-10) lleva al pantano. La isla de juncos (20-25,11-13) y la playa del letrero (12-17,16-18).
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMMMMaaaaaMMMMMMMMMMMM",
			"MMMMMMMMMMMMMaaaaaMMMMMMMMMMMM",
			"MMMMMMMMMMMMMaaaaaMMMMMMMMMMMM",
			"ddMMMMMMMMMMMMaaaaMMMMMMMMMMMM",
			"ddMMMMMMMMMMMMaaaMMMMMMMMMMMMM",
			"ddddMMMMMMMMMaaaaMMMMMMMMMMMMM",
			"dddddMMMMMMaaaaaaMMMMMMMMMMMMM",
			"ddddddMMMMMaaaaaaaMMMMMMMMMMMM",
			"dddddMMMMMMaaaaaaaaMMMMMMddddd",
			"dddddMMMMMMaaaaaaadddddddddddd",
			"dddddddddddaaaaaaaaawwwwwwMMMM",
			"dddddMMMMMMaaaaaaaaawwwwwwMMMM",
			"ddddddMMMMMaaaaaaaaaa.M...MMMM",
			"ddddMMMMMMMMaaaaaaaaaaaaaaMMMM",
			"dddMMMMMMMMMaaaaaawwwaMMMMMMMM",
			"dddMMMMMMMMM.M....wwwMMMMMMMMM",
			"dddMMMMMMMMM.M....wwwMMMMMMMMM",
			"dddMMMMMMMMM......MMMMMMMMMMMM",
			"ddMMMMMMMMMMMMMMMMMMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(15, 1), Vector2i.DOWN],
			"Norte": [Vector2i(15, 1), Vector2i.DOWN],
			"Este": [Vector2i(28, 10), Vector2i.LEFT],
			"Oeste": [Vector2i(1, 11), Vector2i.RIGHT],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(14, 0), RUTA_RIO_GRANDE, "Sur", 3],
			"SalidaEste": [Vector2i(29, 9), RUTA_PANTANO, "Rio"],
			"SalidaEste2": [Vector2i(29, 10), RUTA_PANTANO, "Rio"],
			"SalidaOeste1": [Vector2i(0, 4), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste2": [Vector2i(0, 5), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste3": [Vector2i(0, 6), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste4": [Vector2i(0, 7), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste5": [Vector2i(0, 8), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste6": [Vector2i(0, 9), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste7": [Vector2i(0, 10), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste8": [Vector2i(0, 11), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste9": [Vector2i(0, 12), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste10": [Vector2i(0, 13), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste11": [Vector2i(0, 14), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste12": [Vector2i(0, 15), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste13": [Vector2i(0, 16), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste14": [Vector2i(0, 17), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste15": [Vector2i(0, 18), RUTA_PIRAMIDE, "Este"],
			"SalidaOeste16": [Vector2i(0, 19), RUTA_PIRAMIDE, "Este"],
		},
		"npcs": {
			"GuardianNorte": [Vector2i(9, 10), "guardian_jaguar", Vector2i.RIGHT, "Guardián jaguar"],
			"GuardianSur": [Vector2i(9, 12), "guardian_aguila", Vector2i.RIGHT, "Guardiana águila"],
		},
	},
	{
		"nombre": "LagoCumbre",
		"escena": RUTA_LAGO_CUMBRE,
		"script": "res://scripts/niveles/lago_cumbre.gd",
		# Lago de la Cumbre (mundo.md 16; personajes.md, Abuelo Nevisca): un lago medio helado entre paredes de hielo, al
		# pie de la cima. A 720×480 (45×30, el dibujo ×1,5): a 30×20 la choza quedaba del alto del jugador. Solo se
		# llega volando (se aterriza en el sendero, 21,24). La choza de pieles de Nevisca (16-20,11-14) y su fogata
		# (21,15); el muelle de tablas para montar en un dino de Agua; el agua honda (d) en el centro del lago. El
		# sendero sube a la cima (22-25,5) y baja por el sur, pero ahí lo tapó un alud (19-26,26-29, dibujado por Gemini).
		"mapa": [
			"MMMMM....MMMMMMMMMMM......MMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMM......MMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMM......MMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMM......MMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMM......MMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMM......MMMMMMMMMM...MMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMM....MMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMMMMM....MMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMM................wwwwwwMMMMMM",
			"MMMMMMMMMMMMMMMMMaaaaaa....MM....wwwwww..MMMM",
			"MMMMMMMMMMMMMMMMMaaaaaa....MM....wwwwww..MMMM",
			"MMMMMMaaaaaaaaaaaMMMMaa....MM....wwwwww..MMMM",
			"MMMMMaaadddddddaaMMMMwww.....MMM.........MMMM",
			"MMMMMaaadddddddaaMMMMwww.....MMM.........MMMM",
			"MMMMMaaadddddddaaMMMMwww........MMM....MMMMMM",
			"MMMMMaddddda.........MM............MMMMMMMMMM",
			"MMMMMaddddda.........MM............MMMMMMMMMM",
			"MMMMMaddddda..........................MMMMMMM",
			"MMMMMaaaddddddddda.....................MMMMMM",
			"MMMMMaaaddddddddda.....................MMMMMM",
			"MMMMMMaaadddddddddddaaa....wwwwww......MMMMMM",
			"MMMMMMMMaaadddddddddaaa....wwwwww........MMMM",
			"MMMMMMMMaaadddddddddaaa....wwwwww........MMMM",
			"MMMMMMMMMMMaaaaaaaaaaaa....wwwwww...MMMMMMMMM",
			"MMMMMMMMMMM.........................MMMMMMMMM",
			"MMMMMMMMMMM.........................MMMMMMMMM",
			"MMMMMMMMMMM...MMM..MMMMMMMM........MMMMMMMMMM",
			"MMMMM....MMMMMMMMMMMMMMMMMMMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMMMMMMMMMMMMMMMMMM...MMMMMM",
			"MMMMM....MMMMMMMMMMMMMMMMMMMMMMMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(21, 24), Vector2i.UP],
			"Aterrizaje": [Vector2i(21, 24), Vector2i.UP],
			"Norte": [Vector2i(23, 7), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(22, 5), RUTA_CIMA_HELADA, "Sur"],
			"SalidaNorte2": [Vector2i(23, 5), RUTA_CIMA_HELADA, "Sur"],
			"SalidaNorte3": [Vector2i(24, 5), RUTA_CIMA_HELADA, "Sur"],
			"SalidaNorte4": [Vector2i(25, 5), RUTA_CIMA_HELADA, "Sur"],
		},
		"npcs": {
			"Nevisca": [Vector2i(20, 15), "abuelo_nevisca", Vector2i.RIGHT, "Abuelo Nevisca"],
		},
	},
	{
		"nombre": "CimaHelada",
		"escena": RUTA_CIMA_HELADA,
		"script": "res://scripts/niveles/cima_helada.gd",
		# Cima helada (mundo.md 5 y 16): la cumbre que se ve desde todas partes. El sendero sube del Lago de la Cumbre
		# (14-15,19) entre rocas y hierba escarchada (7-10,8-10; 19-25,12-15) hasta la explanada de hielo de arriba,
		# donde duerme Yutyrano (13-17,4-6), «guardando el último invierno».
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMMM.MMMMM.MMMMMMMMMMM",
			"MMM..........MMMMM.........MMM",
			"MMM.MMMMM....MMMMM.........MMM",
			"MMM.M.....M........M.......MMM",
			"MMM..M.wwww........MM......MMM",
			"MMM..M.wwww.........MM....MMMM",
			"MMM....wwww......MM...MMM.MMMM",
			"MMM....MM.........M......MMMMM",
			"MMM.....M..........wwwwww.MMMM",
			"MMM................wwwwwwwMMMM",
			"MMMMMM....MMM......wwwwwww.MMM",
			"MMMMMM..MM...........wwwwMMMMM",
			"MMMMMM.................MMMMMMM",
			"MMMMMM...MMMM....MM....MMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 18), Vector2i.UP],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaSur": [Vector2i(14, 19), RUTA_LAGO_CUMBRE, "Norte"],
			"SalidaSur2": [Vector2i(15, 19), RUTA_LAGO_CUMBRE, "Norte"],
		},
	},
	{
		"nombre": "PiramideLago",
		"escena": RUTA_PIRAMIDE,
		"script": "res://scripts/niveles/piramide_lago.gd",
		# Pirámide del Gran Lago (mundo.md 5; personajes.md, Tonalli): una isla en medio del lago. Se llega en dino de
		# Agua por la derecha (desde la Boca del Gran Lago) al embarcadero (23-27,13-14), donde espera Tonalli. La
		# plaza de losas (10-21,13-17) con dos estatuas de simio (11-12 y 17-18, filas 11-13) lleva a la escalinata
		# (14-15,6-13): ahí esperan los cuatro guardianes, uno detrás de otro. Arriba, delante del templo, Gigantopitlán
		# (13-16,4-5). La arena de la izquierda (2-7,8-12) baja al parche de juncos (2-4 y 7, filas 13-16).
		"mapa": [
			"dddddddaaaaaaaaaaaaaaaaadddddd",
			"dddddddaMMMMMMMMMMMMMMMadddddd",
			"dddaaaaaMMMMMMMMMMMMMMMaaadddd",
			"ddaaMMMMMMMMMMMMMMMMMMMMMaaddd",
			"ddaMMMMMMMMMMMMMMMMMMMMMMMaadd",
			"ddaMMMMMMMMM.MMMM.MMMMMMMMMadd",
			"daaMMMMMMMMM......MMMMMMMMMaad",
			"aaMMMMMMMMMMMM..MMMMMMMMMMMMad",
			"aM......MMMMMM..MMMMMMMMMMMMad",
			"aM......MMMMMM..MMMMMM.....Mad",
			"aM......MMMMMM..MMMMMM.....Mad",
			"aM..MMM...MMMM..MMMMMM.....Maa",
			"aM..MMM....MMM..MMMMMM.MMMMMaa",
			"aMwwwMMwMM.MM....MM.........aa",
			"aMwwwMMwMM..................aa",
			"aawwwMMwMMMM..........MMMMMMaa",
			"dawwwMMwMM..........MMMMMaaaaa",
			"daaMMMMMMMM.........MMMaaadddd",
			"ddaaaaaaaaaaaaaaaaaaaaaadddddd",
			"dddddddddddddddddddddddddddddd",
		],
		"puntos": {
			"Inicio": [Vector2i(28, 13), Vector2i.LEFT],
			"Este": [Vector2i(28, 13), Vector2i.LEFT],
			"Aterrizaje": [Vector2i(16, 15), Vector2i.UP],
		},
		"salidas": {
			"SalidaEste1": [Vector2i(29, 1), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste2": [Vector2i(29, 2), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste3": [Vector2i(29, 3), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste4": [Vector2i(29, 4), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste5": [Vector2i(29, 5), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste6": [Vector2i(29, 6), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste7": [Vector2i(29, 7), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste8": [Vector2i(29, 8), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste9": [Vector2i(29, 9), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste10": [Vector2i(29, 10), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste11": [Vector2i(29, 11), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste12": [Vector2i(29, 12), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste13": [Vector2i(29, 13), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste14": [Vector2i(29, 14), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste15": [Vector2i(29, 15), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste16": [Vector2i(29, 16), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste17": [Vector2i(29, 17), RUTA_BOCA_LAGO, "Oeste"],
			"SalidaEste18": [Vector2i(29, 18), RUTA_BOCA_LAGO, "Oeste"],
		},
		"npcs": {
			"Tonalli": [Vector2i(23, 14), "tonalli", Vector2i.RIGHT, "Tonalli"],
			"Guardian1": [Vector2i(15, 12), "guardian_jaguar", Vector2i.DOWN, "Guardián jaguar"],
			"Guardian2": [Vector2i(14, 10), "guardian_aguila", Vector2i.DOWN, "Guardiana águila"],
			"Guardian3": [Vector2i(15, 8), "guardian_jaguar", Vector2i.DOWN, "Capitán jaguar"],
			"Guardian4": [Vector2i(15, 7), "guardian_aguila", Vector2i.DOWN, "Capitana águila"],
		},
	},
	{
		"nombre": "BosqueEncantado",
		"escena": RUTA_BOSQUE_ENCANTADO,
		"script": "res://scripts/niveles/bosque_encantado.gd",
		# Bosque encantado (mundo.md 5; personajes.md e historia.md, Madre Musgo): río arriba desde el Bosque Hondo, tras
		# la niebla. El río entra por la izquierda (0-3,9-11) a un remanso (3-8,11-13); en la orilla, la choza de ramas
		# de Madre Musgo (5-9,5-8). Un sendero de piedras planas lleva al claro del centro, donde Silvatherium duerme
		# (19-22,9-10). Helechos altos arriba (8-17,2-8) y abajo (7-16 y 18-23, filas 12-17); árboles gigantes con musgo
		# alrededor: la única salida es el río.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMMMMM.wwww........MMMMMM",
			"MMMMMMMMMMM.wwwwww......MMMMMM",
			"MMMMMMM.wwwwwwwwww.......MMMMM",
			"MMMMMMMMwwwwwwwwww.....M.MMMMM",
			"MMMMMMMMwwwwwwww.......M.MMMMM",
			"MMMMMMMMMM..wwww.........MMMMM",
			"MMMMMMMMMM..wwww.........MMMMM",
			"aaaaM..............MMMM....MMM",
			"aaaa...............MMMM....MMM",
			"aaaaaaaa...................MMM",
			"MMMaaaaaawwwwwww...........MMM",
			"MMMaaaaa.wwwwwww...........MMM",
			"MMMM...wwwwwwwwww.wwwwww..MMMM",
			"MMMMM..wwwwwwwwww.wwwwww..MMMM",
			"MMMMM..wwwwwwwwww.wwwwwwMMMMMM",
			"MMMMM..wwwwwwwwww.wwwwwwMMMMMM",
			"MMMMMMMMMM...wwwww.....MMMMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 10), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 10), Vector2i.RIGHT],
			"Aterrizaje": [Vector2i(10, 10), Vector2i.RIGHT],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 9), RUTA_BOSQUE_HONDO_2, "Este"],
			"SalidaOeste2": [Vector2i(0, 10), RUTA_BOSQUE_HONDO_2, "Este"],
			"SalidaOeste3": [Vector2i(0, 11), RUTA_BOSQUE_HONDO_2, "Este"],
		},
		"npcs": {
			"Musgo": [Vector2i(9, 9), "madre_musgo", Vector2i.LEFT, "Madre Musgo"],
			"Recolectora": [Vector2i(18, 4), "recolectora", Vector2i.DOWN, "Recolectora"],
			"Recolector": [Vector2i(17, 13), "recolector", Vector2i.LEFT, "Recolector"],
			"Recolectora2": [Vector2i(24, 13), "recolectora_de_savia", Vector2i.LEFT, "Recolectora de savia"],
		},
	},
	{
		"nombre": "TresRiosCarpaRufina",
		"escena": RUTA_TRES_RIOS_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_rio",
		# La carpa de juncos de Rufina en Tres Ríos: la misma carpa de telas rojas que en Puerto Junco.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM....MMMMM",
			"MMMMMM....MMMMM",
			"MMMMM.......MMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_ALDEA_TRES_RIOS, "CarpaRufina", 3],
		},
	},
	{
		"nombre": "TresRiosCarpaHarry",
		"escena": RUTA_TRES_RIOS_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_bosque",
		# La carpa verde de Harry en Tres Ríos: su carpa-almacén de hojas enceradas.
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
			"Salida": [Vector2i(7, 9), RUTA_ALDEA_TRES_RIOS, "CarpaHarry", 3],
		},
	},	{
		"nombre": "PantanoRelampago",
		"escena": RUTA_PANTANO,
		"script": "res://scripts/niveles/pantano_relampago.gd",
		# Pantano Relámpago (mundo.md 10, mapa 4; historia.md, capítulo 3, escenas 5-7): un pueblo de cabañas sobre
		# las raíces de un manglar, solo por agua. Se llega montado por el canal de la izquierda (0-2,8-11) hasta el
		# muelle (3-5,9-10). Arriba, la carpa blanca de Rufina (7-10,2-6), la verde de Harry (12-16,1-5) y la cabaña
		# grande de Centella (20-25,2-6), que espera en su puerta (22,6). Pasarelas de tablones bajan a la isla de
		# juncos del centro (13-19,8-11) y al cruce (11-13,12-13); de ahí, una pasarela lleva al escenario de los
		# Estruendo (20-26,12-16, tambores en la fila 13) y otra baja a la orilla de tierra (4-14,17-19), por donde
		# se irá al desierto. Juncos entre las raíces (0-6,12-16); el agua oscura (d) es profunda.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMM..MM...MMMMMM..MMMMMMM",
			"MMMMMMMM.....MMMMMMMM..MMMMMMM",
			"ddaaMMMMM...MMww......MMMMMMMM",
			"dda...MM...MMwwwww...aaaaMMMMM",
			"dda........Mwwwww...adddaMMMMM",
			"aaaaMMMMMM...www....aaMMMMMMMM",
			"wwwwaaaaaaa........aaMMMMMMaaa",
			"wwwwwwwaMMM...MMMM..MMMMMMMMda",
			"wwwwwwwaaa....Maaaa.......Mada",
			"wwwwwwwaa....MMaaaMM.......MMd",
			"wwwwwwwMM...MMMMaddd......MMMd",
			"MMMM........MMMMaddda.MMMMMMMd",
			"MMMM.........MM.addddddddddddd",
			"MMMM............aaddddddddaaaa",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 9), Vector2i.RIGHT],
			"Rio": [Vector2i(1, 9), Vector2i.RIGHT],
			"JuntoRufina": [Vector2i(10, 8), Vector2i.UP],
			"CarpaRufina": [Vector2i(9, 7), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(13, 5), Vector2i.DOWN],
			"Sur": [Vector2i(8, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 8), RUTA_BOCA_LAGO, "Este"],
			"SalidaOeste2": [Vector2i(0, 9), RUTA_BOCA_LAGO, "Este"],
			"SalidaOeste3": [Vector2i(0, 10), RUTA_BOCA_LAGO, "Este"],
			"SalidaOeste4": [Vector2i(0, 11), RUTA_BOCA_LAGO, "Este"],
			"SalidaSur": [Vector2i(8, 19), RUTA_DUNAS, "Norte", 7],
			"PuertaRufina": [Vector2i(8, 6), RUTA_PANTANO_CARPA_RUFINA, "Sur"],
			"PuertaRufina2": [Vector2i(9, 6), RUTA_PANTANO_CARPA_RUFINA, "Sur"],
			"PuertaHarry": [Vector2i(13, 4), RUTA_PANTANO_CARPA_HARRY, "Sur"],
			"PuertaHarry2": [Vector2i(14, 4), RUTA_PANTANO_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(10, 7), "rufina_rio", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(12, 5), "harry_rio", Vector2i.DOWN, "Harry"],
			"Vecina": [Vector2i(4, 9), "vecina_perdida", Vector2i.DOWN, "Vecina perdida"],
			"Cazador": [Vector2i(13, 13), "cazador_de_luciernagas", Vector2i.LEFT, "Cazador de luciérnagas"],
			"Matraca": [Vector2i(21, 14), "matraca", Vector2i.LEFT, "Matraca"],
			"Pandero": [Vector2i(22, 16), "pandero", Vector2i.UP, "Pandero"],
			"Bombo": [Vector2i(24, 14), "bombo", Vector2i.LEFT, "Bombo"],
			"Platillo": [Vector2i(25, 16), "platillo", Vector2i.UP, "Platillo"],
			"Cascabel": [Vector2i(26, 15), "cascabel", Vector2i.LEFT, "Cascabel"],
			"Centella": [Vector2i(22, 6), "centella", Vector2i.DOWN, "Centella"],
			"Guerrero": [Vector2i(16, 8), "guerrero_de_la_tormenta", Vector2i.RIGHT, "Guerrero de la tormenta"],
			"Guerrera": [Vector2i(20, 9), "guerrera_de_la_tormenta", Vector2i.LEFT, "Guerrera de la tormenta"],
		},
	},
	{
		"nombre": "PantanoCarpaRufina",
		"escena": RUTA_PANTANO_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_rio",
		# La carpa de Rufina en el pantano: la misma carpa de telas rojas de los ríos.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM....MMMMM",
			"MMMMMM....MMMMM",
			"MMMMM.......MMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_PANTANO, "CarpaRufina", 3],
		},
	},
	{
		"nombre": "PantanoCarpaHarry",
		"escena": RUTA_PANTANO_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_bosque",
		# La carpa verde de Harry en el pantano: su carpa-almacén de hojas enceradas.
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
			"Salida": [Vector2i(7, 9), RUTA_PANTANO, "CarpaHarry", 3],
		},
	},
	{
		"nombre": "DunasBlancas",
		"escena": RUTA_DUNAS,
		"script": "res://scripts/niveles/dunas_blancas.gd",
		# Dunas Blancas (mundo.md 11, mapa 1; historia.md, capítulo 4, escena 1): el pantano se seca arriba (fila 0-1) y
		# el camino de arena baja serpenteando (14-15,0 → 22-23,19) entre dunas. A la izquierda, la carpa de los
		# nómadas (6-10,7-9) con su bandera (11,7-8) y la fogata apagada (10-11,10); detrás, el matorral escondido
		# (3-9,4-7). Un cactus (16-17,7), un esqueleto con cráneo arriba (18-21,5-6) y otro abajo (4-7,14-16).
		# Matorral seco (w) a la derecha (21-25,6-9) y en el centro (10-14,12-15). Rocas en las orillas.
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM........................MMM",
			"MMM.......................MMMM",
			"M.........................MMMM",
			"M....wwww.................MMMM",
			"M..wwwwwww........MMMM...MMMMM",
			"M..wwwwMMM........MMMMwwwMMMMM",
			"M..wwwMMMMMM....MM...wwwww...M",
			"M.....MMMMMM..........wwww...M",
			"MMM...MMMMM............ww....M",
			"MMM.......MM.................M",
			"MMMM.........................M",
			"MMMM.......ww................M",
			"MMM.......wwww......M........M",
			"M...MMM...wwwww.........MMM..M",
			"M....MMM...www..........MMM..M",
			"M.....MM.....................M",
			"M...................M........M",
			"M............................M",
			"MMMMMMMMMMMMMMMMMMMMMM..MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 1), Vector2i.DOWN],
			"Norte": [Vector2i(14, 1), Vector2i.DOWN],
			"Sur": [Vector2i(22, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(14, 0), RUTA_PANTANO, "Sur"],
			"SalidaNorte2": [Vector2i(15, 0), RUTA_PANTANO, "Sur"],
			"SalidaSur": [Vector2i(22, 19), RUTA_OASIS, "Norte"],
			"SalidaSur2": [Vector2i(23, 19), RUTA_OASIS, "Norte"],
		},
		"npcs": {
			"Nomada": [Vector2i(16, 3), "nomada", Vector2i.LEFT, "Nómada"],
			"Nomada2": [Vector2i(19, 10), "nomada", Vector2i.LEFT, "Nómada"],
			"Cazador": [Vector2i(22, 4), "cazador_de_las_dunas", Vector2i.DOWN, "Cazador de las dunas"],
			"MujerSinDino": [Vector2i(12, 8), "mujer_sin_dino", Vector2i.DOWN, "Mujer sin dino"],
			"Rival": [Vector2i(17, 15), "rival_chico", Vector2i.UP, "Rival"],
		},
	},
	{
		"nombre": "OasisHueso",
		"escena": RUTA_OASIS,
		"script": "res://scripts/niveles/oasis_hueso.gd",
		# Oasis Hueso (mundo.md 11, mapa 2; historia.md, capítulo 4, escenas 2-4): tiendas color arena alrededor del
		# oasis casi seco, bajo las costillas de un esqueleto gigante (11-18,4-9). Se llega de las dunas por el camino
		# del norte (14-15,0) y se baja al pueblo por la arena entre la palmera, la tienda de la izquierda y el cráneo del esqueleto (10-11,4-6; en seco cruza el cauce) o por el paso entre las costillas y la tienda de la derecha (19,4-6). Arriba a la izquierda, la presa de rocas y troncos de los Buitres (2-6,1-4); el cauce
		# seco baja en diagonal (5,5 → 11,9) hasta la charca (12-17,11-12). Matorral seco junto a la presa (2-3,4-5 y
		# 6-7,3-4). Tienda blanca de flecos rojos de Rufina (4-8,8-11; puerta 6,10), blanca de toldo verde de Harry
		# (21-25,9-12; puerta 21-22,11). Al sur, el camino a las dunas (14-15,19); al este, entre rocas rojas, el
		# camino al Cañón de los Huesos (29,12-13). Al abrir la presa, el cauce y el oasis se llenan (oasis_hueso.gd).
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",

			"MMMMMMMMMMM...........MMMMMMMM",

			"MMMMMMMMMM............MMMMMMMM",

			"MMMMMMMwMMM...........MMMMMMMM",

			"MMwwMMwwMMM...MMM...MMMMMMMMMM",

			"MMww....MM..MMMMMMM.MMMMMMMMMM",

			"MM.........MMMMMMMM.MMMMMMMMMM",

			"...........MMMMMMMM....MMMMMMM",

			".....MMM...MMMMMMMM....MMMMMMM",

			"MM.MMMMMM.......MM..M.MMMMMMMM",

			"MM.MMM.MM...........MMMMMMMMMM",

			"MM..MM.M....MMMMMM..M..MMM.MMM",

			"MMM..........MMMM...M...M.....",

			"MM...MMM...............MM.....",

			"....MMMM...MMMMM..M.........MM",

			"....MMMM....MMMM...........MMM",

			"............MM.........MM.MMMM",

			"........M...........MMMMMMMMMM",

			"..........MM......MMMMMMMMMMMM",

			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 1), Vector2i.DOWN],
			"Norte": [Vector2i(14, 1), Vector2i.DOWN],
			"Este": [Vector2i(28, 12), Vector2i.LEFT],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
			"CarpaRufina": [Vector2i(6, 11), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(21, 12), Vector2i.DOWN],
			"JuntoRufina": [Vector2i(8, 12), Vector2i.UP],
			"TrasPresa": [Vector2i(3, 7), Vector2i.UP],
		},
		"salidas": {
			"SalidaNorte": [Vector2i(14, 0), RUTA_DUNAS, "Sur"],
			"SalidaNorte2": [Vector2i(15, 0), RUTA_DUNAS, "Sur"],
			"SalidaSur": [Vector2i(14, 19), "", ""],
			"SalidaSur2": [Vector2i(15, 19), "", ""],
			"SalidaEste": [Vector2i(29, 12), RUTA_CANON, "Oeste"],
			"SalidaEste2": [Vector2i(29, 13), RUTA_CANON, "Oeste"],
			"PuertaRufina": [Vector2i(6, 10), RUTA_OASIS_CARPA_RUFINA, "Sur"],
			"PuertaHarry": [Vector2i(21, 11), RUTA_OASIS_CARPA_HARRY, "Sur"],
			"PuertaHarry2": [Vector2i(22, 11), RUTA_OASIS_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(8, 11), "rufina_desierto", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(20, 13), "harry_desierto", Vector2i.DOWN, "Harry"],
			"TipoRaro": [Vector2i(16, 2), "tipo_raro", Vector2i.LEFT, "Tipo raro"],
			"Abuela": [Vector2i(13, 9), "abuela_arena", Vector2i.DOWN, "Abuela Arena"],
			"Aguadora": [Vector2i(16, 14), "aguadora", Vector2i.LEFT, "Aguadora"],
			"Nino": [Vector2i(24, 14), "nino_del_oasis", Vector2i.LEFT, "Niño del oasis"],
			"Polvo": [Vector2i(5, 5), "polvo", Vector2i.DOWN, "Polvo"],
			"Grava": [Vector2i(3, 6), "grava", Vector2i.RIGHT, "Grava"],
			"Ocre": [Vector2i(18, 13), "ocre", Vector2i.LEFT, "Ocre"],
			"Guerrero": [Vector2i(20, 8), "guerrero_de_la_arena", Vector2i.LEFT, "Guerrero de la Arena"],
			"Guerrera": [Vector2i(17, 15), "guerrera_de_la_arena", Vector2i.RIGHT, "Guerrera de la Arena"],
		},
	},
	{
		"nombre": "CanonHuesos",
		"escena": RUTA_CANON,
		"script": "res://scripts/niveles/canon_huesos.gd",
		# Cañón de los Huesos (mundo.md 11, mapa 3; historia.md, capítulo 4, escena 5): roca roja y huesos antiguos.
		# Se entra del oasis por el oeste (0,11-13); el sendero pasa junto al esqueleto de arriba (6-10,5-8)
		# y sube por la rampa (19-20,9-10) a la guarida de los Buitres: cuatro jaulas de ramas (15-17,5-8; 18-20,4-6;
		# 25-27,6-8; 25-27,9-11), la fogata (21-22,7-8), la cuerda de plumas (21-24,10-11) y la cueva (23-24,3-4).
		# Matorral seco arriba (11-14,3-5) y abajo a la izquierda (3-7,14-18). Del sendero principal baja en curva el de
		# las carretas (8-27,13-18), entre huesos sueltos y unas costillas (18-20,13-15), hasta el letrero (poste 28,17-18)
		# y la salida a la Forja de Obsidiana (29,15-16).
		"mapa": [
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMM........MMMMMMMMMMMMMMM",
			"MMMMMMM..M.wwwMMMMMMMMMMMMMMMM",
			"MMMMMMM..MMwwwMMMMMMMMM..MMMMM",
			"MMMMMMMMMMM.www.MMMMMM...MMMMM",
			"MMMMMMMMMMM....MMMMMM....MMMMM",
			"MMMMMMMMMMMMM.MMMM...MM.MMMMMM",
			"MMMMMMMMMMMMM.MMMM...MM..MMMMM",
			"MMMMMM.....M..MMMM.......MMMMM",
			"MMMM..........MMMM...MMMMMMMMM",
			"..............MMMM.MMMMMMMMMMM",
			"...................MMMMMMMMMMM",
			"..................MMMMMMMMMMMM",
			"MM.wwww...........MMMMMMMMMMMM",
			"MMMwwwww..........MMMMMMMMM...",
			"MMMwwwww......................",
			"MMMwwwww...................MMM",
			"MMMMwww..MMMM...............MM",
			"MMMMMM....M......MMMM.MMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 12), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 12), Vector2i.RIGHT],
			"Este": [Vector2i(27, 16), Vector2i.LEFT],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 11), RUTA_OASIS, "Este"],
			"SalidaOeste2": [Vector2i(0, 12), RUTA_OASIS, "Este"],
			"SalidaOeste3": [Vector2i(0, 13), RUTA_OASIS, "Este"],
			"SalidaEste": [Vector2i(29, 15), RUTA_FORJA, "Oeste"],
			"SalidaEste2": [Vector2i(29, 16), RUTA_FORJA, "Oeste"],
		},
		"npcs": {
			"Cazadora": [Vector2i(2, 13), "cazadora_de_huesos", Vector2i.RIGHT, "Cazadora de huesos"],
			"Cazador": [Vector2i(16, 13), "cazador_de_huesos", Vector2i.LEFT, "Cazador de huesos"],
			"Nomada": [Vector2i(8, 2), "nomada", Vector2i.DOWN, "Nómada"],
			"Salitre": [Vector2i(19, 7), "salitre", Vector2i.DOWN, "Salitre"],
			"Cardo": [Vector2i(24, 6), "cardo", Vector2i.LEFT, "Cardo"],
			"Espina": [Vector2i(23, 4), "espina", Vector2i.DOWN, "Espina"],
		},
	},
	{
		"nombre": "ForjaObsidiana",
		"escena": RUTA_FORJA,
		"script": "res://scripts/niveles/forja_obsidiana.gd",
		# Forja de Obsidiana (mundo.md 11, mapa 4; historia.md, capítulo 4, escenas 6-7): pueblo excavado en roca
		# negra. Arriba, la terraza de los cuatro hornos (10-20,1-5) con el yunque grande (14-15,6); se sube por tres
		# escaleras (6-7,7-8; 13-16,7-8; 21-22,7-8). Casas-cueva con cortinas de piel (3-8,2-6 y 22-27,2-6). Abajo,
		# herramientas (4-12,8-9), el pozo (16-17,10-12), la carreta (14-19,15-17), la tienda de Rufina (6-10,11-14;
		# puerta 9,14) y la de Harry (21-25,8-11; puerta 22,11). Se llega del cañón por la arena roja del oeste
		# (0,11-13); al este, entre matorral seco, el camino a los volcanes (29,16-18).
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMM...MMMMMMMMMMM...MMMMMM",
			"MMMMMM........MM.........MMMMM",
			"MMMM....MMMMM....MMMM....MMMMM",
			"MM..MM..MMMMM....MMM...MMMMMMM",
			"MMM..MM..MMMM....MMM.MMMMMMMMM",
			"MMMM............MM...MMMMMMMMM",
			"......MMMMM.....MM..MM.MMMMMMM",
			"......MMMMM.....MMM....MMMMMMM",
			"......MMMMM.............MMMMMM",
			"MMM..MMMM.M............MMMMMMM",
			"MMMMMMMM.......MMMMM.....MMMMM",
			"MMMMMM.........MMMMM......www.",
			"MMMMMMMMMMM...MMMMMMwwww..www.",
			"MMMMMMMMMMM........wwwww......",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 12), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 12), Vector2i.RIGHT],
			"Este": [Vector2i(28, 17), Vector2i.LEFT],
			"CarpaRufina": [Vector2i(9, 15), Vector2i.DOWN],
			"CarpaHarry": [Vector2i(22, 12), Vector2i.DOWN],
			"JuntoRufina": [Vector2i(9, 16), Vector2i.UP],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 11), RUTA_CANON, "Este"],
			"SalidaOeste2": [Vector2i(0, 12), RUTA_CANON, "Este"],
			"SalidaOeste3": [Vector2i(0, 13), RUTA_CANON, "Este"],
			"SalidaEste": [Vector2i(29, 16), RUTA_CAMPOS_CENIZA, "Oeste"],
			"SalidaEste2": [Vector2i(29, 17), RUTA_CAMPOS_CENIZA, "Oeste"],
			"SalidaEste3": [Vector2i(29, 18), RUTA_CAMPOS_CENIZA, "Oeste"],
			"PuertaRufina": [Vector2i(9, 14), RUTA_FORJA_CARPA_RUFINA, "Sur"],
			"PuertaHarry": [Vector2i(22, 11), RUTA_FORJA_CARPA_HARRY, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(10, 15), "rufina_desierto", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(21, 12), "harry_desierto", Vector2i.DOWN, "Harry"],
			"Herrero": [Vector2i(12, 10), "herrero", Vector2i.UP, "Herrero"],
			"Aprendiz": [Vector2i(8, 9), "aprendiz", Vector2i.DOWN, "Aprendiz de la forja"],
			"Cambalache": [Vector2i(19, 13), "don_cambalache", Vector2i.LEFT, "Don Cambalache"],
			"Guerrero": [Vector2i(13, 6), "guerrero_de_la_forja", Vector2i.DOWN, "Guerrero de la Forja"],
			"Guerrera": [Vector2i(22, 6), "guerrera_de_la_forja", Vector2i.LEFT, "Guerrera de la Forja"],
			"Oxido": [Vector2i(16, 6), "oxido", Vector2i.DOWN, "Óxido"],
			"Ocre": [Vector2i(15, 9), "ocre", Vector2i.UP, "Ocre"],
		},
	},
	{
		"nombre": "ForjaCarpaRufina",
		"escena": RUTA_FORJA_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_desierto",
		# La tienda de Rufina en la Forja: la misma lona de flecos rojos del oasis.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MM.......MMMMMM",
			"M.MMMM...MMMM.M",
			"M.MMMM........M",
			"MM.........MMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_FORJA, "CarpaRufina", 3],
		},
	},
	{
		"nombre": "ForjaCarpaHarry",
		"escena": RUTA_FORJA_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_desierto",
		# La tienda de Harry en la Forja: la misma lona de cuerdas verdes del oasis.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMM.MMMMM..MMM",
			"MM...MMMMM....M",
			"MM...........MM",
			"MMMM......MMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_FORJA, "CarpaHarry", 3],
		},
	},
	{
		"nombre": "CamposDeCeniza",
		"escena": RUTA_CAMPOS_CENIZA,
		"script": "res://scripts/niveles/campos_de_ceniza.gd",
		# Campos de Ceniza (mundo.md 12, mapa 1; historia.md cap. 5, escena 1): llanura gris con lluvia de ceniza,
		# fumarolas (4-5,6; 16-17,5; 23-24,8; 8-9,17) y grietas de lava (19-20,7; 13-14,15). Al fondo, Tova. El camino
		# entra de la Forja por el oeste (0,11-12) y sigue al este, a las Termas del Vapor (29,10-11). Tres parches de
		# hierba de ceniza: arriba (9-14,6-7), a la derecha (18-22,9-11) y, escondido tras las rocas, a la izquierda
		# (6-9,11-13). Letrero (7,7).
		"mapa": [
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMMMMMM..............MMMMMMMM",
			"MMMMMMMM.M.............MMMMMMM",
			"MMMMM....M......MM.......MMMMM",
			"MMMMMM...wwwwww...........MMMM",
			"MMMM...M.wwwwww....MM.....MMMM",
			"MMMM............MM.....MM.MMMM",
			"MMMM............MM.www.....MMM",
			"MMMM..............wwwww.......",
			"......wwwwMM......wwwww.......",
			"....MMwwwwMM................MM",
			"MMMMMMMwww.................MMM",
			"MMMM..M....................MMM",
			"MMMM.........MM............MMM",
			"MMMMMM...........MM.....M..MMM",
			"MMMMMM..MM.......MM.....MMMMMM",
			"MMMMMM...................MMMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 11), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 11), Vector2i.RIGHT],
			"Este": [Vector2i(28, 10), Vector2i.LEFT],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 11), RUTA_FORJA, "Este"],
			"SalidaOeste2": [Vector2i(0, 12), RUTA_FORJA, "Este"],
			"SalidaEste": [Vector2i(29, 10), RUTA_TERMAS, "Oeste"],
			"SalidaEste2": [Vector2i(29, 11), RUTA_TERMAS, "Oeste"],
		},
		"npcs": {
			"Banista": [Vector2i(13, 8), "banista", Vector2i.DOWN, "Bañista"],
			"Excursionista": [Vector2i(22, 13), "excursionista", Vector2i.LEFT, "Excursionista"],
			"Guardian": [Vector2i(21, 7), "guardian_de_la_lava", Vector2i.DOWN, "Guardián de la lava"],
		},
	},
	{
		"nombre": "TermasDelVapor",
		"escena": RUTA_TERMAS,
		"script": "res://scripts/niveles/termas_del_vapor.gd",
		# Termas del Vapor (mundo.md 12, mapa 2; historia.md cap. 5, escenas 2-3): pueblo-balneario de pozas
		# escalonadas en la ladera. Arriba, la Gran Terma vallada de los Vapores (13-17,3-6; su orilla, 13-16,7).
		# Toldo de Rufina (6-9,5-7) y de Harry (19-22,5-8); fogata (9-10,8). Cuatro pozas tapadas en terrazas:
		# (7-10,10-13), (13-17,10-12), (18-23,11-14) y (12-16,13-15); entre las dos primeras baja una escalera
		# (11-12,10-12; 10-11,13-14). Poza de barro de Greda (6-10,16-18). Hamaca de Lumbre (23-26,15-16).
		# Del oeste llega el camino de los Campos de Ceniza (0,10-11); arriba a la derecha, la escalera sube al
		# Risco de las Fumarolas (27-28,0). El camino de abajo acaba en las rocas. Dos parches de hierba de ceniza:
		# arriba a la izquierda (3-5,5-6) y a la derecha (24-28,9-12).
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMM..M",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMM..M",
			"MMMMMMMMMMMMMMMMMMMMMMMMMM...M",
			"MMMMMMMMMMMMMMMMMMMMMMMMM...MM",
			"MMMMMMMMMMMMMMMMMMMMMMMM...MMM",
			"MMMwwMMMMMMMMMMMMMMMMMMM..MMMM",
			"MMMwwwMMMMMMMMMMMMMMMMM...MMMM",
			"MMM...MMMMMMM....MMMMMMM..MMMM",
			"MMMM.....MM...........M......M",
			"MM......................wwwwwM",
			"......MMMMM..MMMMMMM....wwwwwM",
			"......MMMMM..MMMMMMMMMMMwwwwwM",
			"MM...MMMMM..MMMMMMMMMMMMwwwMMM",
			"MM....MMMM..MMMMMMMMMMMMMMMMMM",
			"MMMM........MMMMMMMMMMMMMMMMMM",
			"MMMMM........MMMMMMMMMMMMMMMMM",
			"MMMMMMMMMMM...........MMMMMMMM",
			"MMMMMMMMMMM......MMM.....M.MMM",
			"MMMMMMMMMMMM....MM...MM....MMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(1, 10), Vector2i.RIGHT],
			"Oeste": [Vector2i(1, 10), Vector2i.RIGHT],
			"Norte": [Vector2i(27, 1), Vector2i.DOWN],
			"JuntoRufina": [Vector2i(7, 9), Vector2i.UP],
		},
		"salidas": {
			"SalidaOeste": [Vector2i(0, 10), RUTA_CAMPOS_CENIZA, "Este"],
			"SalidaOeste2": [Vector2i(0, 11), RUTA_CAMPOS_CENIZA, "Este"],
			"SalidaNorte": [Vector2i(27, 0), RUTA_RISCO_FUMAROLAS, "Sur"],
			"SalidaNorte2": [Vector2i(28, 0), RUTA_RISCO_FUMAROLAS, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(7, 8), "rufina_volcan", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(18, 8), "harry_volcan", Vector2i.DOWN, "Harry"],
			"Toalla": [Vector2i(13, 8), "toalla", Vector2i.DOWN, "Toalla"],
			"Rodaja": [Vector2i(16, 8), "rodaja", Vector2i.DOWN, "Rodaja"],
			"Bruma": [Vector2i(14, 6), "bruma", Vector2i.DOWN, "Bruma"],
			"Vecino": [Vector2i(10, 9), "vecino_arrugado", Vector2i.DOWN, "Vecino arrugado"],
			"Senora": [Vector2i(23, 8), "senora_del_espejo", Vector2i.DOWN, "Señora del espejo"],
			"Lumbre": [Vector2i(24, 17), "lumbre", Vector2i.DOWN, "Lumbre"],
		},
	},
	{
		"nombre": "RiscoFumarolas",
		"escena": RUTA_RISCO_FUMAROLAS,
		"script": "res://scripts/niveles/risco_fumarolas.gd",
		# Risco de las Fumarolas (mundo.md 12, mapa 3; historia.md cap. 5, escena 4): subida en terrazas entre
		# fumarolas; no es un pueblo. Desde las Termas se llega por el camino de abajo a la izquierda (4-5,19), que
		# sube por una escalera (6-8,14-15) al camino del medio (8-22,12-14); de ahí otra escalera (20-23,10-12)
		# lleva al camino de arena (22-25,7-9) y a la gran escalera que sale arriba a la derecha (27-28,0), hacia
		# Ciudad Ceniza. Por un desvío (escaleras 15-17,11-12 y 13-16,9-10) se sube a la terraza alta del árbol
		# seco (14-20,5-8) y, por la escalera de piedra (11-13,6-7), a la meseta de las banderas de Céfira
		# (7-13,3-5). Fumarolas: (4,6), (7,11), (16,6), (10,17-18) y (24,16). Dos parches de hierba de ceniza:
		# junto a la fumarola de la izquierda (8-11,10-12) y abajo a la derecha (19-22,15-17).
		"mapa": [
			"MMMMMMMMMMMMMMMMMMMMMMMMMMM..M",
			"MMMMMMMMMMMMMMMMMMMMMMMMMMM..M",
			"MMMMMMMMMMMMMMMMMMMMMMMMMM...M",
			"MMMMMMMM....MMMMMMMMMMMMMM..MM",
			"MMMMMMM.......MMMMMMMMMMM...MM",
			"MMMMMMM.M....MMMM....MMMM..MMM",
			"MMMMMMMMMMM...MMM....MMM...MMM",
			"MMMMMMMMMMM.......M..M....MMMM",
			"MMMMMMMM..........M..M....MMMM",
			"MMMMMMMMMMMMM....MMMMM...MMMMM",
			"MMMMMMMMwwwwM.......M...MMMMMM",
			"MMMMMMMMwwwwMMM...MM...MMMMMMM",
			"MMMMMMMMwwwwMMM........MMMMMMM",
			"MMMMMMMM...............MMMMMMM",
			"MMMMMMM...........MMMMM....MMM",
			"MMMM....MMMMMMMMMMMwwww....MMM",
			"MMM.........MMMMMMMwwwwMMM..MM",
			"MMM....M..M..M..MMMwwww.M...MM",
			"MMM....M..MM....MMM..MM.....MM",
			"MMM....MMMMM.........MM....MMM",
		],
		"puntos": {
			"Inicio": [Vector2i(4, 18), Vector2i.UP],
			"Sur": [Vector2i(4, 18), Vector2i.UP],
			"Norte": [Vector2i(27, 1), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(4, 19), RUTA_TERMAS, "Norte"],
			"SalidaSur2": [Vector2i(5, 19), RUTA_TERMAS, "Norte"],
			"SalidaNorte": [Vector2i(27, 0), RUTA_CIUDAD_CENIZA, "Sur"],
			"SalidaNorte2": [Vector2i(28, 0), RUTA_CIUDAD_CENIZA, "Sur"],
		},
		"npcs": {
			"Domador": [Vector2i(25, 8), "domador_del_viento", Vector2i.LEFT, "Domador del viento"],
			"Vigia": [Vector2i(19, 13), "vigia_fumarolas", Vector2i.LEFT, "Vigía de las fumarolas"],
			"Banista": [Vector2i(25, 15), "banista_risco", Vector2i.LEFT, "Bañista"],
			"Cefira": [Vector2i(9, 4), "cefira", Vector2i.DOWN, "Céfira"],
		},
	},
	{
		"nombre": "CiudadCeniza",
		"escena": RUTA_CIUDAD_CENIZA,
		"script": "res://scripts/niveles/ciudad_ceniza.gd",
		# Ciudad Ceniza (mundo.md 12, mapa 4; historia.md, cap. 5, escenas 5-7): plaza de losas con la poza termal del centro
		# (13-16,11-13), el toldo rojo de Rufina (7-10,10-12) con su fogata (10,13) y el verde de Harry (19-21,9-12).
		# Arriba a la izquierda, la escalera grande (11-13,5-9) sube al templo de Lumbre (7-12,1-4) y a su terraza sobre
		# el río de lava (13-16,5-6); por la plataforma del templo se llega al nido con el huevo de Pyrobeast (3-5,3-4).
		# Cuatro casas con su puerta a ras de suelo: arriba a la izquierda (puerta 5,8), la del abuelo con la hamaca
		# (puerta 6,15; hamaca 8-9,15), arriba a la derecha (puerta 21,7) y abajo a la derecha (puerta 23,16), a la
		# que se baja por su escalera (19-21,17-18). A la derecha, la escalera (23-25,11-12) sube a la explanada de la
		# cueva de los cristales (28,8), camino de Pueblo Espejismo y tapada hasta vencer a Lumbre; y de ahí la
		# escalera entre la casa y la cueva (24-25,5-8) sube al puente sobre la lava (17-26,1-4), que sale por arriba
		# a la Subida a Tova (17-18,0). Al lado del puente, la hierba de las afueras (27-29,1-4). Abajo, la escalera
		# central (13-16,15-17) baja al Risco (12-17,19).
		# Las antorchas, la fogata, las hamacas y las palmeras de la plaza solo bloquean su base: se pasa por detrás.
		"objetos": [
			[Rect2i(12, 14, 2, 2), 247], [Rect2i(16, 14, 2, 2), 247], [Rect2i(9, 12, 3, 2), 214],
			[Rect2i(8, 14, 2, 3), 263], [Rect2i(20, 15, 3, 3), 279],
			[Rect2i(9, 14, 4, 4), 279], [Rect2i(18, 14, 3, 4), 263], [Rect2i(19, 13, 3, 4), 255],
		],
		"mapa": [
			"MMMMMMMMMMMMMMMMM..MMMMMMMMMMM",
			"MMMMMMMMMMMMMMMMM.......MMMMww",
			"MMMMMMMMMMMMMMMMMMMMMMM...Mwww",
			"MMMMMMMMMMMMMMMMMMMMMMMMM..www",
			"MMMMMMMMMMMMMMMMMMMMMMMMM..www",
			"MMMM.............MMMMMMMM.....",
			"MMMMMMMMMMM....MMMMMMMMMM.MMMM",
			"MMMMMMMMMMM..MMMMMMMMMMM..MMMM",
			"MMMMMMMMMMMM..M..MM....M..MM.M",
			"MMMM...MMMMM.....MMMMM....M..M",
			"MMM...MMMMM.......MMMMMM......",
			"MMMMM.MMMMM..MMMM..MMMMM...MMM",
			"MMMMM........MMMMM.MMMM..MMMMM",
			"MMMMMMMM..M..MMMM.......MMMMMM",
			"MMMMMMMM..............MMMMMMMM",
			"MMMMMMMM....M....M..M.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMM...MMM....MMM....MMMMMM",
			"MMMMMMMMM............MMMMMMMMM",
			"MMMMMMMMMMMM......MMMMMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 18), Vector2i.UP],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
			"Tova": [Vector2i(17, 1), Vector2i.DOWN],
			"Cueva": [Vector2i(28, 9), Vector2i.DOWN],
			"JuntoRufina": [Vector2i(9, 13), Vector2i.UP],
		},
		"salidas": {
			"SalidaSur": [Vector2i(12, 19), RUTA_RISCO_FUMAROLAS, "Norte"],
			"SalidaSur2": [Vector2i(13, 19), RUTA_RISCO_FUMAROLAS, "Norte"],
			"SalidaSur3": [Vector2i(14, 19), RUTA_RISCO_FUMAROLAS, "Norte"],
			"SalidaSur4": [Vector2i(15, 19), RUTA_RISCO_FUMAROLAS, "Norte"],
			"SalidaSur5": [Vector2i(16, 19), RUTA_RISCO_FUMAROLAS, "Norte"],
			"SalidaSur6": [Vector2i(17, 19), RUTA_RISCO_FUMAROLAS, "Norte"],
			"SalidaTova": [Vector2i(17, 0), RUTA_SUBIDA_TOVA, "Sur"],
			"SalidaTova2": [Vector2i(18, 0), RUTA_SUBIDA_TOVA, "Sur"],
			"SalidaCueva": [Vector2i(28, 8), RUTA_PUEBLO_ESPEJISMO, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(9, 12), "rufina_volcan", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(19, 13), "harry_volcan", Vector2i.DOWN, "Harry"],
			"Rival": [Vector2i(13, 8), "rival_chico", Vector2i.DOWN, "Rival"],
			"Guerrero": [Vector2i(11, 7), "guerrero_de_la_lava", Vector2i.RIGHT, "Guerrero de la Lava"],
			"Guerrera": [Vector2i(14, 6), "guerrera_de_la_lava", Vector2i.LEFT, "Guerrera de la Lava"],
			"Lumbre": [Vector2i(15, 5), "lumbre", Vector2i.LEFT, "Lumbre"],
			"Joven": [Vector2i(29, 10), "joven_presumido", Vector2i.LEFT, "Joven presumido"],
			"Abuelo": [Vector2i(9, 16), "abuelo_hamaca", Vector2i.LEFT, "Abuelo de la hamaca"],
			"Nina": [Vector2i(12, 13), "nina_de_las_pozas", Vector2i.RIGHT, "Niña de las pozas"],
		},
	},
	{
		"nombre": "SubidaTova",
		"escena": RUTA_SUBIDA_TOVA,
		"script": "res://scripts/niveles/subida_tova.gd",
		# Subida a Tova (mundo.md 12, mapa 5; historia.md cap. 5, escena 8): se entra por abajo, por el puente sobre la
		# lava (16-18,17-19). El camino sube en zigzag: tramo de abajo (9-14,15-17) con el parche de ceniza de la
		# izquierda (4-8,15-17), escalera (8-10,14), tramo del medio (6-19,11-12) con la escalera de la izquierda
		# (4-7,10-12) y el parche de la derecha (21-25,10-11), puente de arriba (14-18,8-9) y tramo de arriba (10-14,4-7)
		# con el parche junto a la palmera (8-9,6-7). Por la escalera de la derecha (20-22,8-9) se sube al refugio de
		# Ceniza Vieja (19-28,5-8). Arriba, entre las dos rocas (14-15,2), se sale al cráter.
		"mapa": [
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMMMMMM...MMMM..MMMMMM..M",
			"MMMMMMMMww.....MMMM..MMM.MM..M",
			"MMMMMMMMww.....MMMMM.....M...M",
			"MMMMMMMMMMMMMM...MMMM........M",
			"MMMMMMMMMMMMMMMM...M..MMMMMMMM",
			"MMMM..MMMMMMMMM......wwwwwMMMM",
			"MMMMM..MM............wwwwMMMMM",
			"MMMMMM..M...........MMMMMMMMMM",
			"MMMM......MMMMMMMMMMMMMMMMMMMM",
			"MMMM.......MMMMMMMMMMMMMMMMMMM",
			"MMMMwwwww..M...MMMMMMMMMMMMMMM",
			"MM..wwwww......MMMMMMMMMMMMMMM",
			"MMMMMwwww..........MMMMMMMMMMM",
			"MMMMMMMMMMMMMMMM.....MMMMMMMMM",
			"MMMMMMMMMMMMMMMM.....MMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(17, 18), Vector2i.UP],
			"Sur": [Vector2i(17, 18), Vector2i.UP],
			"Norte": [Vector2i(14, 3), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(17, 19), RUTA_CIUDAD_CENIZA, "Tova"],
			"SalidaSur2": [Vector2i(18, 19), RUTA_CIUDAD_CENIZA, "Tova"],
			"SalidaNorte": [Vector2i(14, 2), RUTA_CRATER_TOVA, "Sur"],
			"SalidaNorte2": [Vector2i(15, 2), RUTA_CRATER_TOVA, "Sur"],
		},
		"npcs": {
			"Guardian1": [Vector2i(10, 17), "guardian_de_la_lava", Vector2i.UP, "Guardián de la lava"],
			"Guardian2": [Vector2i(20, 11), "guardian_de_la_lava", Vector2i.LEFT, "Guardián de la lava"],
			"Explorador": [Vector2i(10, 7), "explorador", Vector2i.RIGHT, "Explorador"],
			"CenizaVieja": [Vector2i(22, 7), "ceniza_vieja", Vector2i.RIGHT, "Ceniza Vieja"],
		},
	},
	{
		"nombre": "CraterTova",
		"escena": RUTA_CRATER_TOVA,
		"script": "res://scripts/niveles/crater_tova.gd",
		# Cráter de Tova (mundo.md 5 y 12; historia.md, leyenda de Ceniza Vieja): un lago de lava entre paredes negras.
		# Se llega por la escalera de abajo (13-16,17-19); la calzada (14-15,10-14) lleva a la isla de las piedras
		# (10-20,6-9). Lavasuchus nada en la lava del oeste (5-9,7-10): se le habla desde la orilla de la isla (10,7-9).
		"mapa": [
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMMMMMM.M..M.MMMMMMMMMMMM",
			"MMMMMMMMMM........M.MMMMMMMMMM",
			"MMMMMMMMMM.MM....MM..MMMMMMMMM",
			"MMMMMMMMMM..M........MMMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"M....MMMMMMMMM..MMMMMMMM.....M",
			"M....MM......................M",
			"M......MM............MM......M",
			"M......MM...............MM...M",
			"MMMM....................MM...M",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 18), Vector2i.UP],
			"Sur": [Vector2i(14, 18), Vector2i.UP],
		},
		"salidas": {
			"SalidaSur": [Vector2i(14, 19), RUTA_SUBIDA_TOVA, "Norte"],
			"SalidaSur2": [Vector2i(15, 19), RUTA_SUBIDA_TOVA, "Norte"],
		},
		"npcs": {},
	},
	{
		"nombre": "PuebloEspejismo",
		"escena": RUTA_PUEBLO_ESPEJISMO,
		"script": "res://scripts/niveles/pueblo_espejismo.gd",
		# Pueblo Espejismo (mundo.md 13, mapa 1; historia.md cap. 6, escenas 1-2): cueva de rocas brillantes. Se entra
		# por la boca de abajo (14-15,16), que viene de la cueva de los cristales de Ciudad Ceniza; de la arena (13-16,
		# 17-19) suben dos escaleras a la plaza: la de la izquierda (8-10,14-18), junto a la casa de abajo (puerta 6,15),
		# y la de la derecha (18-19,14-18), junto a la casa de abajo a la derecha (puerta 22,16). En la plaza, la gema
		# grande sobre su pedestal (13-15,9-12), el toldo rojo de Rufina con su hamaca (7-10,10-12) y el verde de Harry
		# (18-21,9-11), con un banco (17,9). La escalera de la izquierda (4-6,10-12) sube a la casa de la tejedora (puerta
		# 5,8); la grande (11-13,5-9), a la casa de arriba (puerta 10,4). Arriba en el medio, un sendero (15-22,7-8) lleva
		# a la casa de arriba a la derecha (puerta 22,7) y, por la escalera (19-20,5-6), al túnel (21,3), que sube al
		# Camino alto. A la derecha, la escalera (22-24,10-13) sube a la casa del pulidor (puerta 25,10) y su poza (26,12).
		"mapa": [
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMMMMMMMMMMMMMM...MMMMMMM",
			"MMMMMMMMMM...MMMMMM..MMMMMMMMM",
			"MMMMMMMMMMM..MMMMMM..MMMMMMMMM",
			"MMMMMMMMMMM...M.....MMMMMMMMMM",
			"MMMMMMMMMMMM...........M.MMMMM",
			"MMMM...MMMMM..MM.MMMMM...MMMMM",
			"MMMM..MMMMM...MM.MMMMMMM.MMMMM",
			"MMMMM..MMMM..MMM..MMMMM.....MM",
			"MMMMMM...MM..MMM........M.MMMM",
			"MMMMMMM.................M...MM",
			"MMMMMMMMM..MMM..MM..MMMMMMMMMM",
			"MMMMMMMM...MMMMMMM..MMMMMMMMMM",
			"MMMMMM.....MMM..MM...MMMMMMMMM",
			"MMMMMMMM..MMMM..MM......MMMMMM",
			"MMMMMMMM................MMMMMM",
			"MMMMMMMMM............MMMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.DOWN],
			"Sur": [Vector2i(14, 17), Vector2i.DOWN],
			"CaminoAlto": [Vector2i(21, 4), Vector2i.DOWN],
			"JuntoRufina": [Vector2i(8, 13), Vector2i.UP],
		},
		"salidas": {
			"SalidaSur": [Vector2i(14, 16), RUTA_CIUDAD_CENIZA, "Cueva"],
			"SalidaSur2": [Vector2i(15, 16), RUTA_CIUDAD_CENIZA, "Cueva"],
			"SalidaCamino": [Vector2i(21, 3), RUTA_CAMINO_ALTO, "Sur"],
		},
		"npcs": {
			"Rufina": [Vector2i(8, 12), "rufina_espejismo", Vector2i.DOWN, "Rufina"],
			"Harry": [Vector2i(19, 12), "harry_espejismo", Vector2i.DOWN, "Harry"],
			"Rival": [Vector2i(16, 18), "rival_chico", Vector2i.LEFT, "Rival"],
			"Anciano": [Vector2i(12, 11), "anciano_de_las_gemas", Vector2i.RIGHT, "Anciano de las gemas"],
			"Tejedora": [Vector2i(6, 9), "anciana_tejedora", Vector2i.LEFT, "Anciana tejedora de cuentas"],
			"Pulidor": [Vector2i(27, 11), "pulidor", Vector2i.LEFT, "Pulidor de piedras"],
			"Nina": [Vector2i(15, 14), "nina_de_la_cueva", Vector2i.UP, "Niña de la cueva"],
			"Guardiana": [Vector2i(22, 4), "guardiana_del_camino_alto", Vector2i.LEFT, "Guardiana del camino alto"],
		},
	},
	{
		"nombre": "CaminoAlto",
		"escena": RUTA_CAMINO_ALTO,
		"script": "res://scripts/niveles/camino_alto.gd",
		# Camino alto (mundo.md 13, mapa 2; historia.md cap. 6, escena 3): sube por dentro de la cueva. Se entra por el
		# túnel de abajo a la izquierda (2-3,15), que viene de Pueblo Espejismo. El camino de abajo (2-13,15-19), con el
		# farol (6,15), lleva a la escalera (10-11,16-17) que sube a la terraza baja del medio (12-17,14-16), donde vigila
		# el Guardián de las gemas. La escalera de la derecha (16-18,12-14) sube a la terraza del medio (10-18,11), con el
		# parche de cristales de la derecha (19-22,11-13); la Guardiana vigila al pie de la escalera larga de la izquierda
		# (9-11,6-10), junto al parche de abajo a la izquierda (5-8,9-10). Arriba, el parche de arriba (7-9,5-6) y el camino
		# (11-16,4-6) llevan a la salida de la cima (14-15,2), entre el cristal azul y el morado. Abajo a la derecha,
		# un sendero (9-21,18-19) llega hasta la poza.
		"mapa": [
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMwww..M...MMMMMMMMMMMMMM",
			"MMMMMMMMM...MMMMMMMMMMMMMMMMMM",
			"MMMMMMMMM...MMMMMMMMMMMMMMMMMM",
			"MMMMMMwwM...MMMMMMMMMMMMMMMMMM",
			"MMMMMwwww...MMMMMMMMMMMMMMMMMM",
			"MMMMMMMMMM.........wwMMMMMMMMM",
			"MMMMMMMMMMMMMMMMMM.wwwwMMMMMMM",
			"MMMMMMMMMMMMMMMMM..MwwwMMMMMMM",
			"MMMMMMMMMMMMMM.M...MMMMMMMMMMM",
			"MM..MMMM.MMMM.....MMMMMMMMMMMM",
			"MM........M...M.MMMMMMMMMMMMMM",
			"MMMM.........MMMMMMMMMMMMMMMMM",
			"MMMM..M.......M.MMMM..MMMMMMMM",
			"MMMMMMMMM.............MMMMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(3, 16), Vector2i.RIGHT],
			"Sur": [Vector2i(3, 16), Vector2i.RIGHT],
			"Norte": [Vector2i(14, 3), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(2, 15), RUTA_PUEBLO_ESPEJISMO, "CaminoAlto"],
			"SalidaSur2": [Vector2i(3, 15), RUTA_PUEBLO_ESPEJISMO, "CaminoAlto"],
			"SalidaCima": [Vector2i(14, 2), RUTA_CIMA_GEMAS, "Sur"],
			"SalidaCima2": [Vector2i(15, 2), RUTA_CIMA_GEMAS, "Sur"],
		},
		"npcs": {
			"Guardian": [Vector2i(14, 14), "guardian_de_las_gemas", Vector2i.DOWN, "Guardián de las gemas"],
			"Guardiana": [Vector2i(10, 11), "guardiana_de_las_gemas", Vector2i.RIGHT, "Guardiana de las gemas"],
		},
	},
	{
		"nombre": "CimaDeLasGemas",
		"escena": RUTA_CIMA_GEMAS,
		"script": "res://scripts/niveles/cima_de_las_gemas.gd",
		# Cima de las gemas (mundo.md 13, mapa 3; historia.md cap. 6, escenas 3-4): se sale de la boca de la cueva
		# (14-15,16), abajo en el centro. El suelo de abajo (9-25,17-19) lleva a la izquierda a la escalera de abajo
		# (8-10,17-19), al rellano de la hoguera (4-8,15-17) y a la escalera de arriba (8-11,12-15), que sube a la plaza
		# redonda (10-19,7-13). En el centro, la piedra que parece un rubí sobre su pedestal (14-15,5-9); detrás, el
		# sendero de la cerca (12-17,4-6). A la izquierda, la escalera (9-10,6-8) y la terraza de la hoguera (3-9,7-10).
		"mapa": [
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMMMMMMMM..MM..MMMMMMMMMMMM",
			"MMMMMMMMMM....MM..MMMMMMMMMMMM",
			"MMM.M.MMM.....MM...MMMMMMMMMMM",
			"MMM.M.........MM....MMMMMMMMMM",
			"MMM..MM.M.....MM....MMMMMMMMMM",
			"MMM.....M...........MMMMMMMMMM",
			"MMMMMMMMMM..........MMMMMMMMMM",
			"MMMMMMMMMM..M......MMMMMMMMMMM",
			"MMMMMMMMM..MM....MMMMMMMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMMM....M......MMMM.MMMMMMMM",
			"MMMMM....MMMMM..MMMMM..MMMMMMM",
			"MMMM..MM...M......MM....MMMMMM",
			"MMMM..MMM..M......M.......MMMM",
			"MMMMMMMMM................MMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(14, 17), Vector2i.DOWN],
			"Sur": [Vector2i(14, 17), Vector2i.DOWN],
		},
		"salidas": {
			"SalidaSur": [Vector2i(14, 16), RUTA_CAMINO_ALTO, "Norte"],
			"SalidaSur2": [Vector2i(15, 16), RUTA_CAMINO_ALTO, "Norte"],
		},
		"npcs": {
			"Sekita": [Vector2i(14, 9), "sekita", Vector2i.DOWN, "Sekita"],
		},
	},
	{
		"nombre": "OasisCarpaRufina",
		"escena": RUTA_OASIS_CARPA_RUFINA,
		"script": SCRIPT_CASA,
		"fondo": "tienda_desierto",
		# La tienda de Rufina en el oasis: lona blanca de flecos rojos, alfombras y dos esteras (2-5,4-5), la mesa de
		# curar (9-12,3-4), cántaros en los rincones.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MM.......MMMMMM",
			"M.MMMM...MMMM.M",
			"M.MMMM........M",
			"MM.........MMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_OASIS, "CarpaRufina", 3],
		},
	},
	{
		"nombre": "OasisCarpaHarry",
		"escena": RUTA_OASIS_CARPA_HARRY,
		"script": SCRIPT_CASA,
		"fondo": "almacen_desierto",
		# La tienda de Harry en el oasis: lona blanca y cuerdas verdes, el mostrador (5-9,3-4), cajas, sacos y ánforas.
		"mapa": [
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMMMMMMMMMMMMM",
			"MMMM.MMMMM..MMM",
			"MM...MMMMM....M",
			"MM...........MM",
			"MMMM......MMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
			"MMMMMM...MMMMMM",
		],
		"puntos": {
			"Inicio": [Vector2i(7, 8), Vector2i.UP],
			"Sur": [Vector2i(7, 8), Vector2i.UP],
		},
		"salidas": {
			"Salida": [Vector2i(7, 9), RUTA_OASIS, "CarpaHarry", 3],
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
	var todo: String = "".join(mapa)
	var hierba: TileMapLayer = _capa(raiz, "HierbaAlta", tileset) if "w" in todo or "d" in todo else null
	var agua: TileMapLayer = _capa(raiz, "Agua", tileset) if "a" in todo or "d" in todo else null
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
			if c == "w" or c == "d":
				hierba.set_cell(celda, 0, _coords_atlas(Casilla.PASTO_2))
			if c == "a" or c == "d":
				agua.set_cell(celda, 0, _coords_atlas(Casilla.PASTO_2))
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
	# Objetos (tests/herramientas/objetos_mapa_dd2.py): recortes del dibujo entre la gente, ordenados por la Y de su
	# base; quien está más arriba queda detrás y quien está más abajo, delante. [Rect2i en casillas, y de la base].
	var x_hoja: int = 0
	var objetos: Array = datos.get("objetos", [])
	for i: int in objetos.size():
		var zona: Rect2i = objetos[i][0]
		var base: float = objetos[i][1]
		var objeto: Sprite2D = Sprite2D.new()
		objeto.texture = load(RUTA_FONDOS % (dibujo + "_objetos"))
		objeto.centered = false
		objeto.region_enabled = true
		objeto.region_rect = Rect2(Vector2(x_hoja, 0), zona.size * T)
		objeto.position = Vector2(zona.position.x * T, base)
		objeto.offset = Vector2(0, zona.position.y * T - base)
		_hijo(entidades, objeto, "Objeto%d" % (i + 1), raiz)
		x_hoja += zona.size.x * T
	# Vallas: como los techos, pero no se vuelven transparentes (una baranda delante de quien pasa por detrás).
	var vallas: Array = datos.get("vallas", [])
	for i: int in vallas.size():
		var zona: Rect2i = vallas[i]
		var valla: Sprite2D = Sprite2D.new()
		valla.texture = load(RUTA_FONDOS % (dibujo + "_techos"))
		valla.centered = false
		valla.region_enabled = true
		valla.region_rect = Rect2(zona.position * T, zona.size * T)
		valla.position = Vector2(zona.position * T)
		_hijo(primer_plano, valla, "Valla%d" % (i + 1), raiz)

	return raiz


## Lava animada: se ve por los huecos transparentes del fondo.
func _lava(raiz: Node, escena: String) -> void:
	var lava: Sprite2D = Sprite2D.new()
	lava.set_script(load(SCRIPT_LLAMA))
	lava.set(&"segundos_cuadro", 0.2)
	lava.texture = load("res://assets/sprites/mapas/efectos/lava_%s.png" % escena)
	lava.hframes = 8
	lava.centered = false
	_hijo(raiz, lava, "Lava", raiz)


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
