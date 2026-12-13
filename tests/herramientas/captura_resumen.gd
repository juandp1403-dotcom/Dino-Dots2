extends SceneTree
## Herramienta: el letrero que cuenta lo que pasó en la última visita, al continuar una partida guardada,
## sobre el mapa donde quedó. Uso: godot --path . -s res://tests/herramientas/captura_resumen.gd -- <carpeta>


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("hombre", "Finn")
	estado.dar_dino_inicial(&"t_rey")
	estado.ultimo_rival = "Brasa"
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "redes_tipo_raro"]:
		estado.poner_bandera(StringName(bandera))
	root.get_node("Transicion").cambiar_escena("res://scenes/niveles/deshielo.tscn", estado.ultima_visita())
	for i: int in 150:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(carpeta.path_join("resumen.png"))
	quit()
