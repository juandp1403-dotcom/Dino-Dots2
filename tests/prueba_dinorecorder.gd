extends PruebaBase
## La Dinorecorder (GDD 6.3.3, interfaz.md 6): sale en el menú de pausa cuando Farmsworth ya la entregó,
## abre en el primer dino visto, pasa de hoja con las flechas (±1 y ±10, dando la vuelta), tiene los
## textos de los 55 dinos y se cierra con `cancelar`.

const ESCENA_MENU: String = "res://scenes/ui/menu_pausa.tscn"
const MAX_CUADROS: int = 600

var _estado: Node
var _menu: Node
var _terminado: Array[bool] = [false]


func ejecutar() -> void:
	_estado = autoload("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12
	_estado.nueva_partida(_estado.PERSONAJE_MUJER, "Prueba", rng)
	_estado.dar_dino_inicial(&"mozza")
	_estado.anotar_visto(&"trice")
	_prueba_datos()

	# Sin la Dinorecorder entregada, no sale en el menú.
	_menu = (load(ESCENA_MENU) as PackedScene).instantiate()
	root.add_child(_menu)
	await _cuadros(2)
	comprobar(not _textos_menu().has("DINORECORDER"), "Sin la bandera, el menú no muestra DINORECORDER")
	_menu.queue_free()
	await _cuadros(2)

	_estado.poner_bandera(_estado.BANDERA_BOLSA_ABIERTA)
	_menu = (load(ESCENA_MENU) as PackedScene).instantiate()
	root.add_child(_menu)
	_abrir_menu()
	await _cuadros(4)
	comprobar(_textos_menu().find("DINORECORDER") == 2, "Con la bandera, DINORECORDER va después de MOCHILA")
	await _tocar(&"mover_abajo")
	await _tocar(&"mover_abajo")
	await _tocar(&"aceptar")
	await _hasta(func() -> bool: return _libro() != null and _libro().esta_abierta())
	var libro: Node = _libro()
	comprobar(libro != null, "DINORECORDER abre el libro")
	if libro == null:
		return
	var trice: int = autoload("Catalogo").obtener_especie(&"trice").numero
	var mozza: int = autoload("Catalogo").obtener_especie(&"mozza").numero
	comprobar(libro.numero == mini(trice, mozza), "Abre en el primer dino visto")
	var inicio: int = libro.numero
	await _tocar(&"mover_derecha")
	comprobar(libro.numero == inicio + 1, "Derecha pasa a la hoja siguiente")
	await _tocar(&"mover_abajo")
	comprobar(libro.numero == inicio + 11, "Abajo salta 10 hojas")
	await _tocar(&"mover_arriba")
	await _tocar(&"mover_izquierda")
	comprobar(libro.numero == inicio, "Arriba e izquierda vuelven atrás")
	libro.abrir(1)
	await _cuadros(2)
	await _tocar(&"mover_izquierda")
	comprobar(libro.numero == 55, "Antes de la primera hoja está la última (Elasmodraco)")
	await _tocar(&"cancelar")
	await _hasta(func() -> bool: return _menu.dinorecorder == null)
	comprobar(_menu.dinorecorder == null, "`cancelar` cierra el libro y vuelve al menú")
	await _tocar(&"cancelar")
	await _hasta(func() -> bool: return _terminado[0])
	comprobar(_terminado[0], "El menú de pausa se cierra")
	_menu.queue_free()
	await process_frame


func _prueba_datos() -> void:
	var guion: GDScript = load("res://scripts/ui/pantalla_dinorecorder.gd")
	var especies: Array = guion.call(&"especies_en_orden")
	comprobar(especies.size() == 55, "La Dinorecorder tiene 55 hojas")
	var seguidos: bool = true
	for i: int in especies.size():
		seguidos = seguidos and especies[i].numero == i + 1
	comprobar(seguidos, "Las hojas van del 1 al 55 sin huecos")
	var datos: Dictionary = guion.call(&"cargar_datos")
	var faltan: Array = []
	for especie: DinoEspecie in especies:
		var notas: Dictionary = datos.get(String(especie.id), {})
		for campo: String in ["frase", "altura", "peso", "habitat", "dieta", "biologia"]:
			if String(notas.get(campo, "")).is_empty():
				faltan.append("%s.%s" % [especie.id, campo])
	comprobar(faltan.is_empty(), "Cada dino tiene sus notas de campo (faltan: %s)" % [faltan])


func _textos_menu() -> PackedStringArray:
	return _menu.get(&"_menu").get(&"_opciones")


func _libro() -> Node:
	return _menu.dinorecorder


func _abrir_menu() -> void:
	await _menu.abrir()
	_terminado[0] = true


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
	await process_frame
	await process_frame
	_enviar(accion, false)
	await process_frame
	await process_frame


func _enviar(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
