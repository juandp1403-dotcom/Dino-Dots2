extends SceneTree
## Herramienta: VOLAR. Captura el despegue en Aldea Tres Ríos y el aterrizaje en Aldea Raíz, como chico y chica.
## Uso: godot --path . -s res://tests/herramientas/captura_vuelo.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	for genero: String in ["hombre", "mujer"]:
		await _volar(genero)
	quit()


func _volar(genero: String) -> void:
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida(genero, "", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.agregar_dino(&"pterocatcher")
	estado.poner_bandera(&"habilidad_volar")
	estado.visitar_lugar("res://scenes/niveles/aldea_raiz.tscn")
	change_scene_to_file("res://scenes/niveles/aldea_tres_rios.tscn")
	await _cuadros(30)
	var nivel: Node = current_scene
	nivel.prob_encuentro = 0
	nivel.get_node("Entidades/Jugador").colocar(Vector2i(10, 10), Vector2i.DOWN)
	await _cuadros(5)
	nivel.volar_a(&"aldea_raiz")
	var n: int = 0
	var trans: Node = root.get_node("Transicion")
	for i: int in 900:
		await process_frame
		_aceptar_si_dialogo()
		if i in [70, 100, 130, 160, 190]:
			n += 1
			await _captura("%s_despega_%d" % [genero, n])
		if i > 200 and current_scene != nivel and not trans.ocupada:
			break
	n = 0
	for i: int in 200:
		await process_frame
		if i in [10, 30, 50, 70, 90]:
			n += 1
			await _captura("%s_aterriza_%d" % [genero, n])


func _aceptar_si_dialogo() -> void:
	var dialogo: Node = root.get_node("Dialogo")
	if dialogo.activo and Engine.get_process_frames() % 20 == 0:
		var ev: InputEventAction = InputEventAction.new()
		ev.action = &"aceptar"
		ev.pressed = true
		Input.parse_input_event(ev)
		var suelta: InputEventAction = InputEventAction.new()
		suelta.action = &"aceptar"
		Input.parse_input_event(suelta)


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
