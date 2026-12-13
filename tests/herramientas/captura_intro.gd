extends SceneTree
## Herramienta: la cinemática inicial de Dino-dots 2 (Hito 5) en hojas de 8 capturas por escena, a su ritmo, sin tocar nada;
## después, la pantalla de título antes y después de pulsar ACEPTAR.
## Uso: godot --path . -s res://tests/herramientas/captura_intro.gd -- <carpeta_salida> [escena…]   (escenas de 1 a 6)

const CAPTURAS: int = 8
const COLUMNAS: int = 4


func _initialize() -> void:
	await process_frame
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	var carpeta: String = argumentos[0]
	var elegidas: PackedStringArray = argumentos.slice(1)
	change_scene_to_file("res://scenes/cinematicas/intro.tscn")
	await process_frame
	await process_frame
	for i: int in 6:
		while current_scene.indice != i:
			await process_frame
		var duracion: float = current_scene.ESCENAS[i]["segundos"]
		if not elegidas.is_empty() and str(i + 1) not in elegidas:
			current_scene.set("_tiempo", duracion)
			continue
		var fotos: Array[Image] = []
		for k: int in CAPTURAS:
			while current_scene.indice == i and current_scene.get("_tiempo") < (k + 0.5) * duracion / CAPTURAS:
				await process_frame
			await RenderingServer.frame_post_draw
			fotos.append(root.get_texture().get_image())
		_hoja(fotos, carpeta.path_join("intro_%d.png" % (i + 1)))
	while not current_scene.esperando_titulo:
		await process_frame
	await create_timer(2.5).timeout
	await RenderingServer.frame_post_draw
	_guardar(root.get_texture().get_image(), carpeta.path_join("intro_final.png"))
	change_scene_to_file("res://scenes/ui/titulo.tscn")
	await create_timer(4.0).timeout
	await RenderingServer.frame_post_draw
	_guardar(root.get_texture().get_image(), carpeta.path_join("titulo.png"))
	var evento: InputEventAction = InputEventAction.new()
	evento.action = &"aceptar"
	evento.pressed = true
	Input.parse_input_event(evento)
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	_guardar(root.get_texture().get_image(), carpeta.path_join("titulo_menu.png"))
	quit()


func _guardar(foto: Image, ruta: String) -> void:
	foto.convert(Image.FORMAT_RGBA8)
	foto.save_png(ruta)   # a tamaño real (960×640), para ver el detalle HD


func _hoja(fotos: Array[Image], ruta: String) -> void:
	var filas: int = ceili(float(fotos.size()) / COLUMNAS)
	var hoja: Image = Image.create(COLUMNAS * 242, filas * 162, false, Image.FORMAT_RGBA8)
	hoja.fill(Color.WHITE)
	for k: int in fotos.size():
		var foto: Image = fotos[k]
		foto.convert(Image.FORMAT_RGBA8)
		foto.save_png(ruta.replace(".png", "_%d.png" % k))   # a tamaño real, para ver el detalle HD
		foto.resize(240, 160, Image.INTERPOLATE_NEAREST)
		hoja.blit_rect(foto, Rect2i(0, 0, 240, 160), Vector2i((k % COLUMNAS) * 242, (k / COLUMNAS) * 162))
	hoja.resize(hoja.get_width() * 2, hoja.get_height() * 2, Image.INTERPOLATE_NEAREST)
	hoja.save_png(ruta)
