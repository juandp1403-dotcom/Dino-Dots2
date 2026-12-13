extends SceneTree
## Herramienta: abre el corral de Rufina con dinos de ejemplo y captura el corral 1, uno con un dino en la
## mano y el corral 5. Uso: godot --path . -s res://tests/herramientas/captura_corral.gd -- <carpeta>


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("hombre", "")
	estado.dar_dino_inicial(&"t_rey")
	for par: Array in [[&"criolophus", 9], [&"truenolobo", 8], [&"mamuthus", 12]]:
		estado.agregar_dino(par[0])
		estado.equipo[-1].nivel = par[1]
	var ids: Array = root.get_node("Catalogo").ids_especies()
	for i: int in 11:
		estado.guardar_en_corral(estado.crear_dino(ids[(i * 5) % ids.size()], 5 + i))
	estado.corral[estado.corral.size() - 3] = estado.crear_dino(&"yutyrano", 50)
	var corral: Node = (load("res://scripts/ui/pantalla_corral.gd") as GDScript).new()
	root.add_child(corral)
	corral.abrir()
	await _cuadros(20)
	corral.mover(Vector2i.RIGHT)
	corral.mover(Vector2i.DOWN)
	await _cuadros(10)
	_capturar(carpeta, 0)
	corral.aceptar()
	corral.mover(Vector2i.RIGHT)
	corral.mover(Vector2i.DOWN)
	await _cuadros(10)
	_capturar(carpeta, 1)
	corral.cancelar()
	corral.mover(Vector2i.LEFT)
	corral.mover(Vector2i.LEFT)
	corral.mover(Vector2i.LEFT)
	corral.mover(Vector2i.LEFT)
	await _cuadros(10)
	_capturar(carpeta, 2)
	corral.mover(Vector2i.RIGHT)
	corral.mover(Vector2i.UP)
	corral.mover(Vector2i.UP)
	corral.mover(Vector2i.UP)
	corral.mover(Vector2i.LEFT)
	await _cuadros(40)
	corral.mover(Vector2i.DOWN)
	await _cuadros(10)
	_capturar(carpeta, 3)
	quit()


func _capturar(carpeta: String, n: int) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/corral_%d.png" % [carpeta, n])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
