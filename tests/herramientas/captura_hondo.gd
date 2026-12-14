extends SceneTree
## Herramienta: Bosque Hondo (Hito 12). Captura la entrada desde la ladera, la escena de Bellota y Terrón plantando
## la Semilla, el brote, los helechos con el Cazador, el bosque de la niebla, la Niña del bosque y un combate sobre
## el fondo del Hondo.
## Uso: godot --path . -s res://tests/herramientas/captura_hondo.gd -- <carpeta>

var carpeta: String
var dialogo: Node
var nivel: Node
var jugador: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	dialogo = root.get_node("Dialogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for dino: RefCounted in estado.equipo:
		for stat: String in dino.stats:
			dino.stats[stat] = 400
		dino.curar_todo()
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "banda_terron_vencido", "semilla_juntos", "lider_aira_vencida"]:
		estado.poner_bandera(StringName(bandera))
	await _ir("res://scenes/niveles/bosque_hondo_1.tscn")
	jugador.colocar(Vector2i(3, 7), Vector2i.RIGHT)
	await _cuadros(60)
	await _captura("01_entrada")
	# La escena de la Semilla.
	jugador.colocar(Vector2i(14, 8), Vector2i.RIGHT)
	await _cuadros(10)
	nivel.plantar_semilla()
	for k: int in 20:
		await _cuadros(25)
		await _captura("02_semilla_%02d" % k)
		if dialogo.activo:
			await _cuadros(10)
			await _tocar(&"aceptar")
		if not nivel.en_escena:
			break
	await _cuadros(40)
	await _captura("03_brote")
	jugador.colocar(Vector2i(16, 14), Vector2i.UP)
	await _cuadros(40)
	await _captura("04_helechos_cazador")
	# El bosque de la niebla.
	await _ir("res://scenes/niveles/bosque_hondo_2.tscn")
	jugador.colocar(Vector2i(13, 3), Vector2i.DOWN)
	await _cuadros(60)
	await _captura("05_hondo_arriba")
	jugador.colocar(Vector2i(21, 13), Vector2i.RIGHT)
	await _cuadros(80)
	await _captura("06_niebla")
	await _cuadros(120)
	await _captura("07_niebla_despues")
	jugador.colocar(Vector2i(15, 8), Vector2i.UP)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _hasta_combate()
	for k: int in 3:
		await _cuadros(90)
		await _captura("08_combate_nina_%d" % k)
	quit()


func _ir(escena: String) -> void:
	change_scene_to_file(escena)
	await _cuadros(40)
	nivel = current_scene
	nivel.prob_encuentro = 0
	jugador = nivel.get_node("Entidades/Jugador")


func _hasta_combate() -> void:
	for i: int in 2400:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			return
		if dialogo.activo:
			await _cuadros(25)
			await _tocar(&"aceptar")
		else:
			await process_frame


## Con el equipo a 400, aceptar sin parar gana el combate; sigue hasta que el jugador queda libre.
func _terminar_combate() -> void:
	for i: int in 6000:
		if nivel.get_node_or_null("PantallaCombate") == null and not dialogo.activo and not jugador.bloqueado:
			return
		await _tocar(&"aceptar")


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
