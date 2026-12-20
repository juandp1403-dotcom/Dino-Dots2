extends SceneTree
## Herramienta: Oasis Hueso (Hito 20). Captura la llegada con el tipo raro, la Abuela Arena con sus dibujos en la
## arena, los Buitres en la presa, el agua que baja al abrirla, el oasis lleno con Ocre y las dos tiendas por dentro.
## Uso: godot --path . -s res://tests/herramientas/captura_oasis.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("mujer", "", rng)
	estado.dar_dino_inicial(&"mozza")
	estado.poner_bandera(&"entrenador_oasis_tipo_raro")
	change_scene_to_file("res://scenes/niveles/oasis_hueso.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	await _captura("01_llegada")
	jugador.colocar(Vector2i(13, 10), Vector2i.UP)
	await _cuadros(20)
	nivel.contar_historia()
	var dialogo: Node = root.get_node("Dialogo")
	await _cuadros(60)
	await _aceptar()
	await _cuadros(150)
	await _aceptar()
	await _cuadros(120)
	await _captura("02_abuela")
	for i: int in 900:
		if not jugador.bloqueado:
			break
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			await _aceptar()
		await process_frame
	jugador.colocar(Vector2i(5, 7), Vector2i.UP)
	await _cuadros(30)
	await _captura("03_presa")
	estado.poner_bandera(&"buitre_presa_polvo")
	estado.poner_bandera(&"buitre_presa_grava")
	nivel.abrir_presa()
	for i: int in 700:
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			if dialogo._caja._etiqueta.text.contains("cauce"):
				await _aceptar()
				await _cuadros(110)
				await _captura("04_agua_baja")
				continue
			await _aceptar()
		if not jugador.bloqueado and i > 50:
			break
		await process_frame
	jugador.colocar(Vector2i(19, 12), Vector2i.LEFT)
	await _cuadros(30)
	await _captura("05_oasis_lleno")
	for i: int in 300:
		if not dialogo.activo:
			break
		await _aceptar()
		await _cuadros(10)
	for escena: String in ["oasis_carpa_rufina", "oasis_carpa_harry"]:
		estado.punto_entrada = &"Sur"
		change_scene_to_file("res://scenes/niveles/%s.tscn" % escena)
		await _cuadros(40)
		await _captura("06_" + escena)
	quit()


func _aceptar() -> void:
	for pulsada: bool in [true, false]:
		var evento: InputEventAction = InputEventAction.new()
		evento.action = &"aceptar"
		evento.pressed = pulsada
		Input.parse_input_event(evento)
		await process_frame


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
