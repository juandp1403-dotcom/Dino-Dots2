extends SceneTree
## Herramienta: la red lanzada (RedLanzada) contra un salvaje, en varias capturas.
## Uso: godot --path . -s res://tests/herramientas/captura_red.gd -- <carpeta> <rival> <red> <atrapado 0|1>

## Segundos (desde el lanzamiento) de cada captura.
const MOMENTOS: Array[float] = [0.25, 0.8, 1.2, 2.25, 2.4, 2.6, 2.85]
const MAX_CUADROS: int = 3000

var carpeta: String
var pantalla: Node


func _initialize() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	carpeta = argumentos[0]
	var id_rival: StringName = StringName(argumentos[1])
	var id_red: StringName = StringName(argumentos[2])
	var atrapado: bool = argumentos[3] == "1"
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	pantalla = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	pantalla.combatir(estado.equipo, [estado.crear_dino(id_rival)] as Array[DinoInstancia],
		{"salvaje": true, "modo_ia": "suave"}, rng)
	for i: int in MAX_CUADROS:
		if pantalla.menu_acciones.activo:
			break
		if i % 30 == 0:
			_tecla(&"aceptar")
		await process_frame
	pantalla.panel_acciones.visible = false
	pantalla.call(&"_animar_red", id_red, 2, atrapado)
	var inicio: float = Time.get_ticks_msec() / 1000.0
	for k: int in MOMENTOS.size():
		while Time.get_ticks_msec() / 1000.0 - inicio < MOMENTOS[k]:
			await process_frame
		await RenderingServer.frame_post_draw
		var ruta: String = carpeta.path_join("%s_%d.png" % [id_rival, k])
		root.get_texture().get_image().save_png(ruta)
	quit()


func _tecla(accion: StringName) -> void:
	for pulsada: bool in [true, false]:
		var evento: InputEventAction = InputEventAction.new()
		evento.action = accion
		evento.pressed = pulsada
		Input.parse_input_event(evento)
