extends SceneTree
## Herramienta: los santuarios (Hito 24). Captura un mapa en las casillas pedidas, con los santuarios abiertos.
## Uso: godot --path . -s res://tests/herramientas/captura_santuarios.gd -- <carpeta> <escena> <punto> x,y ... [cerrado]
## [+bandera ...]. Sirve para cualquier mapa: `+bandera` la pone antes de cargarlo (p. ej. +termas_abiertas).

var carpeta: String


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	carpeta = args[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"trice")
	estado.equipo.append(estado.crear_dino(&"ictiorey", 20))
	if not "cerrado" in args:
		estado.poner_bandera(&"santuarios_abiertos")
	for arg: String in args:
		if arg.begins_with("+"):
			estado.poner_bandera(StringName(arg.substr(1)))
	estado.punto_entrada = StringName(args[2])
	change_scene_to_file("res://scenes/niveles/%s.tscn" % args[1])
	await _cuadros(60)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	var n: int = 0
	for sitio: String in args.slice(3):
		if sitio == "cerrado" or sitio.begins_with("+"):
			continue
		var xy: PackedStringArray = sitio.split(",")
		jugador.colocar(Vector2i(int(xy[0]), int(xy[1])), Vector2i.UP)
		if nivel.en_agua(jugador.casilla) and not jugador.montado:
			jugador.montar(false)
		await _cuadros(90)
		n += 1
		await _captura("%s_%02d" % [args[1], n])
	quit()


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
