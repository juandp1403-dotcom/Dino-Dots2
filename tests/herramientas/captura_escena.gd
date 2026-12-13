extends SceneTree
## Herramienta: abre un mapa con una partida nueva y guarda unas capturas seguidas (para ver las nubes
## moverse, los interiores, los NPC…).
## Uso: godot --path . -s res://tests/herramientas/captura_escena.gd -- <carpeta> <escena> [x y] [banderas,...]
##   <escena>: el nombre en scenes/niveles (p. ej. velecium_tienda). x y: casilla del jugador.
##   banderas: separadas por comas, se ponen antes de entrar (p. ej. bolsa_abierta,tutorial_hecho).

const CAPTURAS: int = 3
const CUADROS_ENTRE: int = 90


func _initialize() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	var carpeta: String = argumentos[0]
	var escena: String = argumentos[1]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("hombre", "")
	estado.dar_dino_inicial(&"t_rey")
	if argumentos.size() > 4:
		for bandera: String in argumentos[4].split(",", false):
			estado.poner_bandera(StringName(bandera))
	change_scene_to_file("res://scenes/niveles/%s.tscn" % escena)
	await _cuadros(30)
	if argumentos.size() > 3:
		var jugador: Node = current_scene.get_node_or_null("Entidades/Jugador")
		if jugador != null:
			jugador.colocar(Vector2i(int(argumentos[2]), int(argumentos[3])), Vector2i.DOWN)
	# Que pase cualquier diálogo de entrada.
	for i: int in 40:
		var dialogo: Node = root.get_node("Dialogo")
		if not dialogo.get(&"activo"):
			break
		_tecla(&"aceptar")
		await _cuadros(12)
	await _cuadros(20)
	for k: int in CAPTURAS:
		await RenderingServer.frame_post_draw
		var ruta: String = carpeta.path_join("%s_%d.png" % [escena, k])
		root.get_texture().get_image().save_png(ruta)
		print("Captura: ", ruta)
		await _cuadros(CUADROS_ENTRE)
	quit()


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tecla(accion: StringName) -> void:
	for pulsada: bool in [true, false]:
		var evento: InputEventAction = InputEventAction.new()
		evento.action = accion
		evento.pressed = pulsada
		Input.parse_input_event(evento)
