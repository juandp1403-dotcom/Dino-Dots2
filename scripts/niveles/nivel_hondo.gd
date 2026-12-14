class_name NivelHondo
extends NivelBosque
## Base de los mapas del Bosque Hondo (mundo.md 9, mapa 3; historia.md, escena 7): el bosque oscuro que baja de
## la ladera hacia los ríos. Música del bosque, fondo de combate del Hondo y, bajo las copas, luciérnagas,
## esporas y alguna hoja que cae sin viento (AtmosferaNivel.Bioma.HONDO).


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.HONDO


func _escenario_combate() -> String:
	return "hondo"


## Prepara a un entrenador de paso: `datos` = [bandera, equipo, textos]. Reta al verte pasar.
func preparar_entrenador(npc: Npc, datos: Array) -> void:
	npc.accion = func(_j: Node) -> void:
		await luchar_entrenador(npc, datos[0], datos[1], datos[2])
	vigilar(npc, datos[0])
