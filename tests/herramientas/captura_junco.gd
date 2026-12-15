extends SceneTree
## Herramienta: Puerto Junco (Hito 13). Captura la llegada desde el bosque con los tambores, el pueblo de pilotes
## con Rufina y Harry, el muelle con el rival, la balsa de Don Cambalache, la tienda de Rufina, la cabaña del
## Abuelo Remo y un combate sobre el fondo del río.
## Uso: godot --path . -s res://tests/herramientas/captura_junco.gd -- <carpeta>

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
	rng.seed = 13
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for dino: RefCounted in estado.equipo:
		for stat: String in dino.stats:
			dino.stats[stat] = 400
		dino.curar_todo()
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "banda_terron_vencido", "semilla_juntos", "lider_aira_vencida",
			"semilla_plantada"]:
		estado.poner_bandera(StringName(bandera))
	estado.punto_entrada = &"Norte"
	await _ir("res://scenes/niveles/puerto_junco.tscn")
	await _cuadros(30)
	await _captura("01_llegada_tambores")
	await _cerrar()
	jugador.colocar(Vector2i(14, 6), Vector2i.DOWN)
	await _cuadros(60)
	await _captura("02_bajada")
	jugador.colocar(Vector2i(8, 12), Vector2i.LEFT)
	await _cuadros(60)
	await _captura("03_rufina_remo")
	jugador.colocar(Vector2i(22, 12), Vector2i.UP)
	await _cuadros(60)
	await _captura("04_harry_pescador")
	# El rival en el muelle.
	jugador.colocar(Vector2i(15, 12), Vector2i.DOWN)
	await _cuadros(20)
	await _captura("05_muelle_rival")
	_tecla(&"mover_abajo", true)
	await _cuadros(12)
	_tecla(&"mover_abajo", false)
	for k: int in 4:
		await _cuadros(30)
		await _captura("06_rival_%d" % k)
	await _hasta_combate()
	for k: int in 2:
		await _cuadros(90)
		await _captura("07_combate_rival_%d" % k)
	await _terminar_combate()
	await _cuadros(40)
	jugador.colocar(Vector2i(17, 17), Vector2i.RIGHT)
	await _cuadros(60)
	await _captura("08_cambalache")
	jugador.colocar(Vector2i(15, 15), Vector2i.DOWN)
	await _cuadros(60)
	await _captura("09_balsas_nina")
	# Interiores.
	estado.punto_entrada = &"Sur"
	await _ir("res://scenes/niveles/puerto_carpa_rufina.tscn")
	await _cuadros(30)
	await _captura("10_carpa_rufina")
	await _ir("res://scenes/niveles/puerto_carpa_harry.tscn")
	await _cuadros(30)
	await _captura("13_carpa_harry")
	await _ir("res://scenes/niveles/puerto_cabana_remo.tscn")
	await _cuadros(30)
	await _captura("11_cabana_remo")
	jugador.colocar(Vector2i(9, 5), Vector2i.UP)
	await _cuadros(5)
	await _tocar(&"aceptar")
	for k: int in 30:
		await _cuadros(25)
		if nivel.get_node_or_null("ElegirInicial") != null and nivel.get_node("ElegirInicial")._activo:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
	await _cuadros(30)
	await _captura("12_remo_crias")
	quit()


func _cerrar() -> void:
	for i: int in 40:
		if not dialogo.activo:
			break
		await _cuadros(20)
		await _tocar(&"aceptar")
	await _cuadros(20)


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
