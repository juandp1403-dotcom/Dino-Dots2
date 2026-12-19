class_name NivelDesierto
extends NivelBosque
## Base de los mapas del desierto (mundo.md 11; historia.md, capítulo 4): la música del desierto, el viento con
## arena que no para (AtmosferaNivel.Bioma.DESIERTO) y el fondo de combate de las dunas. La gente es ruda y
## seca: no saluda (personajes.md). Rufina y Harry atienden como en el bosque.


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.DESIERTO


func _zona() -> String:
	return "desierto"


func _escenario_combate() -> String:
	return "dunas"


## Prepara a un entrenador de paso: `datos` = [bandera, equipo, textos]. Reta al verte pasar.
func preparar_entrenador(npc: Npc, datos: Array) -> void:
	npc.accion = func(_j: Node) -> void:
		await luchar_entrenador(npc, datos[0], datos[1], datos[2])
	vigilar(npc, datos[0])
