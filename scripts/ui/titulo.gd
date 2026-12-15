extends Control
## Pantalla de título (GDD 3, interfaz.md 2): la escena viva del risco (`EscenaTitulo`) con el logo y "PULSA ACEPTAR".
## Al pulsar suena un tambor, la nieve destella y entra el menú: Nueva partida → cinemática → elegir personaje → cueva de la madre,
## o Continuar → una de las 2 partidas guardadas → el escenario donde quedó. Abajo, la guía de teclas (cada una se ilumina al pulsarla).

const ESCENA_INTRO: String = "res://scenes/cinematicas/intro.tscn"
const CARPETA_NIVELES: String = "res://scenes/niveles/"

const CONTORNO: Color = Color("#2B1D12")
## Con el menú abierto, la escena se oscurece un poco.
const VELO_MENU: Color = Color(0.1, 0.07, 0.04, 0.18)
const TECLA_ACTIVA: Color = Color("#C83C28")

enum Opcion { NUEVA, CONTINUAR, SALIR }
const OPCIONES: PackedStringArray = ["Nueva partida", "Continuar", "Salir"]
const AYUDAS: PackedStringArray = [
	"Empieza una aventura nueva.",
	"Sigue una de tus partidas guardadas.",
	"Cierra el juego.",
]
## [texto de la tecla, qué hace, acciones que la iluminan]
const TECLAS: Array = [
	["Z", "Aceptar", [&"aceptar"]],
	["X", "Volver", [&"cancelar"]],
	["Flechas", "Mover", [&"mover_arriba", &"mover_abajo", &"mover_izquierda", &"mover_derecha"]],
	["Esc", "Menú", [&"menu"]],
]
## Las 2 ranuras de partida, una tarjeta debajo de otra: nombre, lugar y los 6 dinos del equipo.
const RECT_RANURA: Rect2 = Rect2(4, 41, 232, 35)
const SEPARACION_RANURAS: float = 36.0
const ANCHO_DINO: float = 20.0
## El lugar de la partida, bajo el nombre: marrón más claro que el nombre, pero bien legible.
const COLOR_LUGAR: Color = Color("#6B4A2E")
const CAJA_DINO: Vector2 = Vector2(21, 27)
const TEXTO_SOBRESCRIBIR: String = "Al guardar se borrará la partida de %s. ¿Empezar en esta ranura?"
const SI_NO: PackedStringArray = ["Sí", "No"]
const RECT_TECLAS: Rect2 = Rect2(4, 132, 232, 26)

## En el navegador no hay nada que cerrar: SALIR no sale.
var _opciones: Array[Opcion] = [Opcion.NUEVA, Opcion.CONTINUAR, Opcion.SALIR]
var _menu: MenuOpciones
var _panel_menu: Panel
## La lista de ranuras de "Continuar" o "Nueva partida" (null si está cerrada).
var _lista_partidas: MenuOpciones = null
var _ayuda: Label
var _teclas: Array[Panel] = []
var _hay_partida: bool = false
var escena: EscenaTitulo
## Todo lo del menú: aparece al pulsar ACEPTAR.
var _capa_menu: Control
## True mientras espera ACEPTAR para abrir el menú.
var esperando_aceptar: bool = true


func _ready() -> void:
	Sonido.escena("titulo")
	_hay_partida = EstadoJuego.hay_alguna_partida()
	if OS.has_feature("web"):
		_opciones.erase(Opcion.SALIR)
	escena = EscenaTitulo.new()
	add_child(escena)
	_capa_menu = Control.new()
	_capa_menu.size = Vector2(240, 160)
	_capa_menu.visible = false
	add_child(_capa_menu)
	var velo: ColorRect = ColorRect.new()
	velo.color = VELO_MENU
	velo.position = Vector2(0, 40)
	velo.size = Vector2(240, 120)
	_capa_menu.add_child(velo)
	_crear_menu()
	_crear_guia_teclas()
	_bucle_menu()
	if await EstadoJuego.recuperar_partida() and is_inside_tree():
		_hay_partida = true
		_llenar_menu()


func _crear_menu() -> void:
	_panel_menu = _panel(Rect2(128, 47, 106, _opciones.size() * 13 + 10), &"Marco")
	_menu = MenuOpciones.new()
	_menu.position = Vector2(6, 5)
	_menu.ancho_columna = 94.0
	_menu.permite_cancelar = false
	_panel_menu.add_child(_menu)
	var caja_ayuda: Panel = _panel(Rect2(4, 113, 232, 17))
	_ayuda = _etiqueta("", Vector2(6, 2), caja_ayuda)
	_menu.seleccion_cambiada.connect(_al_cambiar_seleccion)
	_llenar_menu()


func _llenar_menu() -> void:
	var textos: PackedStringArray = []
	var habilitadas: Array[bool] = []
	for opcion: Opcion in _opciones:
		textos.append(OPCIONES[opcion])
		habilitadas.append(opcion != Opcion.CONTINUAR or _hay_partida)
	if _hay_partida:
		_menu.indice = _opciones.find(Opcion.CONTINUAR)
	_menu.configurar(textos, 1, habilitadas)
	_al_cambiar_seleccion(_menu.indice)


func _al_cambiar_seleccion(indice: int) -> void:
	var opcion: Opcion = _opciones[indice]
	_ayuda.text = AYUDAS[opcion] if opcion != Opcion.CONTINUAR or _hay_partida else "No hay ninguna partida guardada."


func _crear_guia_teclas() -> void:
	# Las teclas van sobre un tablón: sueltas sobre la nieve, sus nombres se perdían.
	_panel(RECT_TECLAS.grow_individual(0, 1, 0, 1), &"Tablon")
	var ancho: float = RECT_TECLAS.size.x / TECLAS.size()
	for i: int in TECLAS.size():
		var tecla: String = Movil.tecla(TECLAS[i][0])
		var x: float = RECT_TECLAS.position.x + i * ancho
		var ancho_tecla: float = 12.0 + tecla.length() * 5.0
		var caja: Panel = _panel(Rect2(x + (ancho - ancho_tecla) / 2.0, RECT_TECLAS.position.y + 1.0, ancho_tecla, 13), &"Tecla")
		var letra: Label = _etiqueta(tecla, Vector2(0, 0), caja)
		letra.size = caja.size
		letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_teclas.append(caja)
		var uso: Label = _etiqueta(TECLAS[i][1], Vector2(x, RECT_TECLAS.position.y + 13))
		uso.theme_type_variation = &"TextoTabla"
		uso.size = Vector2(ancho, 13)
		uso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _bucle_menu() -> void:
	# Una elección durante el fundido de entrada se perdería.
	while Transicion.ocupada:
		await get_tree().process_frame
	await _pulsar_aceptar()
	while is_inside_tree():
		var eleccion: int = await _menu.elegir()
		if eleccion < 0 or not is_inside_tree():
			continue
		match _opciones[eleccion]:
			Opcion.NUEVA:
				# Sin ninguna partida guardada, va a la primera ranura sin preguntar.
				var libre: int = 0 if not _hay_partida else await _elegir_ranura(true)
				if libre < 0:
					continue
				EstadoJuego.usar_ranura(libre)
				Transicion.cambiar_escena(ESCENA_INTRO)
				return
			Opcion.CONTINUAR:
				if not _hay_partida:
					continue
				var elegida: int = await _elegir_ranura(false)
				if elegida < 0:
					continue
				EstadoJuego.usar_ranura(elegida)
				if EstadoJuego.cargar():
					var escena: String = EstadoJuego.escena_para_continuar()
					# Las cinemáticas ya cuentan dónde quedó la historia.
					Transicion.cambiar_escena(escena, EstadoJuego.ultima_visita() if escena.begins_with(CARPETA_NIVELES) else "")
					return
			Opcion.SALIR:
				Sonido.cerrar_juego()
				return


## "PULSA ACEPTAR": el tambor, un destello blanco como de nieve, y el menú entra desde la derecha.
func _pulsar_aceptar() -> void:
	while not Input.is_action_just_pressed(&"aceptar"):
		if not is_inside_tree():
			return
		await get_tree().process_frame
	esperando_aceptar = false
	Sonido.suceso(&"tambor_piel")
	escena.con_pulsa = false
	var destello: ColorRect = ColorRect.new()
	destello.color = Color(1, 1, 1, 0.85)
	destello.size = Vector2(240, 160)
	add_child(destello)
	destello.create_tween().tween_property(destello, "modulate:a", 0.0, 0.45).finished.connect(destello.queue_free)
	_capa_menu.visible = true
	_panel_menu.position.x += 120.0
	create_tween().tween_property(_panel_menu, "position:x", _panel_menu.position.x - 120.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame


## Las 2 ranuras de partida. Para continuar solo se eligen las que tienen partida; para una nueva, cualquiera
## (si tiene partida, pregunta antes: se borrará al guardar). Devuelve la ranura, o -1 si se vuelve atrás.
func _elegir_ranura(nueva: bool) -> int:
	var partidas: Array[Dictionary] = []
	for ruta: String in EstadoJuego.rutas_ranuras:
		partidas.append(EstadoJuego.partida_guardada(ruta))
	if not nueva and partidas.all(func(p: Dictionary) -> bool: return p.is_empty()):
		_hay_partida = false   # están dañadas
		_llenar_menu()
		return -1
	_panel_menu.visible = false
	var tarjetas: Control = Control.new()
	tarjetas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_menu.add_child(tarjetas)
	var textos: PackedStringArray = []
	var habilitadas: Array[bool] = []
	for i: int in partidas.size():
		_tarjeta(tarjetas, i, partidas[i])
		textos.append("%d  %s" % [i + 1, partidas[i]["nombre"]] if not partidas[i].is_empty() else "%d  Vacía" % (i + 1))
		habilitadas.append(nueva or not partidas[i].is_empty())
	_lista_partidas = MenuOpciones.new()
	_lista_partidas.position = RECT_RANURA.position + Vector2(10, 3)
	_lista_partidas.alto_fila = SEPARACION_RANURAS
	_lista_partidas.ancho_columna = 80.0
	tarjetas.add_child(_lista_partidas)
	_lista_partidas.indice = habilitadas.find(true)
	_lista_partidas.configurar(textos, 1, habilitadas)
	_ayuda.text = "¿En qué ranura empiezas?" if nueva else "¿Qué partida sigues?"
	var elegida: int = -1
	while true:
		elegida = await _lista_partidas.elegir()
		if elegida < 0:
			break
		if not habilitadas[elegida]:
			continue
		if nueva and not partidas[elegida].is_empty():
			var respuesta: int = await Dialogo.preguntar(TEXTO_SOBRESCRIBIR % partidas[elegida]["nombre"], SI_NO)
			if respuesta != 0:
				continue
		break
	_lista_partidas = null
	tarjetas.queue_free()
	_panel_menu.visible = true
	_al_cambiar_seleccion(_menu.indice)
	return elegida


## La tarjeta de una ranura: nombre (lo pone la lista), lugar y los 6 dinos del equipo en pequeño.
func _tarjeta(padre: Control, numero: int, partida: Dictionary) -> void:
	var rect: Rect2 = Rect2(RECT_RANURA.position + Vector2(0, numero * SEPARACION_RANURAS), RECT_RANURA.size)
	var tarjeta: Panel = Panel.new()
	tarjeta.theme_type_variation = &"Marco"
	tarjeta.position = rect.position
	tarjeta.size = rect.size
	tarjeta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(tarjeta)
	# El lugar a tamaño real: la letra pixel encogida (×0.75) se deformaba y no se leía.
	var lugar: Label = _etiqueta("Sin partida guardada" if partida.is_empty() else partida["nivel"], Vector2(19, 18), tarjeta)
	lugar.size = Vector2(rect.size.x - 25.0 - Balance.MAX_EQUIPO * ANCHO_DINO, 13)
	lugar.clip_text = true
	lugar.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lugar.add_theme_color_override(&"font_color", COLOR_LUGAR)
	if partida.is_empty():
		tarjeta.modulate = Color(1, 1, 1, 0.8)
		return
	var dinos: Array = partida["dinos"]
	var x0: float = rect.size.x - 6.0 - Balance.MAX_EQUIPO * ANCHO_DINO
	for i: int in mini(dinos.size(), Balance.MAX_EQUIPO):
		if Catalogo.existe_especie(dinos[i]):
			var dibujo: DinoFino = DinoFino.new()
			tarjeta.add_child(dibujo)
			dibujo.mostrar(Catalogo.obtener_especie(dinos[i]), Vector2(x0 + (i + 0.5) * ANCHO_DINO, rect.size.y - 3.0), CAJA_DINO)


func _process(_delta: float) -> void:
	for i: int in TECLAS.size():
		var activa: bool = false
		for accion: StringName in TECLAS[i][2]:
			activa = activa or Input.is_action_pressed(accion)
		_teclas[i].self_modulate = Color(1.0, 0.78, 0.6) if activa else Color.WHITE
		_teclas[i].get_child(0).add_theme_color_override(&"font_color", TECLA_ACTIVA if activa else CONTORNO)


func _panel(rect: Rect2, variacion: StringName = &"") -> Panel:
	var panel: Panel = Panel.new()
	panel.theme_type_variation = variacion
	panel.position = rect.position
	panel.size = rect.size
	_capa_menu.add_child(panel)
	return panel


func _etiqueta(texto: String, posicion: Vector2, padre: Node = null) -> Label:
	if padre == null:
		padre = _capa_menu
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	padre.add_child(etiqueta)
	return etiqueta
