extends SceneTree
## Herramienta: el Campamento Colmillo Blanco (Hito 8). Captura el campamento frío, la entrega de la leña
## con la hoguera encendiéndose cuadro a cuadro, Nevra yendo al círculo de hielo, el campamento con el
## fuego vivo, el combate contra Nevra y el trofeo en la mochila.
## Uso: godot --path . -s res://tests/herramientas/captura_colmillo.gd -- <carpeta>

var carpeta: String
var dialogo: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	dialogo = root.get_node("Dialogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 8
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "redes_tipo_raro", "lena_tribu_recibida"]:
		estado.poner_bandera(StringName(bandera))
	estado.agregar_objeto(&"lena_tribu")
	change_scene_to_file("res://scenes/niveles/colmillo_blanco.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	jugador.colocar(Vector2i(9, 13), Vector2i.UP)
	await _cuadros(20)
	await _captura("01_frio")
	# Habla con Nevra desde abajo: entrega la leña.
	jugador.colocar(Vector2i(11, 12), Vector2i.UP)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _cuadros(60)
	await _captura("02_emote")
	await _pasar_texto()   # "Entregas la LEÑA…"
	for i: int in 6:
		await _cuadros(14)
		await _captura("03_enciende_%d" % i)
	await _cuadros(80)
	await _captura("04_arde")
	await _pasar_hasta(func() -> bool: return not dialogo.activo and nivel.get_node("Entidades/Nevra").casilla.x > 12)
	await _cuadros(20)
	await _captura("05_camina")
	await _pasar_hasta(func() -> bool: return not jugador.bloqueado)
	await _cuadros(60)
	await _captura("06_campamento_vivo")
	jugador.colocar(Vector2i(8, 13), Vector2i.UP)
	await _cuadros(40)
	await _captura("07_junto_al_fuego")
	# Nevra en combate (guerreros ya vencidos).
	estado.poner_bandera(&"entrenador_colmillo_guerrero")
	estado.poner_bandera(&"entrenador_colmillo_guerrera")
	jugador.colocar(Vector2i(17, 11), Vector2i.RIGHT)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _pasar_hasta(func() -> bool:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		return pc != null and pc.motor != null)
	for i: int in 4:
		await _cuadros(30)
		await _captura("08_combate_nevra_%d" % i)
	quit()


func _pasar_texto() -> void:
	for i: int in 200:
		if dialogo.activo:
			break
		await process_frame
	await _cuadros(40)
	await _tocar(&"aceptar")
	await _cuadros(4)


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
