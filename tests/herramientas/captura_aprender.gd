extends SceneTree
## Herramienta: captura de PantallaAprender con un ataque nuevo de nombre largo (globo «¡NUEVO!» y título en letra chica).
## Uso: godot --path . -s res://tests/herramientas/captura_aprender.gd -- <carpeta_salida>


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("hombre", "", RandomNumberGenerator.new())
	var dino = estado.crear_dino(&"t_rey", 14)
	var nuevo = load("res://data/movimientos/explosion_de_almas.tres")
	var clase: GDScript = load("res://scripts/ui/pantalla_aprender.gd")
	clase.elegir(dino, nuevo)
	for i: int in 40:
		await process_frame
	var pantalla = get_nodes_in_group(&"pantalla_aprender")[0]
	pantalla._señalar(4)
	for i: int in 8:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(carpeta.path_join("aprender_nuevo.png"))
	pantalla._señalar(1)
	for i: int in 8:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(carpeta.path_join("aprender_olvidar.png"))
	quit()
