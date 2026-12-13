extends SceneTree
## Herramienta: capturas de la tabla de tipos (PanelTipos): varias fichas, la tabla completa y la ficha
## resaltada como en el tutorial.
## Uso: godot --path . -s res://tests/herramientas/captura_tipos.gd -- <carpeta_salida>

## [tipo de la ficha, nombre de la captura]
const FICHAS: Array = [
	["Fuego", "01_ficha_fuego"],
	["Planta", "02_ficha_planta"],
	["Hierro", "03_ficha_hierro"],
	["Normal", "04_ficha_normal"],
	["Volador", "05_ficha_volador"],
]


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var tabla: Panel = (load("res://scripts/ui/panel_tipos.gd") as GDScript).new()
	root.add_child(tabla)
	await _cuadros(4)
	for ficha: Array in FICHAS:
		tabla.mover_cursor(Vector2i(0, tabla.ATACAN.find(ficha[0]) - tabla.fila))
		await _cuadros(8)
		await _captura(carpeta, ficha[1])
	tabla.cambiar_vista()
	tabla.mover_cursor(Vector2i(4, -6))
	await _cuadros(8)
	await _captura(carpeta, "06_tabla_completa")
	tabla.resaltar("Agua")
	await _cuadros(4)
	await _captura(carpeta, "07_tutorial_agua")
	quit()


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _captura(carpeta: String, nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(carpeta.path_join(nombre + ".png"))
