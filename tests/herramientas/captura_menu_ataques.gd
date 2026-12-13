extends SceneTree
## Herramienta: el menú de ataques del combate con cuatro ataques (nombres largos) y el panel de PA y tipo.
## Uso: godot --path . -s res://tests/herramientas/captura_menu_ataques.gd -- <carpeta_salida>


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	var dino: Variant = estado.dino_principal()
	# Los cuatro ataques de nombre más largo del juego.
	var largos: Array = []
	for archivo: String in ["mandibula_volcanica", "grito_de_la_montana", "escamas_de_obsidiana", "constrictor_de_acero"]:
		var mov: Variant = load("res://data/movimientos/%s.tres" % archivo)
		if mov != null:
			largos.append(mov)
	if largos.size() == 4:
		dino.ataques.assign(largos)
		dino.pa_actuales.assign(largos.map(func(m: Variant) -> int: return m.pa_max))
	var pantalla: Node = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	pantalla.combatir(estado.equipo, [estado.crear_dino(&"brontopress")] as Array[DinoInstancia], {"modo_ia": "suave"}, rng)
	var cuadros: int = 0
	while not pantalla.panel_acciones.visible or not pantalla.menu_acciones.activo:
		await process_frame
		cuadros += 1
		if cuadros % 30 == 0:
			_tecla("aceptar")
	for i: int in 10:
		await process_frame
	_tecla("aceptar")
	while not pantalla.panel_movimientos.visible:
		await process_frame
	for i: int in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/menu_ataques.png" % carpeta)
	quit()


func _tecla(accion: String) -> void:
	for pulsada: bool in [true, false]:
		var evento: InputEventAction = InputEventAction.new()
		evento.action = accion
		evento.pressed = pulsada
		Input.parse_input_event(evento)
		await process_frame
