extends SceneTree
## Herramienta: Cañón de los Huesos (Hito 21). Captura la entrada con la Cazadora, la guarida con los dinos en sus
## jaulas, los dinos que salen corriendo al abrirlas, la Cazadora con su Hieratorei y el combate con Espina.
## Uso: godot --path . -s res://tests/herramientas/captura_canon.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"trice")
	estado.punto_entrada = &"Oeste"
	change_scene_to_file("res://scenes/niveles/canon_huesos.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	var dialogo: Node = root.get_node("Dialogo")
	jugador.colocar(Vector2i(4, 12), Vector2i.LEFT)
	await _cuadros(30)
	await _captura("01_entrada")
	jugador.colocar(Vector2i(20, 9), Vector2i.UP)
	await _cuadros(30)
	await _captura("02_guarida")
	for bandera: String in ["buitre_canon_salitre", "buitre_canon_cardo", "buitre_espina_vencida"]:
		estado.poner_bandera(StringName(bandera))
	nivel.liberar_dinos()
	var corriendo: bool = false
	for i: int in 900:
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			if dialogo._caja._etiqueta.text.contains("corriendo"):
				await _aceptar()
				await _cuadros(45)
				await _captura("03_salen")
				corriendo = true
				continue
			if dialogo._caja._etiqueta.text.contains("hueso de las dunas"):
				await _captura("04_cazadora")
			await _aceptar()
		if not jugador.bloqueado and i > 50:
			break
		await process_frame
	jugador.colocar(Vector2i(4, 13), Vector2i.LEFT)
	await _cuadros(30)
	await _captura("05_entrada_despues")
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
