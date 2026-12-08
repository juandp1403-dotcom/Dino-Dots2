extends SceneTree
## Herramienta: capturas de la evolución (GDD 6.2). T-Rey evoluciona en una especie de prueba con el
## sprite de T-Doom de arte/dinos/ (hasta el Hito 3 no está en los datos).
## Uso: godot --audio-driver Dummy --path . -s res://tests/herramientas/captura_evolucion.gd -- <carpeta_salida> [cancelar]

const CUADROS: int = 900
const CADA: int = 12


func _initialize() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	var carpeta: String = argumentos[0]
	var cancelar: bool = argumentos.size() > 1 and argumentos[1] == "cancelar"
	await process_frame
	var catalogo: Node = root.get_node("Catalogo")
	var estado: Node = root.get_node("EstadoJuego")
	var dialogo: Node = root.get_node("Dialogo")
	estado.nueva_partida("hombre", "", RandomNumberGenerator.new())

	# T-Doom de prueba: Carnivex con el sprite de T-Doom.
	var t_doom: DinoEspecie = catalogo.obtener_especie(&"carnivex").duplicate()
	t_doom.id = &"t_doom"
	t_doom.nombre = "T-Doom"
	var imagen: Image = Image.load_from_file(ProjectSettings.globalize_path("res://arte/dinos/t_doom.png"))
	t_doom.sprite_frente = ImageTexture.create_from_image(imagen)
	catalogo.get("_especies")[&"t_doom"] = t_doom
	estado.stats_especies["t_doom"] = GeneradorStats.generar(t_doom, RandomNumberGenerator.new())
	var t_rey: DinoEspecie = catalogo.obtener_especie(&"t_rey")
	t_rey.evoluciona_a = &"t_doom"
	t_rey.nivel_evolucion = 16

	var dino: DinoInstancia = estado.crear_dino(&"t_rey", 16)
	var pantalla: Node = load("res://scripts/ui/pantalla_evolucion.gd").new()
	root.add_child(pantalla)
	pantalla.call(&"evolucionar", dino)
	for cuadro: int in CUADROS:
		await process_frame
		var fase: String = pantalla.get(&"fase")
		if fase == "terminada":
			break
		if cancelar and fase == "cambio" and cuadro % 60 == 0:
			await _tocar("cancelar")
		elif dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1 and cuadro % 30 == 0:
			await _tocar("aceptar")
		if cuadro % CADA == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%04d.png" % [carpeta, cuadro])
	quit()


func _tocar(accion: String) -> void:
	_tecla(accion, true)
	await process_frame
	await physics_frame
	_tecla(accion, false)


func _tecla(accion: String, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
