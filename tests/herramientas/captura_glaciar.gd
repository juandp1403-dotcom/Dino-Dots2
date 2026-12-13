extends SceneTree
## Herramienta: el Paso del Glaciar (Hito 9). Captura los 3 mapas de la cueva, el patinar sobre el hielo,
## un cráneo con su objeto, la Sala de los cráneos y el rival a la salida, con su combate.
## Uso: godot --path . -s res://tests/herramientas/captura_glaciar.gd -- <carpeta>

var carpeta: String
var dialogo: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	dialogo = root.get_node("Dialogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 9
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida"]:
		estado.poner_bandera(StringName(bandera))
	# Mapa 1: la entrada y el patinar.
	change_scene_to_file("res://scenes/niveles/glaciar_1.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	await _cuadros(30)
	await _captura("01_entrada")
	jugador.colocar(Vector2i(12, 14), Vector2i.UP)
	await _cuadros(10)
	_tecla(&"mover_arriba", true)
	for i: int in 12:
		await _cuadros(4)
		if jugador.casilla.y <= 13:
			_tecla(&"mover_arriba", false)
		await _captura("02_patina_%d" % i)
	_tecla(&"mover_arriba", false)
	jugador.colocar(Vector2i(10, 13), Vector2i.UP)
	await _cuadros(10)
	await _captura("03_craneo")
	await _tocar(&"aceptar")
	await _cuadros(20)
	await _captura("04_craneo_abre")
	await _pasar_hasta(func() -> bool: return not dialogo.activo)
	# Mapa 2: la Sala de los cráneos.
	change_scene_to_file("res://scenes/niveles/glaciar_2.tscn")
	await _cuadros(40)
	nivel = current_scene
	nivel.prob_encuentro = 0
	jugador = nivel.get_node("Entidades/Jugador")
	jugador.colocar(Vector2i(14, 15), Vector2i.UP)
	await _cuadros(30)
	await _captura("05_sala")
	jugador.colocar(Vector2i(19, 7), Vector2i.UP)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _cuadros(30)
	await _captura("06_antidoto")
	await _pasar_hasta(func() -> bool: return not dialogo.activo)
	# Mapa 3: la salida y el rival.
	change_scene_to_file("res://scenes/niveles/glaciar_3.tscn")
	await _cuadros(40)
	nivel = current_scene
	nivel.prob_encuentro = 0
	jugador = nivel.get_node("Entidades/Jugador")
	await _cuadros(30)
	await _captura("07_salida")
	jugador.colocar(Vector2i(14, 9), Vector2i.UP)
	await _cuadros(5)
	_tecla(&"mover_arriba", true)
	for i: int in 300:
		await process_frame
		if jugador.bloqueado:
			break
	_tecla(&"mover_arriba", false)
	await _cuadros(30)
	await _captura("08_rival_ve")
	await _cuadros(60)
	await _captura("09_rival_llega")
	await _pasar_hasta(func() -> bool:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		return pc != null and pc.motor != null)
	for i: int in 4:
		await _cuadros(30)
		await _captura("10_combate_rival_%d" % i)
	quit()


func _pasar_hasta(condicion: Callable) -> void:
	for i: int in 2400:
		if condicion.call():
			return
		if dialogo.activo:
			await _cuadros(25)
			await _tocar(&"aceptar")
		else:
			await process_frame


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tocar(accion: StringName) -> void:
	_tecla(accion, true)
	await process_frame
	await physics_frame
	await process_frame
	_tecla(accion, false)
	await process_frame


func _tecla(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
