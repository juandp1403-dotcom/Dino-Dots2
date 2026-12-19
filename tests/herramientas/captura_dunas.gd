extends SceneTree
## Herramienta: Dunas Blancas (Hito 19). Captura la llegada, el campamento de los nómadas con la Mujer sin dino y
## el rival subiendo por el camino.
## Uso: godot --path . -s res://tests/herramientas/captura_dunas.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("mujer", "", rng)
	estado.dar_dino_inicial(&"mozza")
	change_scene_to_file("res://scenes/niveles/dunas_blancas.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	await _captura("01_llegada")
	jugador.colocar(Vector2i(13, 10), Vector2i.LEFT)
	await _cuadros(30)
	await _captura("02_campamento")
	jugador.colocar(Vector2i(16, 11), Vector2i.DOWN)
	await _cuadros(5)
	nivel.encuentro_rival()
	await _cuadros(90)
	await _captura("03_rival")
	quit()


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
