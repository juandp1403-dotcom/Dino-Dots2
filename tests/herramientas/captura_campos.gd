extends SceneTree
## Herramienta: Campos de Ceniza (Hito 23). Captura la entrada, las fumarolas con su vapor, la grieta de lava que
## late, los tres entrenadores y el parche escondido.
## Uso: godot --path . -s res://tests/herramientas/captura_campos.gd -- <carpeta>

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
	change_scene_to_file("res://scenes/niveles/campos_de_ceniza.tscn")
	await _cuadros(60)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	for sitio: Array in [[Vector2i(4, 9), "01_entrada"], [Vector2i(14, 10), "02_centro"], [Vector2i(21, 9), "03_guardian"],
			[Vector2i(10, 15), "04_abajo"], [Vector2i(25, 11), "05_este"]]:
		jugador.colocar(sitio[0], Vector2i.DOWN)
		await _cuadros(90)
		await _captura(sitio[1])
	quit()


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
