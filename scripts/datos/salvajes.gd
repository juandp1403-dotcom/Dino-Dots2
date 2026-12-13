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
}

const PARCHES: Dictionary = {
	"deshielo": {"orilla": Rect2i(16, 12, 6, 6)},
	# El parche grande, junto a las rocas de abajo: ahí pastan los Mamuthus (mundo.md 8).
	"barranco": {"rocas": Rect2i(17, 12, 8, 4)},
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
