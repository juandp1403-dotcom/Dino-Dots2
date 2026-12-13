extends SceneTree
## Herramienta: capturas del Hito 3b (Dino-dots 2).
## Equipo de 6 con un dino paralizado contra un rival envenenado: etiquetas PAR / ENV, la pantalla
## DINOS con 6 filas y la pregunta de AprenderAtaque al subir de nivel con 4 ataques y la pantalla para elegir cuál olvidar.
## Uso: godot --path . -s res://tests/herramientas/captura_efectos.gd -- <carpeta_salida>

var carpeta: String
var pantalla: Node
var dialogo: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	dialogo = root.get_node("Dialogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4
	estado.nueva_partida("hombre", "", rng)
	var equipo: Array[DinoInstancia] = []
	for datos: Array in [[&"t_rey", 9], [&"mozza", 8], [&"trice", 7], [&"voltardilla", 6], [&"tundruthus", 12], [&"lavasuchus", 30]]:
		equipo.append(estado.crear_dino(datos[0], datos[1]))
	equipo[0].experiencia = equipo[0].exp_para_subir() - 1
	equipo[0].estado = DinoInstancia.ESTADO_PARALIZADO
	equipo[2].ps_actual = 0
	estado.equipo = equipo
	var rival: DinoInstancia = estado.crear_dino(&"trice", 9)
	rival.ps_actual = 1
	rival.estado = DinoInstancia.ESTADO_ENVENENADO
	pantalla = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	# rng fijo: la parálisis no le quita el turno al T-Rey.
	pantalla.combatir(estado.equipo, [rival] as Array[DinoInstancia], {"modo_ia": "lider", "criticos": false}, rng)

	await _hasta(func() -> bool: return pantalla.menu_acciones.activo)
	await _captura("01_estados_par_env")
	await _tocar(&"mover_derecha")
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return pantalla.pantalla_equipo != null and pantalla.pantalla_equipo.lista.activo)
	await _captura("02_equipo_de_6")
	await _tocar(&"cancelar")
	await _hasta(func() -> bool: return pantalla.menu_acciones.activo)
	await _tocar(&"mover_izquierda")
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return pantalla.menu_movimientos.activo)
	await _tocar(&"aceptar")
	for i: int in 4000:
		if dialogo._menu.activo:
			break
		if pantalla.menu_acciones.activo:
			await _tocar(&"mover_izquierda")
			await _tocar(&"mover_arriba")
			await _tocar(&"aceptar")
		elif pantalla.caja_texto.esperando or pantalla.menu_movimientos.activo or (dialogo.activo and dialogo._caja.esperando):
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _cuadros(10)
	await _captura("03_quiere_aprender")
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return not get_nodes_in_group(&"pantalla_aprender").is_empty())
	await _cuadros(20)
	await _captura("04_cual_olvida")
	await _tocar(&"mover_abajo")
	await _cuadros(6)
	await _captura("05_olvidaria_el_segundo")
	await _tocar(&"mover_arriba")
	await _tocar(&"mover_arriba")
	await _cuadros(6)
	await _captura("06_el_nuevo")
	quit()


func _hasta(condicion: Callable) -> void:
	for i: int in 4000:
		if condicion.call():
			await _cuadros(4)
			return
		if pantalla.caja_texto.esperando or (dialogo.activo and dialogo._caja.esperando):
			await _tocar(&"aceptar")
		else:
			await process_frame
	print("Tiempo agotado esperando una condición")


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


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
