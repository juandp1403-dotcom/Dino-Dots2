class_name Objetos
extends RefCounted
## Objetos de la mochila (GDD 11.2).

const POCION: StringName = &"pocion"
const SUPERPOCION: StringName = &"superpocion"
## Restaura los PA de un ataque.
const HIERBA: StringName = &"hierba_med"
## Hace evolucionar a un dino que ya tiene el nivel (objetos.md, GDD 6.2). Solo fuera de combate.
const AMBAR: StringName = &"ambar"

## Orden en que se muestran en la mochila.
const ORDEN: Array[StringName] = [POCION, SUPERPOCION, HIERBA, AMBAR]
## Los que se pueden usar en combate, en el orden de la mochila de combate.
const EN_COMBATE: Array[StringName] = [POCION, SUPERPOCION, HIERBA]

const DATOS: Dictionary = {
	POCION: {"nombre": "Poción", "cura": Balance.CURA_POCION, "descripcion": "Cura 20 PS."},
	SUPERPOCION: {"nombre": "Superpoción", "cura": Balance.CURA_SUPERPOCION, "descripcion": "Cura 40 PS."},
	HIERBA: {"nombre": "Hierba Med.", "cura": 0, "descripcion": "Restaura los PA de un ataque."},
	AMBAR: {"nombre": "Ámbar", "cura": 0, "descripcion": "Hace evolucionar a un dino que ya tiene el nivel."},
}


static func nombre(id: StringName) -> String:
	return DATOS[id]["nombre"]


static func restaura_pa(id: StringName) -> bool:
	return id == HIERBA


static func hace_evolucionar(id: StringName) -> bool:
	return id == AMBAR


## True si el objeto tendría algún efecto en ese dino.
static func sirve(id: StringName, dino: DinoInstancia) -> bool:
	if dino.esta_debilitado():
		return false
	if hace_evolucionar(id):
		return dino.puede_evolucionar()
	return dino.faltan_pa() if restaura_pa(id) else dino.ps_actual < dino.ps_max()


static func cura(id: StringName) -> int:
	return DATOS[id]["cura"]


static func descripcion(id: StringName) -> String:
	return DATOS[id]["descripcion"]
