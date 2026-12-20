class_name NivelCumbre
extends NivelBosque
## Base de los dos mapas de la Cumbre (mundo.md 16): el Lago de la Cumbre y la Cima helada. Frío de tundra
## (música, viento y nieve), pero con su propio fondo de combate: el hielo de la montaña.


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.TUNDRA


func _zona() -> String:
	return "tundra"


func _escenario_combate() -> String:
	return "cumbre"
