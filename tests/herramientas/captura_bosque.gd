extends SceneTree
## Herramienta: Aldea Raíz (Hito 10). Captura las afueras con los helechos, la aldea con Rufina, Harry y la
## niña con su Parasiphon, las reacciones del jugador (susto, guardia y celebración), Bellota saliendo de entre las tomateras y su combate, la copa del Gran Árbol con
## Olmo dormitando y el combate contra Olmo.
## Uso: godot --path . -s res://tests/herramientas/captura_bosque.gd -- <carpeta>

var carpeta: String
var dialogo: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	dialogo = root.get_node("Dialogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 10
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for dino: RefCounted in estado.equipo:
		for stat: String in dino.stats:
			dino.stats[stat] = 400
		dino.curar_todo()
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"entrenador_raiz_recolectora", "entrenador_raiz_cazador"]:
		estado.poner_bandera(StringName(bandera))
	# Las afueras: la nieve se acaba de golpe.
	change_scene_to_file("res://scenes/niveles/raiz_afueras.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	jugador.colocar(Vector2i(14, 15), Vector2i.UP)
	await _cuadros(60)
	await _captura("01_afueras")
	jugador.colocar(Vector2i(14, 8), Vector2i.UP)
	await _cuadros(40)
	await _captura("02_helechos")
	# La aldea.
	change_scene_to_file("res://scenes/niveles/aldea_raiz.tscn")
	await _cuadros(40)
	nivel = current_scene
	jugador = nivel.get_node("Entidades/Jugador")
	jugador.colocar(Vector2i(14, 14), Vector2i.UP)
	await _cuadros(60)
	await _captura("03_aldea")
	jugador.colocar(Vector2i(20, 11), Vector2i.LEFT)
	await _cuadros(40)
	await _captura("04_nina_parasiphon")
	jugador.colocar(Vector2i(7, 15), Vector2i.LEFT)
	await _cuadros(40)
	await _captura("05_rufina")
	jugador.colocar(Vector2i(24, 15), Vector2i.UP)
	await _cuadros(40)
	await _captura("06_harry")
	# Las reacciones del jugador: el susto de un salvaje, la guardia ante un reto y la celebración de un líder.
	jugador.colocar(Vector2i(14, 14), Vector2i.LEFT)
	await _cuadros(30)
	jugador.sorprenderse()
	await _cuadros(6)
	await _captura("06b_sorpresa")
	await _cuadros(40)
	jugador.colocar(Vector2i(14, 14), Vector2i.DOWN)
	jugador.ponerse_en_guardia()
	await _cuadros(5)
	await _captura("06c_guardia")
	jugador.dejar_reaccion()
	jugador.celebrar()
	for k: int in [12, 18, 20, 40]:
		await _cuadros(k)
		await _captura("06d_victoria_%d" % k)
	await _cuadros(80)
	# La segunda Raíz, ya vencida la primera: Bellota sale de las tomateras.
	estado.poner_bandera(&"entrenador_raiz_hombre")
	jugador.colocar(Vector2i(15, 9), Vector2i.UP)
	await _cuadros(10)
	estado.poner_bandera(&"entrenador_raiz_mujer")
	nivel.sale_bellota()
	for k: int in 6:
		await _cuadros(12)
		await _captura("07_sale_bellota_%d" % k)
	await _pasar_hasta(func() -> bool:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		return pc != null and pc.motor != null)
	for k: int in 3:
		await _cuadros(30)
		await _captura("08_combate_bellota_%d" % k)
	# La copa del Gran Árbol, con Olmo dormitando.
	estado.poner_bandera(&"banda_bellota_vencida")
	change_scene_to_file("res://scenes/niveles/gran_arbol_copa.tscn")
	await _cuadros(40)
	nivel = current_scene
	jugador = nivel.get_node("Entidades/Jugador")
	await _cuadros(40)
	await _captura("09_copa")
	for k: int in 4:
		await _cuadros(45)
		await _captura("10_olmo_dormita_%d" % k)
	estado.poner_bandera(&"entrenador_bosque_guerrero")
	estado.poner_bandera(&"entrenador_bosque_guerrera")
	jugador.colocar(Vector2i(15, 7), Vector2i.UP)
	await _cuadros(5)
	await _tocar(&"aceptar")
	await _pasar_hasta(func() -> bool:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		return pc != null and pc.motor != null)
	for k: int in 4:
		await _cuadros(30)
		await _captura("11_combate_olmo_%d" % k)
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
