class_name Objetos
extends RefCounted
## Objetos de la mochila (GDD 11.2).

const POCION: StringName = &"pocion"
const SUPERPOCION: StringName = &"superpocion"
## Restaura los PA de un ataque.
const HIERBA: StringName = &"hierba_med"
## Hace evolucionar a un dino que ya tiene el nivel (objetos.md, GDD 6.2). Solo fuera de combate.
const AMBAR: StringName = &"ambar"
## Redes (objetos.md, Redes; GDD 6.3.1): atrapan dinos salvajes. Cada una mejor que la anterior.
const RED: StringName = &"red"
const RED_CUERO: StringName = &"red_cuero"
const RED_HUESO: StringName = &"red_hueso"
const RED_METALICA: StringName = &"red_metalica"
const REDES: Array[StringName] = [RED, RED_CUERO, RED_HUESO, RED_METALICA]
## La Red metálica siempre atrapa.
const SIEMPRE_ATRAPA: float = -1.0

## Orden en que se muestran en la mochila.
const ORDEN: Array[StringName] = [POCION, SUPERPOCION, HIERBA, RED, RED_CUERO, RED_HUESO, RED_METALICA, AMBAR]
## Los que se pueden usar en combate, en el orden de la mochila de combate.
const EN_COMBATE: Array[StringName] = [POCION, SUPERPOCION, HIERBA, RED, RED_CUERO, RED_HUESO, RED_METALICA]

const DATOS: Dictionary = {
	POCION: {"nombre": "Poción", "cura": Balance.CURA_POCION, "descripcion": "Cura 20 PS."},
	SUPERPOCION: {"nombre": "Superpoción", "cura": Balance.CURA_SUPERPOCION, "descripcion": "Cura 40 PS."},
	HIERBA: {"nombre": "Hierba Med.", "cura": 0, "descripcion": "Restaura los PA de un ataque."},
	AMBAR: {"nombre": "Ámbar", "cura": 0, "descripcion": "Hace evolucionar a un dino que ya tiene el nivel."},
	RED: {"nombre": "Red", "cura": 0, "red": 1.0, "descripcion": "Fibra trenzada. Atrapa dinos salvajes."},
	RED_CUERO: {"nombre": "Red de cuero", "cura": 0, "red": 1.5, "descripcion": "Atrapa mejor que la Red."},
	RED_HUESO: {"nombre": "Red de hueso", "cura": 0, "red": 2.0, "descripcion": "Pesada, con anillas de hueso. Atrapa el doble."},
	RED_METALICA: {"nombre": "Red metálica", "cura": 0, "red": SIEMPRE_ATRAPA, "descripcion": "Hierro forjado. Siempre atrapa."},
}


static func nombre(id: StringName) -> String:
	return DATOS[id]["nombre"]


static func restaura_pa(id: StringName) -> bool:
	return id == HIERBA


static func hace_evolucionar(id: StringName) -> bool:
	return id == AMBAR


static func es_red(id: StringName) -> bool:
	return id in REDES


## Cuánto multiplica la red la probabilidad de atrapar (SIEMPRE_ATRAPA = la metálica).
static func multiplicador_red(id: StringName) -> float:
	return float(DATOS[id].get("red", 0.0))


## True si el objeto tendría algún efecto en ese dino.
static func sirve(id: StringName, dino: DinoInstancia) -> bool:
	if dino.esta_debilitado() or es_red(id):
		return false
	if hace_evolucionar(id):
		return dino.puede_evolucionar()
	return dino.faltan_pa() if restaura_pa(id) else dino.ps_actual < dino.ps_max()


static func cura(id: StringName) -> int:
	return DATOS[id]["cura"]


static func descripcion(id: StringName) -> String:
	return DATOS[id]["descripcion"]
