extends PruebaBase
## El Mapa de la madre (MapaMundo, PantallaMapa): coincide con los niveles del juego, anota los lugares
## visitados (y los guarda), está en la mochila como objeto clave y se abre desde ella; el cursor salta entre
## lugares, la caja cuenta cada uno y la estrella marca por dónde sigue la historia. Pueblo Espejismo no se ve
## hasta que la madre lo marca.

const ESCENA_MENU: String = "res://scenes/ui/menu_pausa.tscn"
const CARPETA_NIVELES: String = "res://scenes/niveles/"
const MAX_CUADROS: int = 600

var _estado: Node
## MapaMundo, cargado al empezar (usa EstadoJuego, que no existe al compilar la prueba).
var M: GDScript
var _menu: Node
var _terminado: Array[bool] = [false]


func ejecutar() -> void:
	_estado = autoload("EstadoJuego")
	M = load("res://scripts/datos/mapa_mundo.gd")
	_datos()
	_guardado()
	await _pantalla()


func _datos() -> void:
	var fuera: Array[StringName] = []
	for id: StringName in M.LUGARES:
		var p: Vector2i = M.LUGARES[id]["pos"]
		if not Rect2i(4, 4, 232, 152).has_point(p):
			fuera.append(id)
	comprobar(fuera.is_empty(), "Todos los lugares caen dentro del dibujo (%s)" % [fuera])
	var sin_lugar: Array[String] = []
	for archivo: String in DirAccess.get_files_at(CARPETA_NIVELES):
		if archivo.ends_with(".tscn") and M.lugar_de_escena(CARPETA_NIVELES + archivo) == &"":
			sin_lugar.append(archivo)
	comprobar(sin_lugar.is_empty(), "Cada nivel del juego pertenece a un lugar del Mapa (%s)" % [sin_lugar])
	var malos: Array = []
	for camino: Array in M.CAMINOS:
		if not (M.LUGARES.has(camino[0]) and M.LUGARES.has(camino[1])):
			malos.append(camino)
	for paso: Array in M.GUIA:
		if not M.LUGARES.has(paso[2]):
			malos.append(paso)
	comprobar(malos.is_empty(), "Caminos y guía nombran lugares que existen (%s)" % [malos])
	var pueblos: int = M.LUGARES.keys().filter(func(id: StringName) -> bool: return M.es_pueblo(id)).size()
	comprobar(pueblos >= 10, "Hay pueblos (cuadros grandes) y rutas (%d pueblos)" % pueblos)
	comprobar(M.lugar_de_escena("res://scenes/niveles/velecium_cueva.tscn") == &"velecium"
		and M.lugar_de_escena("res://scenes/niveles/pantano_carpa_harry.tscn") == &"pantano"
		and M.lugar_de_escena("res://scenes/niveles/glaciar_2.tscn") == &"glaciar", "Los interiores y las cuevas cuentan como su lugar")


func _guardado() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	_estado.nueva_partida(_estado.PERSONAJE_MUJER, "Prueba", rng)
	comprobar(_estado.lugares_visitados.is_empty(), "Partida nueva: sin lugares visitados")
	comprobar(&"espejismo" not in M.visibles(), "Pueblo Espejismo no sale en el Mapa al empezar")
	_estado.poner_bandera(M.BANDERA_ESPEJISMO)
	comprobar(&"espejismo" in M.visibles(), "…y sale cuando la madre lo marca")
	_estado.poner_bandera(M.BANDERA_ESPEJISMO, false)
	_estado.visitar_lugar("res://scenes/niveles/velecium_cueva.tscn")
	_estado.visitar_lugar("res://scenes/niveles/velecium.tscn")
	_estado.visitar_lugar("res://scenes/niveles/deshielo.tscn")
	comprobar(_estado.lugares_visitados == [&"velecium", &"deshielo"], "Se anota cada lugar una vez (%s)" % [_estado.lugares_visitados])
	var datos: Dictionary = _estado.a_diccionario()
	_estado.reiniciar()
	_estado.desde_diccionario(datos)
	comprobar(_estado.lugares_visitados == [&"velecium", &"deshielo"], "Los lugares visitados se guardan y se cargan")
	comprobar(_estado.cantidad_objeto(Objetos.MAPA) == 0, "Sin la madre, no hay Mapa en la mochila")
	# Una partida de antes del Mapa: la madre ya lo dio y el jugador está en Aldea Tres Ríos.
	datos.erase("lugares_visitados")
	datos["banderas"]["mapa_de_madre"] = true
	datos["escena_actual"] = "res://scenes/niveles/tres_rios_carpa_rufina.tscn"
	_estado.desde_diccionario(datos)
	comprobar(_estado.cantidad_objeto(Objetos.MAPA) == 1, "Partida vieja con la bandera de la madre: el Mapa aparece en la mochila")
	comprobar(_estado.lugar_visitado(&"puerto_junco") and _estado.lugar_visitado(&"tres_rios") and _estado.lugar_visitado(&"glaciar")
		and not _estado.lugar_visitado(&"rio_grande") and not _estado.lugar_visitado(&"piramide"),
		"…y cuenta como visitado el camino hasta donde está (%s)" % [_estado.lugares_visitados])
	comprobar(Objetos.es_clave(Objetos.MAPA) and Objetos.MAPA in load("res://scripts/ui/pantalla_mochila.gd").objetos_de(2),
		"El Mapa es un objeto clave del bolsillo OBJETOS")
	comprobar(ResourceLoader.exists("res://assets/sprites/ui/objetos/mapa.png") and ResourceLoader.exists("res://assets/sprites/ui/mapa_mundo.png"),
		"El Mapa tiene icono y dibujo del mundo")


func _pantalla() -> void:
	_estado.escena_actual = "res://scenes/niveles/aldea_tres_rios.tscn"
	_estado.banderas.clear()
	for bandera: StringName in [&"lena_tribu_recibida", &"lider_nevra_vencida", &"rival_glaciar_hecho", &"banda_bellota_vencida",
			&"lider_olmo_vencido", &"semilla_juntos", &"lider_aira_vencida", &"semilla_plantada", &"rival_puerto_hecho",
			&"estruendo_se_fue", &"mapa_de_madre"]:
		_estado.poner_bandera(bandera)
	comprobar(M.objetivo()[1] == &"tres_rios" and M.objetivo()[0].contains("Caudal"), "La guía: falta vencer a Caudal (%s)" % [M.objetivo()])
	_estado.dar_dino_inicial(&"t_rey")
	_menu = (load(ESCENA_MENU) as PackedScene).instantiate()
	root.add_child(_menu)
	_abrir_menu()
	await _cuadros(4)
	# MOCHILA → bolsillo OBJETOS (dos a la derecha) → el Mapa, el primero.
	await _tocar(&"mover_abajo")
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return _menu.mochila != null and _menu.mochila.lista.activo)
	await _tocar(&"mover_derecha")
	await _tocar(&"mover_derecha")
	await _cuadros(4)
	comprobar(_menu.mochila.ids.size() > 0 and _menu.mochila.ids[0] == Objetos.MAPA, "En OBJETOS, el Mapa va primero (%s)" % [_menu.mochila.ids])
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return _menu.mapa != null and _menu.mapa.esta_abierta())
	var mapa: Node = _menu.mapa
	if mapa == null:
		return
	comprobar(mapa.aqui == &"tres_rios" and mapa.cursor == &"tres_rios", "Abre con el cursor donde está el jugador (%s)" % mapa.cursor)
	comprobar(mapa.meta == &"tres_rios", "La estrella marca la meta")
	comprobar(mapa._titulo.text == "Aldea Tres Ríos" and mapa._tipo.text.contains("Pueblo") and mapa._tipo.text.contains("Estás aquí"),
		"La caja dice el nombre, que es un pueblo y que estás aquí (%s)" % mapa._tipo.text)
	comprobar(mapa._objetivo.text.contains("Caudal"), "La franja dice por dónde seguir (%s)" % mapa._objetivo.text)
	await _tocar(&"mover_arriba")
	comprobar(mapa.cursor == &"puerto_junco", "Arriba: Puerto Junco (%s)" % mapa.cursor)
	await _tocar(&"mover_abajo")
	await _tocar(&"mover_abajo")
	comprobar(mapa.cursor == &"rio_grande" and mapa._tipo.text.contains("Ruta") and mapa._tipo.text.contains("Sin visitar"),
		"Abajo: el Río Grande, una ruta sin visitar (%s · %s)" % [mapa.cursor, mapa._tipo.text])
	await _tocar(&"mover_abajo")
	await _tocar(&"mover_abajo")
	var punto: Vector2 = mapa.en_pantalla(mapa.cursor)
	comprobar(punto.y < 160.0 - mapa.ALTO_CAJA and punto.x < mapa.X_LEYENDA and punto.y > mapa.ALTO_FRANJA,
		"Abajo del todo el cursor sigue a la vista: ni la caja ni la leyenda lo tapan (%s en %s)" % [mapa.cursor, punto])
	var visitas: int = 0
	for i: int in 40:
		await _tocar([&"mover_izquierda", &"mover_arriba", &"mover_derecha", &"mover_abajo"][i % 4] if i % 3 else &"mover_izquierda")
		visitas += 1
	comprobar(mapa.cursor in mapa.lugares and &"espejismo" not in mapa.lugares, "El cursor solo pisa lugares que se ven")
	await _tocar(&"cancelar")
	await _hasta(func() -> bool: return _menu.mapa == null)
	comprobar(_menu.mochila != null and _menu.mochila.lista.activo, "Al cerrar el Mapa se vuelve a la mochila")
	await _tocar(&"cancelar")
	await _cuadros(4)
	await _tocar(&"cancelar")
	await _hasta(func() -> bool: return _terminado[0])
	_menu.queue_free()


func _abrir_menu() -> void:
	await _menu.abrir()
	_terminado[0] = true


func _hasta(condicion: Callable) -> void:
	for i: int in MAX_CUADROS:
		if condicion.call():
			await _cuadros(2)
			return
		await process_frame
	comprobar(false, "Se cumplió la condición esperada antes del límite")


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tocar(accion: StringName) -> void:
	_enviar(accion, true)
	await process_frame
	await process_frame
	_enviar(accion, false)
	await process_frame
	await process_frame


func _enviar(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
