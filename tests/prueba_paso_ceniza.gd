extends PruebaNivel
## Ciudad Ceniza: el fuego, las hamacas y las palmeras de la plaza solo bloquean su base. Se camina por detrás de
## las antorchas y de las hamacas, y quien pasa por detrás se dibuja detrás (orden por la Y de la base).

const ESCENA: String = "res://scenes/niveles/ciudad_ceniza.tscn"
const RUTA_PRUEBA: String = "user://prueba_paso_ceniza.json"
## Casillas de detrás de cada objeto [casilla, objeto].
const DETRAS: Array = [
	[Vector2i(12, 14), "Objeto1"], [Vector2i(17, 14), "Objeto2"], [Vector2i(10, 12), "Objeto3"],
	[Vector2i(8, 15), "Objeto4"], [Vector2i(9, 15), "Objeto4"], [Vector2i(21, 16), "Objeto5"], [Vector2i(20, 14), "Objeto8"],
]
const BASES: Array[Vector2i] = [Vector2i(12, 15), Vector2i(17, 15), Vector2i(10, 13)]


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA)
	nivel.prob_encuentro = 0
	for par: Array in DETRAS:
		var objeto: Sprite2D = nivel.get_node("Entidades/" + par[1])
		jugador.colocar(par[0], Vector2i.DOWN)
		comprobar(objeto.position.y > jugador.position.y, "En %s se está detrás de %s" % [par[0], par[1]])
	# De la plaza al patio del abuelo, por debajo de su hamaca, y por detrás de la antorcha.
	jugador.colocar(Vector2i(13, 14), Vector2i.LEFT)
	await _fisica(2)
	for paso: Array in [[&"mover_izquierda", Vector2i(12, 14)], [&"mover_izquierda", Vector2i(11, 14)], [&"mover_izquierda", Vector2i(10, 14)],
			[&"mover_izquierda", Vector2i(9, 14)], [&"mover_izquierda", Vector2i(8, 14)], [&"mover_abajo", Vector2i(8, 15)], [&"mover_abajo", Vector2i(8, 16)]]:
		_tecla(paso[0], true)
		await _esperar(func() -> bool: return jugador.casilla == paso[1], 60)
		_tecla(paso[0], false)
		await _fisica(20)
		comprobar(jugador.casilla == paso[1], "Se pasa a %s (%s)" % [paso[1], jugador.casilla])
	for base: Vector2i in BASES:
		comprobar((nivel.get_node("Obstaculos") as TileMapLayer).get_cell_source_id(base) != -1, "La base %s sí bloquea" % base)
	_limpiar(RUTA_PRUEBA)
