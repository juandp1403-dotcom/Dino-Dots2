extends SceneTree
## Herramienta: Refugio del Risco (Hito 11). Captura el Sendero del Risco (hierba, rocas, pastor y vigía) y un
## combate sobre el fondo del Risco, el refugio con Rufina, Harry, el niño y la tejedora, lo alto con los
## bancales, la llegada de Bellota hasta Terrón y el combate contra Aira en su repisa.
## Uso: godot --path . -s res://tests/herramientas/captura_risco.gd -- <carpeta>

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
	rng.seed = 11
	estado.nueva_partida("mujer", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for dino: RefCounted in estado.equipo:
		for stat: String in dino.stats:
			dino.stats[stat] = 400
		dino.curar_todo()
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido"]:
		estado.poner_bandera(StringName(bandera))
	# El sendero.
	await _ir("res://scenes/niveles/risco_sendero.tscn")
	jugador.colocar(Vector2i(3, 14), Vector2i.RIGHT)
	await _cuadros(60)
	await _captura("01_sendero_oeste")
	jugador.colocar(Vector2i(16, 6), Vector2i.UP)
	await _cuadros(40)
	await _captura("02_sendero_subida")
	jugador.colocar(Vector2i(20, 5), Vector2i.RIGHT)
	await _cuadros(40)
	await _captura("03_vigia")
	jugador.colocar(Vector2i(11, 15), Vector2i.UP)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _hasta_combate()
	for k: int in 3:
		await _cuadros(90)
		await _captura("04_combate_pastor_%d" % k)
	await _terminar_combate()
	# El refugio.
	estado.poner_bandera(&"entrenador_risco_pastor")
	await _ir("res://scenes/niveles/refugio_risco.tscn")
	jugador.colocar(Vector2i(14, 16), Vector2i.UP)
	await _cuadros(60)
	await _captura("05_refugio")
	jugador.colocar(Vector2i(7, 15), Vector2i.LEFT)
	await _cuadros(40)
	await _captura("06_rufina_harry")
	jugador.colocar(Vector2i(18, 11), Vector2i.UP)
	await _cuadros(40)
	await _captura("07_nino_tejedora")
	jugador.colocar(Vector2i(6, 3), Vector2i.UP)
	await _cuadros(40)
	await _captura("08_escalera")
	# Lo alto.
	estado.poner_bandera(&"entrenador_terraza_hombre")
	estado.poner_bandera(&"entrenador_terraza_mujer")
	await _ir("res://scenes/niveles/risco_cima.tscn")
	jugador.colocar(Vector2i(6, 16), Vector2i.UP)
	await _cuadros(60)
	await _captura("09_cima_subida")
	jugador.colocar(Vector2i(10, 6), Vector2i.UP)
	await _cuadros(40)
	await _captura("10_terron_semilla")
	jugador.colocar(Vector2i(22, 9), Vector2i.RIGHT)
	await _cuadros(40)
	await _captura("11_repisa_aira")
	# Escena 5: vencido Terrón, sube Bellota.
	jugador.colocar(Vector2i(10, 6), Vector2i.UP)
	await _cuadros(10)
	estado.poner_bandera(&"banda_terron_vencido")
	nivel.llega_bellota()
	for k: int in 22:
		await _cuadros(20)
		await _captura("12_bellota_%02d" % k)
		if dialogo.activo:
			await _cuadros(10)
			await _tocar(&"aceptar")
		if not jugador.bloqueado:
			break
	# Aira, vencidos sus guerreros.
	estado.poner_bandera(&"entrenador_cielo_guerrero")
	estado.poner_bandera(&"entrenador_cielo_guerrera")
	jugador.colocar(Vector2i(25, 8), Vector2i.RIGHT)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _hasta_combate()
	for k: int in 4:
		await _cuadros(90)
		await _captura("13_combate_aira_%d" % k)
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
