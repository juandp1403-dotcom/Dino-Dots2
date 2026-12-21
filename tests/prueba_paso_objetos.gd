extends PruebaNivel
## Los objetos de los mapas por los que se pasa por detrás (objetos_mapa_dd2.py): cada uno está entre la gente, en HD
## y en su sitio; las carpas dejan ver al jugador cuando lo tapan; y los muros de tierra bloquean: se sube por su
## escalera.

const RUTA_PRUEBA: String = "user://prueba_paso_objetos.json"
const POSICIONES: String = "res://tests/herramientas/objetos_mapas.json"
## Mapa → casilla de detrás de una carpa que tapa a quien pasa.
const TAPAN: Dictionary = {"velecium": Vector2i(22, 8), "deshielo": Vector2i(22, 4), "aldea_tres_rios": Vector2i(25, 12)}
## Mapa → casillas del borde de un muro de tierra o de roca (arriba y abajo se llega por la escalera).
const MUROS: Dictionary = {
	"pueblo_espejismo": [Vector2i(18, 8), Vector2i(19, 8), Vector2i(14, 8), Vector2i(15, 7)],
	"risco_cima": [Vector2i(12, 8), Vector2i(15, 8), Vector2i(18, 16)],
	"refugio_risco": [Vector2i(23, 10), Vector2i(20, 13)],
	"camino_alto": [Vector2i(7, 6), Vector2i(11, 8)],
	"subida_tova": [Vector2i(22, 8), Vector2i(25, 8)],
}


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 1
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	var mapas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(POSICIONES))
	for mapa: String in mapas:
		await _cargar_nivel("res://scenes/niveles/%s.tscn" % mapa)
		nivel.prob_encuentro = 0
		var mal: PackedStringArray = []
		for i: int in mapas[mapa].size():
			var dato: Array = mapas[mapa][i]
			var objeto: Sprite2D = nivel.get_node_or_null("Entidades/Objeto%d" % (i + 1))
			if objeto == null or objeto.position != Vector2(dato[0] * 16, dato[4]) or TexturaHD.escala_de(objeto.texture) <= 1.0:
				mal.append("Objeto%d" % (i + 1))
		comprobar(mal.is_empty(), "%s: sus objetos están en su sitio y en HD %s" % [mapa, mal])
		if TAPAN.has(mapa):
			await _tapan(mapa)
	var obstaculos: TileMapLayer
	for mapa: String in MUROS:
		var escena: Node = (load("res://scenes/niveles/%s.tscn" % mapa) as PackedScene).instantiate()
		obstaculos = escena.get_node("Obstaculos")
		comprobar(MUROS[mapa].all(func(c: Vector2i) -> bool: return obstaculos.get_cell_source_id(c) != -1), "%s: el muro de tierra bloquea" % mapa)
		escena.free()
	await _quien_habla_se_ve()
	_limpiar(RUTA_PRUEBA)


## Abajo del todo del mapa la cámara ya no baja más: quien habla ahí quedaba debajo de la caja de texto.
func _quien_habla_se_ve() -> void:
	await _cargar_nivel("res://scenes/niveles/velecium.tscn")
	nivel.prob_encuentro = 0
	var vecino: Node = nivel.get_node("Entidades/VecinoSalida")
	jugador.colocar(vecino.casilla + Vector2i.LEFT, Vector2i.RIGHT)
	await _fisica(10)
	vecino.decir("Hola.")
	await _esperar(func() -> bool: return dialogo.activo, 60)
	await _fisica(24)
	var y: float = vecino.get_global_transform_with_canvas().origin.y
	comprobar(y <= 105.0, "Quien habla se ve por encima de la caja de texto (y %d)" % y)
	while dialogo.activo:
		await _tocar(&"aceptar")
		await _fisica(8)
	await _fisica(24)
	comprobar(jugador.camara.offset == Vector2.ZERO, "Al terminar, la cámara vuelve a su sitio")


func _tapan(mapa: String) -> void:
	jugador.colocar(TAPAN[mapa], Vector2i.DOWN)
	await _esperar(func() -> bool: return _aclarados() > 0, 60)
	comprobar(_aclarados() > 0, "%s: la carpa deja ver a quien pasa por detrás" % mapa)
	jugador.colocar(Vector2i(nivel.get_node("Puntos").get_child(0).position / 16.0), Vector2i.DOWN)
	await _esperar(func() -> bool: return _aclarados() == 0, 60)
	comprobar(_aclarados() == 0, "%s: y al salir vuelve a verse entera" % mapa)


func _aclarados() -> int:
	return nivel.get_node("Entidades").get_children().filter(func(n: Node) -> bool:
		return n is Sprite2D and String(n.name).begins_with("Objeto") and n.modulate.a < 0.9).size()
