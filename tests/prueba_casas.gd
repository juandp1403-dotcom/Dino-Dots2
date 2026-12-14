extends PruebaNivel
## Casas abiertas del Bosque y del Refugio (CasaDD2): se entra por la puerta del mapa, dentro cada cosa del
## dibujo se mira, el regalo se da una sola vez y al salir se vuelve delante de la puerta.

const RUTA_PRUEBA: String = "user://prueba_casas.json"
const NIVELES: String = "res://scenes/niveles/"
## [mapa de fuera, casilla delante de la puerta (se sube para entrar), casa].
const CASAS: Array = [
	["aldea_raiz", Vector2i(5, 14), "aldea_carpa_rufina"],
	["aldea_raiz", Vector2i(24, 14), "aldea_carpa_harry"],
	["refugio_risco", Vector2i(4, 14), "refugio_carpa_rufina"],
	["refugio_risco", Vector2i(10, 14), "refugio_carpa_harry"],
	["refugio_risco", Vector2i(11, 8), "refugio_cueva_1"],
	["refugio_risco", Vector2i(17, 8), "refugio_cueva_2"],
	["refugio_risco", Vector2i(23, 8), "refugio_cueva_3"],
]
const VECINAS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 1
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for casa: Array in CASAS:
		await _probar(NIVELES + casa[0] + ".tscn", casa[1], NIVELES + casa[2] + ".tscn")
	_limpiar(RUTA_PRUEBA)


func _probar(fuera: String, delante: Vector2i, ruta_casa: String) -> void:
	var nombre: String = ruta_casa.get_file().get_basename()
	await _cargar_nivel(fuera)
	jugador.colocar(delante, Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ruta_casa, "%s: se entra por la puerta (%s)" % [nombre, current_scene.scene_file_path.get_file()])
	if current_scene.scene_file_path != ruta_casa:
		return
	var cosas: Array[Node] = []
	var regalo: Node = null
	for nodo: Node in nivel.get_node("Entidades").get_children():
		if String(nodo.name).begins_with("Cosa_"):
			cosas.append(nodo)
		elif String(nodo.name).begins_with("Regalo_"):
			regalo = nodo
	comprobar(cosas.size() >= 3 and regalo != null, "%s: tiene cosas que mirar (%d) y un regalo" % [nombre, cosas.size()])
	var miradas: int = 0
	for cosa: Node in cosas:
		if await _mirar(cosa):
			miradas += 1
		await _cerrar_dialogo()
	comprobar(miradas == cosas.size(), "%s: cada cosa se mira (%d de %d)" % [nombre, miradas, cosas.size()])
	if regalo != null:
		var objeto: StringName = regalo.get_meta(&"objeto")
		var antes: int = estado.cantidad_objeto(objeto)
		await _mirar(regalo)
		await _cerrar_dialogo()
		comprobar(estado.cantidad_objeto(objeto) == antes + 1, "%s: el regalo da %s" % [nombre, objeto])
		await _mirar(regalo)
		await _cerrar_dialogo()
		comprobar(estado.cantidad_objeto(objeto) == antes + 1, "%s: …solo una vez" % nombre)
	# Afuera: desde la entrada, bajando, se vuelve delante de la puerta.
	jugador.colocar(_casilla_punto("Sur"), Vector2i.DOWN)
	await _fisica(2)
	await _salir_hacia(&"mover_abajo")
	comprobar(current_scene.scene_file_path == fuera and jugador.casilla == delante,
		"%s: al salir se vuelve delante de la puerta (%s %s)" % [nombre, current_scene.scene_file_path.get_file(), jugador.casilla])


## Se pone en una casilla libre junto a la cosa, mirándola, y pulsa `aceptar` (hasta 3 veces: la primera
## pulsación tras cargar un mapa a veces se pierde). Devuelve si se abrió el diálogo.
func _mirar(cosa: Node) -> bool:
	var casilla: Vector2i = Vector2i(((cosa as Node2D).position / 16.0).floor())
	var obstaculos: TileMapLayer = nivel.get_node("Obstaculos")
	for d: Vector2i in VECINAS:
		var datos: TileData = obstaculos.get_cell_tile_data(casilla + d)
		if datos != null and datos.get_collision_polygons_count(0) > 0:
			continue
		jugador.colocar(casilla + d, -d)
		await _fisica(2)
		for intento: int in 3:
			await _tocar(&"aceptar")
			await _fisica(4)
			if dialogo.activo:
				return true
		return false
	return false


func _casilla_punto(punto: String) -> Vector2i:
	return Vector2i(((nivel.get_node("Puntos/" + punto) as Node2D).position / 16.0).floor())
