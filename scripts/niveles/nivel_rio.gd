class_name NivelRio
extends NivelBosque
## Base de los mapas de los ríos (mundo.md 10; historia.md, capítulo 3): la música y el ambiente de los ríos,
## el fondo de combate de la orilla y, en el aire, polen y hojas que lleva la brisa del agua
## (AtmosferaNivel.Bioma.RIO). Toda la gente de los ríos saluda con "¡Agua clara!" y se responde
## "¡Y corriente!" (personajes.md, el saludo de los ríos). Rufina y Harry atienden como en el bosque.

const SALUDO: String = "¡Agua clara!"


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.RIO


func _zona() -> String:
	return "rios"


func _escenario_combate() -> String:
	return "rio"


## Prepara a un entrenador de paso: `datos` = [bandera, equipo, textos]. Reta al verte pasar.
func preparar_entrenador(npc: Npc, datos: Array) -> void:
	npc.accion = func(_j: Node) -> void:
		await luchar_entrenador(npc, datos[0], datos[1], datos[2])
	vigilar(npc, datos[0])
