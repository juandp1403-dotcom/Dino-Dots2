extends SceneTree
## Herramienta: el HUD de combate (cajas de los dinos, menú de acciones y de ataques) en un combate
## salvaje, esperando a cada menú en vez de contar cuadros.
## Uso: godot --path . -s res://tests/herramientas/captura_hud.gd -- <carpeta_salida> [rival] [nivel]

const MAX_CUADROS: int = 3000

var carpeta: String
var pantalla: Node


func _initialize() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	carpeta = argumentos[0]
	var id_rival: StringName = StringName(argumentos[1]) if argumentos.size() > 1 else &"pachydomo"
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.equipo[0] = estado.crear_dino(&"t_rey", 12)   # con 4 ataques
	estado.agregar_dino(&"mozza")
	estado.agregar_dino(&"trice")
	estado.dino_principal().ps_actual -= 11
	estado.dino_principal().experiencia += 40
	estado.agregar_objeto(&"red")
	pantalla = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	pantalla.combatir(estado.equipo, [estado.crear_dino(id_rival)] as Array[DinoInstancia],
		{"salvaje": true, "modo_ia": "suave"}, rng)
	await _hasta_menu(pantalla.menu_acciones)
	await _captura("01_acciones")
	await _tocar(&"aceptar")
	await _hasta_menu(pantalla.menu_movimientos)
	await _captura("02_ataques")
	await _tocar(&"mover_abajo")
	await _captura("03_ataque_2")
	quit()


## Pulsa `aceptar` en los diálogos hasta que el menú está activo.
func _hasta_menu(menu: Node) -> void:
	for i: int in MAX_CUADROS:
		if menu.activo:
			for k: int in 20:
				await process_frame
			return
		if i % 30 == 0:
			await _tocar(&"aceptar")
		await process_frame
	push_error("El menú no se activó")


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
