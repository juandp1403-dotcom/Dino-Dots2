extends SceneTree
## Herramienta: la vuelta a casa (Hito 28). Captura la cinemática del vuelo y la llegada a Velecium con la madre.
## Uso: godot --path . -s res://tests/herramientas/captura_vuelta_a_casa.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"trice")
	for bandera: StringName in [&"tutorial_hecho", &"tipo_raro_velecium", &"habilidad_volar", &"senales_de_humo_vistas"]:
		estado.poner_bandera(bandera)
	change_scene_to_file("res://scenes/cinematicas/vuelo_a_casa.tscn")
	for n: int in 7:
		await _segundos(1.6)
		await _captura("vuelo_%02d" % n)
	for n: int in 8:
		await _segundos(0.7)
		await _captura("llegada_%02d" % n)
	quit()


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _segundos(s: float) -> void:
	await create_timer(s).timeout
