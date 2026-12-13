extends SceneTree
## Herramienta: capturas de las estadísticas que suben y bajan en combate (AnimacionAtaque.etapa).
## Un T-Rey con Blindaje (sube su Defensa) y Meneo (baja la del rival).
## Uso: godot --path . -s res://tests/herramientas/captura_etapas.gd -- <carpeta_salida>

var carpeta: String
var pantalla: Node
var dialogo: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var catalogo: Node = root.get_node("Catalogo")
	dialogo = root.get_node("Dialogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	estado.nueva_partida("hombre", "", rng)
	var dino: DinoInstancia = estado.crear_dino(&"t_rey", 20)
	dino.reemplazar_ataque(0, catalogo.obtener_movimiento(&"blindaje"))
	dino.reemplazar_ataque(1, catalogo.obtener_movimiento(&"meneo"))
	estado.equipo = [dino] as Array[DinoInstancia]
	var rival: DinoInstancia = estado.crear_dino(&"trice", 5)
	pantalla = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	pantalla.combatir(estado.equipo, [rival] as Array[DinoInstancia], {"criticos": false}, rng)
	for i: int in 2:
		await _hasta(func() -> bool: return pantalla.menu_acciones.activo)
		await _tocar(&"aceptar")
		await _hasta(func() -> bool: return pantalla.menu_movimientos.activo)
		if i == 1:
			await _tocar(&"mover_abajo")
		await _tocar(&"aceptar")
		await _hasta(_hay_etapa)
		for vez: int in 3:
			await _cuadros(6 if vez == 0 else 10)
			await _captura("%d_%s_%d" % [i, "blindaje" if i == 0 else "meneo", vez])
	quit()


func _hay_etapa() -> bool:
	return pantalla._animacion.en_etapa


func _hasta(condicion: Callable) -> void:
	for i: int in 4000:
		if condicion.call():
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
