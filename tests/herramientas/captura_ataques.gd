extends SceneTree
## Herramienta: 8 capturas de la animación de cada ataque (uno por fila de mosaico).
## Cada ataque lo usa el primer dino que lo sabe o lo aprende (aprendizaje.md).
## Uso: godot --path . -s res://tests/herramientas/captura_ataques.gd -- <carpeta_salida> [ataque…] [@especie…]
## Con @especie, el ataque lo usa esa especie (una captura por especie: <especie>_<ataque>.png).

const CAPTURAS: int = 8


func _initialize() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var catalogo: Node = root.get_node("Catalogo")
	estado.nueva_partida("hombre", "")
	var pantalla: Node = load("res://scenes/combate/pantalla_combate.tscn").instantiate()
	root.add_child(pantalla)
	pantalla.fundido.color.a = 0.0
	var turno: int = 0
	var especies: PackedStringArray = []
	var ataques: PackedStringArray = []
	for argumento: String in argumentos.slice(1):
		if argumento.begins_with("@"):
			especies.append(argumento.substr(1))
		else:
			ataques.append(argumento)
	for especie_id: StringName in catalogo.ids_especies():
		if not especies.is_empty() and String(especie_id) not in especies:
			continue
		var especie: DinoEspecie = catalogo.obtener_especie(especie_id)
		var aprende: Array[Movimiento] = []
		for entrada: Dictionary in especie.aprendizaje:
			if catalogo.existe_movimiento(StringName(entrada["movimiento"])):
				aprende.append(catalogo.obtener_movimiento(StringName(entrada["movimiento"])))
		for mov: Movimiento in especie.movimientos + aprende + ([catalogo.movimiento_forcejeo()] if turno == 0 else []):
			var clave: StringName = StringName(String(especie_id) + "_" + String(mov.id)) if not especies.is_empty() else mov.id
			if (not ataques.is_empty() and String(mov.id) not in ataques) or root.has_meta(clave):
				continue
			root.set_meta(clave, true)
			turno += 1
			# Un ataque lo usa el jugador y el siguiente, el rival.
			var usuario: Node = pantalla.sprite_jugador if turno % 2 == 1 else pantalla.sprite_rival
			var objetivo: Node = pantalla.sprite_rival if turno % 2 == 1 else pantalla.sprite_jugador
			usuario.mostrar_especie(especie)
			objetivo.mostrar_especie(catalogo.obtener_especie(&"trice" if especie_id != &"trice" else &"t_rey"))
			var estado_fin: Array[bool] = [false]
			var inicio: int = Time.get_ticks_msec()
			var fin: Callable = func() -> void:
				await pantalla._animacion.animar(mov.id, usuario, objetivo)
				estado_fin[0] = true
			fin.call()
			var fotos: Array[Image] = []
			while not estado_fin[0]:
				await create_timer(0.05).timeout
				await RenderingServer.frame_post_draw
				fotos.append(root.get_texture().get_image())
			print("%-20s %.2f s" % [mov.id, (Time.get_ticks_msec() - inicio) / 1000.0])
			var tira: Image = Image.create(240 * CAPTURAS, 114, false, Image.FORMAT_RGBA8)
			for i: int in CAPTURAS:
				var foto: Image = fotos[mini(fotos.size() - 1, int((i + 0.5) * fotos.size() / CAPTURAS))]
				foto.convert(Image.FORMAT_RGBA8)
				foto.resize(240, 160, Image.INTERPOLATE_NEAREST)
				tira.blit_rect(foto, Rect2i(0, 0, 240, 114), Vector2i(240 * i, 0))
			tira.save_png(argumentos[0].path_join(String(clave) + ".png"))
			await process_frame
	quit()
