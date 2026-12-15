extends PruebaBase
## Hito 10 (y Hito 5 de Dino-dots 2): título → PULSA ACEPTAR → menú → cinemática (6 escenas que terminan en el título)
## → elegir personaje y nombre → cueva de la madre, con teclas simuladas.

const TITULO: String = "res://scenes/ui/titulo.tscn"
const INTRO: String = "res://scenes/cinematicas/intro.tscn"
const ELEGIR: String = "res://scenes/ui/elegir_personaje.tscn"
const NIVEL_0: String = "res://scenes/niveles/velecium_cueva.tscn"
const MAX_CUADROS: int = 6000

var _estado: Node
var _transicion: Node


func ejecutar() -> void:
	_estado = autoload("EstadoJuego")
	_transicion = autoload("Transicion")
	_estado.reiniciar()
	_estado.ruta_guardado = "user://prueba_inicio.json"
	_estado.rutas_ranuras = PackedStringArray(["user://prueba_inicio.json", "user://prueba_inicio_2.json"])
	comprobar(ProjectSettings.get_setting("application/run/main_scene") == TITULO, "El juego empieza en la pantalla de título")

	# Título → PULSA ACEPTAR → Nueva partida → cinemática completa, pasando las 6 escenas con `aceptar`.
	await _abrir(TITULO)
	await _cuadros(5)
	comprobar(current_scene.esperando_aceptar and not current_scene.get("_capa_menu").visible, "El título espera ACEPTAR antes de mostrar el menú")
	await _abrir_menu()
	comprobar(current_scene.get("_capa_menu").visible, "ACEPTAR abre el menú")
	await _tocar(&"aceptar")
	await _en_escena(INTRO)
	comprobar(not _estado.partida_iniciada, "La partida no empieza hasta elegir personaje")
	for i: int in 6:
		await _hasta(func() -> bool: return current_scene.indice == i and current_scene.get("_cortina").modulate.a <= 0.0)
		comprobar(current_scene.indice == i, "Se ve la escena %d de la cinemática" % (i + 1))
		# La 6 (el valle del título) ya no lleva a la Voltardilla, solo los voladores del fondo.
		if i < 5:
			comprobar(current_scene.get("_escena").vivos() > 0, "La escena %d tiene dinos vivos" % (i + 1))
		var partes: int = current_scene.ESCENAS[i]["textos"].size()
		for k: int in partes:
			await _hasta(func() -> bool: return current_scene.get("_texto").text == current_scene.ESCENAS[i]["textos"][k])
			await _tocar(&"aceptar")   # completa el subtítulo
			await _cuadros(3)
			comprobar(current_scene.get("_texto").visible_ratio >= 1.0, "`aceptar` completa el subtítulo %d.%d" % [i + 1, k + 1])
			await _cuadros(2)
			await _tocar(&"aceptar")   # siguiente
	await _hasta(func() -> bool: return current_scene.esperando_titulo)
	comprobar(current_scene.get("_escena").titulo.con_logo, "La cinemática termina en la pantalla de título, con el logo")
	await _tocar(&"aceptar")
	await _en_escena(ELEGIR)

	# Cancelar vuelve al título; la cinemática se salta con `menu` y manteniendo `aceptar`.
	await _hasta(func() -> bool: return current_scene.menu.activo)
	await _tocar(&"cancelar")
	await _en_escena(TITULO)
	await _abrir_menu()
	await _tocar(&"aceptar")
	await _en_escena(INTRO)
	await _tocar(&"menu")
	await _hasta(func() -> bool: return current_scene.esperando_titulo)
	comprobar(current_scene.indice == 5, "`menu` salta la cinemática hasta la pantalla de título")
	await _tocar(&"aceptar")
	await _en_escena(ELEGIR)
	await _hasta(func() -> bool: return current_scene.menu.activo)
	await _tocar(&"cancelar")
	await _en_escena(TITULO)
	await _abrir_menu()
	await _tocar(&"aceptar")
	await _en_escena(INTRO)
	_enviar(&"aceptar", true)
	await _hasta(func() -> bool: return current_scene.esperando_titulo)
	_enviar(&"aceptar", false)
	comprobar(current_scene.indice == 5, "Mantener `aceptar` salta la cinemática hasta la pantalla de título")
	await _cuadros(3)
	await _tocar(&"aceptar")
	await _en_escena(ELEGIR)

	# Mujer, con nombre escrito en el teclado.
	await _hasta(func() -> bool: return current_scene.menu.activo)
	await _cuadros(3)
	await _tocar(&"mover_derecha")
	await _tocar(&"aceptar")
	var teclado: Node = current_scene.teclado
	await _hasta(func() -> bool: return teclado.visible)
	await _cuadros(2)
	comprobar(teclado.nombre == "Luz", "La Mujer trae el nombre por defecto Luz")
	for i: int in 3:
		await _tocar(&"cancelar")
	comprobar(teclado.nombre.is_empty(), "`cancelar` borra las letras")
	await _tocar(&"aceptar")
	comprobar(teclado.visible, "LISTO no acepta un nombre vacío")
	await _tocar(&"cancelar")
	await _hasta(func() -> bool: return current_scene.menu.activo)
	comprobar(not teclado.visible, "Con el nombre vacío, `cancelar` vuelve a elegir personaje")
	await _cuadros(3)
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return teclado.visible)
	await _cuadros(2)
	for i: int in 3:
		await _tocar(&"cancelar")
	teclado.fila = 1
	teclado.columna = 5
	await _tocar(&"aceptar")   # Ñ
	await _tocar(&"mover_arriba")
	await _tocar(&"mover_izquierda")
	await _tocar(&"aceptar")   # E
	comprobar(teclado.nombre == "Ñe", "Se escribe con mayúscula inicial ('%s')" % teclado.nombre)
	for i: int in 9:
		if teclado.fila < 3:
			await _tocar(&"aceptar")
	comprobar(teclado.nombre == "Ñeeeeeee" and teclado.fila == 3, "Máximo 8 letras, y el cursor salta a LISTO")
	await _tocar(&"aceptar")
	await _en_escena(NIVEL_0)
	comprobar(_estado.personaje == _estado.PERSONAJE_MUJER and _estado.nombre_jugador == "Ñeeeeeee", "La partida empieza con la Mujer y su nombre")
	comprobar(_estado.partida_iniciada and _estado.equipo.is_empty(), "La partida es nueva")
	current_scene.queue_free()
	_estado.ruta_guardado = _estado.RUTA_GUARDADO_POR_DEFECTO
	_estado.rutas_ranuras = _estado.RUTAS_RANURAS
	_estado.ranura = 0
	await _cuadros(2)


## En el título: PULSA ACEPTAR y espera a que el menú esté listo.
func _abrir_menu() -> void:
	await _hasta(func() -> bool: return current_scene.esperando_aceptar)
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return current_scene.get("_menu").activo)


func _abrir(ruta: String) -> void:
	change_scene_to_file(ruta)
	await _en_escena(ruta)


func _en_escena(ruta: String) -> void:
	await _hasta(func() -> bool: return current_scene != null and current_scene.scene_file_path == ruta and not _transicion.ocupada)
	comprobar(current_scene != null and current_scene.scene_file_path == ruta, "Se llega a %s" % ruta.get_file())


func _hasta(condicion: Callable) -> void:
	for i: int in MAX_CUADROS:
		if condicion.call():
			await _cuadros(2)
			return
		await process_frame
	comprobar(false, "Se cumplió la condición esperada antes del límite")


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tocar(accion: StringName) -> void:
	_enviar(accion, true)
	await _cuadros(2)
	_enviar(accion, false)
	await _cuadros(2)


func _enviar(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
