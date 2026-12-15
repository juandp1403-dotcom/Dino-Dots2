extends SceneTree
## Herramienta: la tienda de Harry en Puerto Junco (la lista más larga). Captura el principio de la lista, el
## final (desplazada, con la flechita de arriba), un nombre largo en letra chica y el selector de cantidad.
## Uso: godot --path . -s res://tests/herramientas/captura_tienda.gd -- <carpeta>

const ESCENA_TIENDA: String = "res://scenes/ui/tienda.tscn"

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 13
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.monedas = 2455
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "puerto_tambores_oidos", "rival_puerto_hecho"]:
		estado.poner_bandera(StringName(bandera))
	estado.punto_entrada = &"Norte"
	change_scene_to_file("res://scenes/niveles/puerto_junco.tscn")
	await _cuadros(40)
	var nivel: Node = current_scene
	var tienda: CanvasLayer = (load(ESCENA_TIENDA) as PackedScene).instantiate()
	nivel.add_child(tienda)
	tienda.abrir(nivel.ARTICULOS_HARRY)
	await _cuadros(20)
	await _captura("01_tienda_inicio")
	for i: int in 6:
		await _tocar(&"mover_abajo")
	await _cuadros(10)
	await _captura("02_unguento")
	for i: int in 3:
		await _tocar(&"mover_abajo")
	await _cuadros(10)
	await _captura("03_final")
	for i: int in 8:
		await _tocar(&"mover_arriba")
	await _tocar(&"aceptar")
	await _cuadros(10)
	await _tocar(&"mover_arriba")
	await _tocar(&"mover_arriba")
	await _cuadros(10)
	await _captura("04_cantidad")
	quit()


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tocar(accion: StringName) -> void:
	_tecla(accion, true)
	await process_frame
	await physics_frame
	await process_frame
	_tecla(accion, false)
	await process_frame
	await process_frame


func _tecla(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
