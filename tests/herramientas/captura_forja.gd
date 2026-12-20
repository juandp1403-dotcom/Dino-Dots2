extends SceneTree
## Herramienta: Forja de Obsidiana (Hito 22). Captura la Forja fría, los hornos encendiéndose uno a uno, la Forja
## ardiendo con sus guerreros y Óxido, la llegada de Ocre (los mellizos) y el regalo del Martillo de obsidiana.
## Uso: godot --path . -s res://tests/herramientas/captura_forja.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("mujer", "", rng)
	estado.dar_dino_inicial(&"trice")
	estado.anotar_capturado(&"mozza")
	estado.punto_entrada = &"Oeste"
	change_scene_to_file("res://scenes/niveles/forja_obsidiana.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	var dialogo: Node = root.get_node("Dialogo")
	jugador.colocar(Vector2i(14, 9), Vector2i.UP)
	await _cuadros(30)
	await _captura("01_fria")
	# Los hornos se encienden: una captura a media cinemática y otra con los cuatro.
	estado.poner_bandera(&"canon_jaulas_abiertas")
	nivel.encender_hornos()
	var vistas: int = 0
	for i: int in 1500:
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			if dialogo._caja._etiqueta.text.contains("uno a uno"):
				await _captura("03_hornos_encendidos")
			await _aceptar()
		elif vistas == 0 and not dialogo.activo and jugador.camara.offset.y < -20.0 and i > 200:
			await _cuadros(60)
			await _captura("02_encendiendo")
			vistas = 1
		if estado.bandera(&"forja_hornos_encendidos") and not jugador.bloqueado:
			break
		await process_frame
	jugador.colocar(Vector2i(16, 8), Vector2i.UP)
	await _cuadros(30)
	await _captura("04_forja_ardiendo")
	for bandera: String in ["entrenador_forja_guerrero", "entrenador_forja_guerrera", "lider_oxido_vencido"]:
		estado.poner_bandera(StringName(bandera))
	nivel.escena_mellizos()
	for i: int in 3000:
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			var texto: String = dialogo._caja._etiqueta.text
			if texto.contains("niños") and texto.begins_with("Como"):
				await _captura("05_mellizos")
			if texto.contains("MARTILLO"):
				await _captura("06_martillo")
			await _aceptar()
		if estado.bandera(&"forja_regalo_inicial") and not jugador.bloqueado and not dialogo.activo:
			break
		await process_frame
	await _cuadros(30)
	await _captura("07_despues")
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
