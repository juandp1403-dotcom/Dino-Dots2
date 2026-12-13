extends SceneTree
## Herramienta: capturas de la mochila (PantallaMochila): los tres bolsillos y la de combate.
## Uso: godot --path . -s res://tests/herramientas/captura_mochila.gd -- <carpeta_salida>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("mujer", "")
	for datos: Array in [[&"pocion", 5], [&"superpocion", 2], [&"hierba_med", 3], [&"red", 6], [&"red_cuero", 3],
			[&"red_hueso", 1], [&"red_metalica", 1], [&"ambar", 1], [&"lena_tribu", 1],
			[&"hoja_calmante", 2], [&"unguento_caliente", 1], [&"antidoto", 3], [&"colmillo_hielo", 1]]:
		for i: int in datos[1]:
			estado.agregar_objeto(datos[0])
	var mochila: Control = (load("res://scripts/ui/pantalla_mochila.gd") as GDScript).new()
	root.add_child(mochila)
	mochila.call(&"elegir")
	await _cuadros(10)
	await _captura("01_curas")
	await _tocar(&"mover_abajo")
	await _captura("02_curas_superpocion")
	await _tocar(&"mover_derecha")
	await _cuadros(4)
	await _captura("03_redes")
	await _tocar(&"mover_derecha")
	await _cuadros(4)
	await _captura("04_objetos")
	await _tocar(&"mover_abajo")
	await _captura("05_objetos_lena")
	mochila.queue_free()
	await _cuadros(2)
	var combate: Control = (load("res://scripts/ui/pantalla_mochila.gd") as GDScript).new()
	root.add_child(combate)
	combate.set(&"bolsillo", 2)
	combate.call(&"elegir", true)
	await _cuadros(6)
	await _captura("05_objetos_en_combate")
	quit()


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tocar(accion: StringName) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = true
	Input.parse_input_event(evento)
	await process_frame
	await process_frame
	var suelta: InputEventAction = InputEventAction.new()
	suelta.action = accion
	Input.parse_input_event(suelta)
	await process_frame
	await process_frame


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var ruta: String = carpeta.path_join(nombre + ".png")
	root.get_texture().get_image().save_png(ruta)
	print("Captura: ", ruta)
