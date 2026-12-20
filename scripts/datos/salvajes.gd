class_name Salvajes
extends RefCounted
## Dinos salvajes de cada mapa (mundo.md 3 y 8; GDD 6.3.2). Salen al pisar la hierba alta: un
## `Balance.PROB_ENCUENTRO` % por paso. Cada parche puede tener su propia tabla (el raro de la zona
## sale en el parche escondido).
##
## TABLAS[mapa][parche] = [{"especie", "peso", "min", "max"}]. El peso es su probabilidad en %:
## común 25–35, poco común 10–15, raro 5 o menos (mundo.md 3). Cada tabla suma 100.
## PARCHES[mapa] = {parche: Rect2i en casillas}; la hierba que no cae en ninguno usa "comun".

const COMUN: String = "comun"

## La cueva helada: la misma tabla en sus 3 mapas.
const TABLA_GLACIAR: Dictionary = {
	COMUN: [
		{"especie": &"criolophus", "peso": 35, "min": 8, "max": 10},
		{"especie": &"pachydomo", "peso": 35, "min": 8, "max": 10},
		{"especie": &"mamuthus", "peso": 30, "min": 8, "max": 10},
	],
	"pared": [
		{"especie": &"criolophus", "peso": 35, "min": 8, "max": 10},
		{"especie": &"pachydomo", "peso": 35, "min": 8, "max": 10},
		{"especie": &"mamuthus", "peso": 25, "min": 8, "max": 10},
		{"especie": &"minmetal", "peso": 5, "min": 9, "max": 10},
	],
}

const TABLA_HONDO: Dictionary = {
	COMUN: [
		{"especie": &"parasiphon", "peso": 34, "min": 12, "max": 14},
		{"especie": &"brontopress", "peso": 28, "min": 12, "max": 14},
		{"especie": &"saberbeast", "peso": 28, "min": 12, "max": 14},
		{"especie": &"uthabite", "peso": 5, "min": 14, "max": 14},
		{"especie": &"quetzalodon", "peso": 5, "min": 14, "max": 14},
	],
}
## Puerto Junco (mundo.md 10, mapa 1): los juncos de la orilla, al llegar del Bosque Hondo (14–16).
const TABLA_PUERTO: Dictionary = {
	COMUN: [
		{"especie": &"manglespino", "peso": 35, "min": 14, "max": 16},
		{"especie": &"dunkletipus", "peso": 35, "min": 14, "max": 16},
		{"especie": &"ferroboa", "peso": 15, "min": 14, "max": 16},
		{"especie": &"estegostrius", "peso": 15, "min": 14, "max": 16},
	],
}
## Aldea Tres Ríos (mundo.md 10, mapa 2): los juncos de las afueras (15–18). Fulgopetauro, raro y desde el 16.
const TABLA_TRES_RIOS: Dictionary = {
	COMUN: [
		{"especie": &"manglespino", "peso": 38, "min": 15, "max": 18},
		{"especie": &"ferroboa", "peso": 38, "min": 15, "max": 18},
		{"especie": &"estegostrius", "peso": 18, "min": 15, "max": 18},
		{"especie": &"fulgopetauro", "peso": 6, "min": 16, "max": 18},
	],
}
## Río Grande (mundo.md 10, mapa 3; 17–20): los juncos de las islas y, montado, el agua profunda (sufijo "_agua",
## NivelDD2.SUFIJO_AGUA). Diploquake y Stygiferro, raros desde el 17; Shastatitan, raro desde el 18.
const TABLA_RIO_GRANDE: Dictionary = {
	COMUN: [
		{"especie": &"manglespino", "peso": 80, "min": 17, "max": 20},
		{"especie": &"diploquake", "peso": 10, "min": 17, "max": 20},
		{"especie": &"stygiferro", "peso": 10, "min": 17, "max": 20},
	],
}
const TABLA_RIO_GRANDE_AGUA: Dictionary = {
	COMUN: [
		{"especie": &"ictiorey", "peso": 42, "min": 17, "max": 20},
		{"especie": &"dunkletipus", "peso": 42, "min": 17, "max": 20},
		{"especie": &"spirokraken", "peso": 10, "min": 17, "max": 20},
		{"especie": &"shastatitan", "peso": 6, "min": 18, "max": 20},
	],
}
## Pantano Relámpago (18–21, mundo.md 10, mapa 4): juncos entre las raíces del manglar. Lambeaurorus y Glacitaurus,
## raros (18+). En el agua profunda alrededor del pueblo, los dinos de agua del río y Ferroboa.
const TABLA_PANTANO: Dictionary = {
	COMUN: [
		{"especie": &"manglespino", "peso": 34, "min": 18, "max": 21},
		{"especie": &"ferroboa", "peso": 30, "min": 18, "max": 21},
		{"especie": &"voltardilla", "peso": 26, "min": 18, "max": 21},
		{"especie": &"lambeaurorus", "peso": 5, "min": 18, "max": 21},
		{"especie": &"glacitaurus", "peso": 5, "min": 18, "max": 21},
	],
}
const TABLA_PANTANO_AGUA: Dictionary = {
	COMUN: [
		{"especie": &"dunkletipus", "peso": 35, "min": 18, "max": 21},
		{"especie": &"ictiorey", "peso": 30, "min": 18, "max": 21},
		{"especie": &"ferroboa", "peso": 25, "min": 18, "max": 21},
		{"especie": &"spirokraken", "peso": 10, "min": 19, "max": 21},
	],
}
## Dunas Blancas (20–23): matorral seco. Hieratorei y Titanis, raros, en el parche escondido tras la carpa.
## Oasis Hueso (mundo.md 3.4): el matorral seco de las afueras, junto a la presa.
const TABLA_OASIS: Dictionary = {
	COMUN: [
		{"especie": &"phorusrhacos", "peso": 40, "min": 21, "max": 23},
		{"especie": &"minmetal", "peso": 40, "min": 21, "max": 23},
		{"especie": &"carnivex", "peso": 20, "min": 21, "max": 23},
	],
}
## Cañón de los Huesos (mundo.md 11, mapa 3; 23-26): dos parches entre los huesos; Meganflow y Ankylomaza, raros.
const TABLA_CANON: Dictionary = {
	COMUN: [
		{"especie": &"carnivex", "peso": 40, "min": 23, "max": 26},
		{"especie": &"titanis", "peso": 35, "min": 23, "max": 26},
		{"especie": &"hieratorei", "peso": 15, "min": 23, "max": 26},
		{"especie": &"meganflow", "peso": 5, "min": 23, "max": 26},
		{"especie": &"ankylomaza", "peso": 5, "min": 23, "max": 26},
	],
}
## Forja de Obsidiana, las afueras hacia los volcanes (mundo.md 11, mapa 4; 24-26): Ankylomaza, raro.
const TABLA_FORJA: Dictionary = {
	COMUN: [
		{"especie": &"minmetal", "peso": 45, "min": 24, "max": 26},
		{"especie": &"carnivex", "peso": 45, "min": 24, "max": 26},
		{"especie": &"ankylomaza", "peso": 10, "min": 24, "max": 26},
	],
}
## Campos de Ceniza (25–27): hierba de ceniza. Dracobeast común; Arctodus, Carnopress y Uthabite, menos;
## Angusurus, raro, solo en el parche escondido tras las rocas de la izquierda.
const TABLA_CAMPOS: Dictionary = {
	COMUN: [
		{"especie": &"dracobeast", "peso": 40, "min": 25, "max": 27},
		{"especie": &"arctodus", "peso": 20, "min": 25, "max": 27},
		{"especie": &"carnopress", "peso": 20, "min": 25, "max": 27},
		{"especie": &"uthabite", "peso": 20, "min": 25, "max": 27},
	],
	"escondido": [
		{"especie": &"dracobeast", "peso": 35, "min": 25, "max": 27},
		{"especie": &"arctodus", "peso": 20, "min": 25, "max": 27},
		{"especie": &"carnopress", "peso": 20, "min": 25, "max": 27},
		{"especie": &"uthabite", "peso": 15, "min": 25, "max": 27},
		{"especie": &"angusurus", "peso": 10, "min": 26, "max": 27},
	],
}
## Termas del Vapor (mundo.md 3.5, mapa 2): las afueras, entre las pozas de barro. Meganflow, raro.
## Risco de las Fumarolas (mundo.md 12, mapa 3): Hieratorei común; Titanis y Dracobeast menos; Argelenken, raro,
## solo en la hierba pegada a las fumarolas (la columna de cada parche que da a su fumarola).
const RISCO_FUMAROLAS_COMUN: Array = [
	{"especie": &"hieratorei", "peso": 60, "min": 26, "max": 28},
	{"especie": &"titanis", "peso": 20, "min": 26, "max": 28},
	{"especie": &"dracobeast", "peso": 20, "min": 26, "max": 28},
]
const RISCO_FUMAROLAS_VAPOR: Array = [
	{"especie": &"hieratorei", "peso": 54, "min": 26, "max": 28},
	{"especie": &"titanis", "peso": 18, "min": 26, "max": 28},
	{"especie": &"dracobeast", "peso": 18, "min": 26, "max": 28},
	{"especie": &"argelenken", "peso": 10, "min": 27, "max": 28},
]
const TABLA_RISCO_FUMAROLAS: Dictionary = {
	COMUN: RISCO_FUMAROLAS_COMUN,
	"fumarola_oeste": RISCO_FUMAROLAS_VAPOR,
	"fumarola_este": RISCO_FUMAROLAS_VAPOR,
}
## Ciudad Ceniza (mundo.md 12, mapa 4): el parche de las afueras, camino de Tova.
const TABLA_CIUDAD_CENIZA: Dictionary = {
	COMUN: [
		{"especie": &"dracobeast", "peso": 40, "min": 27, "max": 28},
		{"especie": &"arctodus", "peso": 40, "min": 27, "max": 28},
		{"especie": &"carnopress", "peso": 20, "min": 27, "max": 28},
	],
}
## Subida a Tova (mundo.md 12, mapa 5; 5, rutas legendarias): los tres parches de ceniza del camino al cráter. Solo
## aquí salen Jabalodon (poco común) y Entherror (raro), que comparten el Fuego con Lavasuchus.
const TABLA_SUBIDA_TOVA: Dictionary = {
	COMUN: [
		{"especie": &"dracobeast", "peso": 32, "min": 27, "max": 29},
		{"especie": &"arctodus", "peso": 32, "min": 27, "max": 29},
		{"especie": &"angusurus", "peso": 12, "min": 28, "max": 29},
		{"especie": &"jabalodon", "peso": 14, "min": 27, "max": 29},
		{"especie": &"pyrobeast", "peso": 5, "min": 29, "max": 30},
		{"especie": &"entherror", "peso": 5, "min": 29, "max": 30},
	],
}
## Camino alto (mundo.md 13, mapa 2): los parches de cristales, con dinos raros y fuertes.
const TABLA_CAMINO_ALTO: Dictionary = {
	COMUN: [
		{"especie": &"ankylomaza", "peso": 30, "min": 28, "max": 30},
		{"especie": &"stygiferro", "peso": 30, "min": 28, "max": 30},
		{"especie": &"glacitaurus", "peso": 25, "min": 28, "max": 30},
		{"especie": &"argelenken", "peso": 15, "min": 29, "max": 30},
	],
}
const TABLA_TERMAS: Dictionary = {
	COMUN: [
		{"especie": &"arctodus", "peso": 43, "min": 25, "max": 27},
		{"especie": &"carnivex", "peso": 43, "min": 25, "max": 27},
		{"especie": &"meganflow", "peso": 10, "min": 26, "max": 27},
		# El dragón de agua, muy raro, entre el vapor de las termas (el autor).
		{"especie": &"elasmodraco", "peso": 4, "min": 26, "max": 27},
	],
}
## Santuarios de los legendarios (mundo.md 5 y 16; tras el 6.º líder), del 26 al 29.
## Lago de la Cumbre: la hierba escarchada de las orillas; Beipiaosaurus, poco común.
const TABLA_LAGO_CUMBRE: Dictionary = {
	COMUN: [
		{"especie": &"glacitaurus", "peso": 30, "min": 26, "max": 29},
		{"especie": &"aenoborus", "peso": 30, "min": 26, "max": 29},
		{"especie": &"tundruthus", "peso": 28, "min": 26, "max": 29},
		{"especie": &"beipiaosaurus", "peso": 12, "min": 26, "max": 28},
	],
}
## …y su agua honda: Shastatitan y Quetzalodon; Elasmodraco, muy raro.
const TABLA_LAGO_CUMBRE_AGUA: Dictionary = {
	COMUN: [
		{"especie": &"shastatitan", "peso": 48, "min": 26, "max": 29},
		{"especie": &"quetzalodon", "peso": 47, "min": 26, "max": 29},
		{"especie": &"elasmodraco", "peso": 5, "min": 26, "max": 28},
	],
}
## Cima helada: los del frío; Beipiaosaurus poco común y Therizinosaurus raro.
const TABLA_CIMA: Dictionary = {
	COMUN: [
		{"especie": &"glacitaurus", "peso": 28, "min": 26, "max": 29},
		{"especie": &"aenoborus", "peso": 28, "min": 26, "max": 29},
		{"especie": &"tundruthus", "peso": 28, "min": 26, "max": 29},
		{"especie": &"beipiaosaurus", "peso": 11, "min": 26, "max": 28},
		{"especie": &"therizinosaurus", "peso": 5, "min": 27, "max": 29},
	],
}
## Bosque encantado: Lambeaurorus, Diploquake y Mirambique; Komodo poco común y Megalania raro.
const TABLA_ENCANTADO: Dictionary = {
	COMUN: [
		{"especie": &"lambeaurorus", "peso": 28, "min": 26, "max": 29},
		{"especie": &"diploquake", "peso": 28, "min": 26, "max": 29},
		{"especie": &"mirambique", "peso": 28, "min": 26, "max": 29},
		{"especie": &"komodo", "peso": 11, "min": 26, "max": 28},
		{"especie": &"megalania", "peso": 5, "min": 27, "max": 29},
	],
}
## Pirámide del Gran Lago: el parche de juncos de la orilla, con Wakaleo (poco común) y Thylacoleo (raro).
const TABLA_PIRAMIDE: Dictionary = {
	COMUN: [
		{"especie": &"wakaleo", "peso": 75, "min": 26, "max": 28},
		{"especie": &"thylacoleo", "peso": 25, "min": 27, "max": 29},
	],
}
## …y el lago alrededor de la isla (como el Río Grande, más fuertes).
const TABLA_PIRAMIDE_AGUA: Dictionary = {
	COMUN: [
		{"especie": &"shastatitan", "peso": 50, "min": 26, "max": 28},
		{"especie": &"quetzalodon", "peso": 50, "min": 26, "max": 28},
	],
}

const TABLA_DUNAS: Dictionary = {
	COMUN: [
		{"especie": &"phorusrhacos", "peso": 35, "min": 20, "max": 22},
		{"especie": &"carnivex", "peso": 35, "min": 20, "max": 22},
		{"especie": &"minmetal", "peso": 30, "min": 20, "max": 22},
	],
	"escondido": [
		{"especie": &"phorusrhacos", "peso": 30, "min": 21, "max": 23},
		{"especie": &"carnivex", "peso": 30, "min": 21, "max": 23},
		{"especie": &"minmetal", "peso": 30, "min": 21, "max": 23},
		{"especie": &"hieratorei", "peso": 5, "min": 21, "max": 23},
		{"especie": &"titanis", "peso": 5, "min": 21, "max": 23},
	],
}

const TABLAS: Dictionary = {
	# Mapa 2 · Campamento del Deshielo (5–7).
	"deshielo": {
		COMUN: [
			{"especie": &"voltardilla", "peso": 35, "min": 5, "max": 7},
			{"especie": &"criolophus", "peso": 35, "min": 5, "max": 7},
			{"especie": &"pachydomo", "peso": 30, "min": 5, "max": 7},
		],
		# La orilla helada: Pterocatcher y, escondido, Truenolobo.
		"orilla": [
			{"especie": &"pterocatcher", "peso": 45, "min": 5, "max": 7},
			{"especie": &"voltardilla", "peso": 30, "min": 5, "max": 7},
			{"especie": &"criolophus", "peso": 20, "min": 5, "max": 7},
			{"especie": &"truenolobo", "peso": 5, "min": 6, "max": 7},
		],
	},
	# Mapa 3 · Barranco Humeante (6–8). Mamuthus, en el parche grande junto a las rocas.
	"barranco": {
		COMUN: [
			{"especie": &"voltardilla", "peso": 35, "min": 6, "max": 8},
			{"especie": &"criolophus", "peso": 35, "min": 6, "max": 8},
			{"especie": &"pachydomo", "peso": 30, "min": 6, "max": 8},
		],
		"rocas": [
			{"especie": &"mamuthus", "peso": 30, "min": 6, "max": 8},
			{"especie": &"pachydomo", "peso": 30, "min": 6, "max": 8},
			{"especie": &"criolophus", "peso": 25, "min": 6, "max": 8},
			{"especie": &"voltardilla", "peso": 15, "min": 6, "max": 8},
		],
	},
	# Paso del Glaciar (8–10, mundo.md 4): en la escarcha junto a las paredes de roca sale, rara vez, Minmetal.
	"glaciar_1": TABLA_GLACIAR,
	"glaciar_2": TABLA_GLACIAR,
	"glaciar_3": TABLA_GLACIAR,
	# Afueras de Aldea Raíz (9–11, mundo.md 3.2): los helechos altos a los dos lados del camino. Veloraz
	# (Fuego) le gana a Olmo: sale a menudo, para quien eligió a Mozza.
	"raiz_afueras": {
		COMUN: [
			{"especie": &"parasiphon", "peso": 35, "min": 9, "max": 11},
			{"especie": &"veloraz", "peso": 30, "min": 9, "max": 11},
			{"especie": &"saberbeast", "peso": 15, "min": 9, "max": 11},
			{"especie": &"voltardilla", "peso": 15, "min": 9, "max": 11},
			{"especie": &"pachydomo", "peso": 5, "min": 10, "max": 11},
		],
	},
	# Sendero del Risco (11–13, mundo.md 3.2): Minmetal (Hierro) resiste a Aira, para quien eligió a Trice. En el
	# parche escondido detrás de las rocas grandes sale Mamuthus, raro.
	"risco_sendero": {
		COMUN: [
			{"especie": &"brontopress", "peso": 35, "min": 11, "max": 13},
			{"especie": &"pterocatcher", "peso": 35, "min": 11, "max": 13},
			{"especie": &"minmetal", "peso": 15, "min": 11, "max": 13},
			{"especie": &"saberbeast", "peso": 15, "min": 11, "max": 13},
		],
		"rocas": [
			{"especie": &"minmetal", "peso": 35, "min": 11, "max": 13},
			{"especie": &"pterocatcher", "peso": 30, "min": 11, "max": 13},
			{"especie": &"brontopress", "peso": 25, "min": 11, "max": 13},
			{"especie": &"mamuthus", "peso": 10, "min": 12, "max": 13},
		],
	},
	# Bosque Hondo (12–14, mundo.md 9): helechos hasta la cintura. Uthabite y Quetzalodon, raros y solo a 14.
	"bosque_hondo_1": TABLA_HONDO,
	"bosque_hondo_2": TABLA_HONDO,
	"puerto_junco": TABLA_PUERTO,
	"aldea_tres_rios": TABLA_TRES_RIOS,
	"rio_grande": TABLA_RIO_GRANDE,
	"rio_grande_agua": TABLA_RIO_GRANDE_AGUA,
	"boca_gran_lago": TABLA_RIO_GRANDE,
	"boca_gran_lago_agua": TABLA_RIO_GRANDE_AGUA,
	"pantano_relampago": TABLA_PANTANO,
	"pantano_relampago_agua": TABLA_PANTANO_AGUA,
	"dunas_blancas": TABLA_DUNAS,
	"oasis_hueso": TABLA_OASIS,
	"canon_huesos": TABLA_CANON,
	"forja_obsidiana": TABLA_FORJA,
	"campos_de_ceniza": TABLA_CAMPOS,
	"termas_del_vapor": TABLA_TERMAS,
	"risco_fumarolas": TABLA_RISCO_FUMAROLAS,
	"ciudad_ceniza": TABLA_CIUDAD_CENIZA,
	"subida_tova": TABLA_SUBIDA_TOVA,
	"camino_alto": TABLA_CAMINO_ALTO,
	"lago_cumbre": TABLA_LAGO_CUMBRE,
	"lago_cumbre_agua": TABLA_LAGO_CUMBRE_AGUA,
	"cima_helada": TABLA_CIMA,
	"bosque_encantado": TABLA_ENCANTADO,
	"piramide_lago": TABLA_PIRAMIDE,
	"piramide_lago_agua": TABLA_PIRAMIDE_AGUA,
}

const PARCHES: Dictionary = {
	# La hierba pegada a cada fumarola del Risco: ahí se ve al Argelenken.
	"risco_fumarolas": {"fumarola_oeste": Rect2i(8, 10, 1, 3), "fumarola_este": Rect2i(22, 15, 1, 3)},
	"deshielo": {"orilla": Rect2i(16, 12, 6, 6)},
	# El parche grande, junto a las rocas de abajo: ahí pastan los Mamuthus (mundo.md 8).
	"barranco": {"rocas": Rect2i(17, 12, 8, 4)},
	# La escarcha pegada a la pared de roca de cada mapa de la cueva.
	"glaciar_1": {"pared": Rect2i(3, 9, 5, 5)},
	"glaciar_2": {"pared": Rect2i(5, 12, 6, 4)},
	"glaciar_3": {"pared": Rect2i(6, 7, 8, 4)},
	# Los helechos escondidos detrás de las rocas grandes, arriba a la derecha.
	"risco_sendero": {"rocas": Rect2i(22, 2, 2, 2)},
	# El matorral de arriba a la izquierda, escondido detrás de la carpa de los nómadas.
	"dunas_blancas": {"escondido": Rect2i(3, 4, 7, 4)},
	# La hierba de ceniza de la izquierda, escondida detrás de las rocas.
	"campos_de_ceniza": {"escondido": Rect2i(6, 11, 4, 3)},
}


## La tabla del parche donde está `casilla` en `mapa` (vacía si el mapa no tiene salvajes).
static func tabla(mapa: String, casilla: Vector2i) -> Array:
	var tablas: Dictionary = TABLAS.get(mapa, {})
	for parche: String in PARCHES.get(mapa, {}):
		if PARCHES[mapa][parche].has_point(casilla) and tablas.has(parche):
			return tablas[parche]
	return tablas.get(COMUN, [])


## Sortea {"especie", "nivel"} de una tabla, o {} si está vacía.
static func sortear(entradas: Array, rng: RandomNumberGenerator) -> Dictionary:
	var total: int = 0
	for entrada: Dictionary in entradas:
		total += int(entrada["peso"])
	if total <= 0:
		return {}
	var tirada: int = rng.randi_range(1, total)
	for entrada: Dictionary in entradas:
		tirada -= int(entrada["peso"])
		if tirada <= 0:
			return {"especie": entrada["especie"], "nivel": rng.randi_range(int(entrada["min"]), int(entrada["max"]))}
	return {}
