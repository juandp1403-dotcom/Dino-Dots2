extends SceneTree
## Herramienta: dos partidas de ejemplo (una con 6 dinos) y captura la lista de Continuar del título.
## Uso: godot --path . -s res://tests/herramientas/captura_continuar.gd -- <carpeta>

const RUTAS: PackedStringArray = ["user://captura_ranura_1.json", "user://captura_ranura_2.json"]


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.rutas_ranuras = RUTAS
	estado.nueva_partida("hombre", "Finn")
	estado.dar_dino_inicial(&"t_rey")
	for id: StringName in [&"criolophus", &"truenolobo", &"mamuthus", &"mozza", &"pterocatcher"]:
		estado.agregar_dino(id)
	estado.escena_actual = "res://scenes/niveles/deshielo.tscn"
	estado.usar_ranura(0)
	estado.guardar()
	estado.nueva_partida("mujer", "Luz")
	estado.dar_dino_inicial(&"trice")
	estado.escena_actual = "res://scenes/niveles/velecium.tscn"
	estado.usar_ranura(1)
	estado.guardar()
	estado.usar_ranura(0)
	change_scene_to_file("res://scenes/ui/titulo.tscn")
	await _cuadros(60)
	await _tocar(&"aceptar")
	await _cuadros(40)
	await _tocar(&"aceptar")
	await _cuadros(30)
	root.get_viewport().get_texture().get_image().save_png(carpeta + "/continuar_0.png")
	await _tocar(&"mover_abajo")
	await _cuadros(20)
	root.get_viewport().get_texture().get_image().save_png(carpeta + "/continuar_1.png")
	for ruta: String in RUTAS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	quit()


func _tocar(accion: StringName) -> void:
	Input.action_press(accion)
	await _cuadros(2)
	Input.action_release(accion)
	await _cuadros(2)


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
