extends Control
## Pantalla de título (GDD 3, interfaz.md 2): la escena viva del risco (`EscenaTitulo`) con el logo y "PULSA ACEPTAR".
## Al pulsar suena un tambor, la nieve destella y entra el menú: Nueva partida → cinemática → elegir personaje → Nivel 0,
## o Continuar → la última partida guardada → el escenario donde quedó. Abajo, la guía de teclas (cada una se ilumina al pulsarla).

const ESCENA_INTRO: String = "res://scenes/cinematicas/intro.tscn"
const ESCENA_NIVEL_0: String = "res://scenes/niveles/nivel_0_prado.tscn"
const CARPETA_NIVELES: String = "res://scenes/niveles/"
const ESCENA_PRUEBA_COMBATE: String = "res://tests/escenas/prueba_pantalla_combate.tscn"

const CONTORNO: Color = Color("#2B1D12")
## Con el menú abierto, la escena se oscurece un poco.
const VELO_MENU: Color = Color(0.1, 0.07, 0.04, 0.18)
const TECLA_ACTIVA: Color = Color("#C83C28")

enum Opcion { NUEVA, CONTINUAR, COMBATE, SALIR }
const OPCIONES: PackedStringArray = ["Nueva partida", "Continuar", "Probar combate", "Salir"]
const AYUDAS: PackedStringArray = [
	"Empieza una aventura nueva.",
	"Sigue desde tu última partida guardada.",
	"Combates de prueba contra varios dinos.",
	"Cierra el juego.",
]
## [texto de la tecla, qué hace, acciones que la iluminan]
const TECLAS: Array = [
	["Z", "Aceptar", [&"aceptar"]],
	["X", "Volver", [&"cancelar"]],
	["Flechas", "Mover", [&"mover_arriba", &"mover_abajo", &"mover_izquierda", &"mover_derecha"]],
	["Esc", "Menú", [&"menu"]],
]
const RECT_PARTIDA: Rect2 = Rect2(4, 47, 232, 62)
const ANCHO_DINO: float = 42.0
const RECT_TECLAS: Rect2 = Rect2(4, 132, 232, 26)

## En el juego exportado no están las pruebas, y en el navegador no hay nada que cerrar: esas opciones no salen.
var _opciones: Array[Opcion] = [Opcion.NUEVA, Opcion.CONTINUAR, Opcion.COMBATE, Opcion.SALIR]
var _menu: MenuOpciones
var _panel_menu: Panel
## La lista de "Continuar" (null si está cerrada).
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
	_hay_partida = EstadoJuego.existe_partida()
	if not ResourceLoader.exists(ESCENA_PRUEBA_COMBATE):
		_opciones.erase(Opcion.COMBATE)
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
	var ancho: float = RECT_TECLAS.size.x / TECLAS.size()
	for i: int in TECLAS.size():
		var tecla: String = Movil.tecla(TECLAS[i][0])
		var x: float = RECT_TECLAS.position.x + i * ancho
		var ancho_tecla: float = 12.0 + tecla.length() * 5.0
		var caja: Panel = _panel(Rect2(x + (ancho - ancho_tecla) / 2.0, RECT_TECLAS.position.y, ancho_tecla, 14), &"Tecla")
		var letra: Label = _etiqueta(tecla, Vector2(0, 0), caja)
		letra.size = caja.size
		letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_teclas.append(caja)
		var uso: Label = _etiqueta(TECLAS[i][1], Vector2(x, RECT_TECLAS.position.y + 14))
		uso.size = Vector2(ancho, 13)
		uso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _bucle_menu() -> void:
	# Una elección durante el fundido de entrada se perdería.
	while Transicion.ocupada:
		await get_tree().process_frame
	await _pulsar_aceptar()
	while true:
		var eleccion: int = await _menu.elegir()
		match _opciones[eleccion]:
			Opcion.NUEVA:
				Transicion.cambiar_escena(ESCENA_INTRO)
				return
			Opcion.CONTINUAR:
				if _hay_partida and await _elegir_partida() and EstadoJuego.cargar():
					var escena: String = EstadoJuego.escena_actual
					if escena.is_empty() or not ResourceLoader.exists(escena):
						escena = ESCENA_NIVEL_0
					# Las cinemáticas ya cuentan dónde quedó la historia.
					Transicion.cambiar_escena(escena, EstadoJuego.ultima_visita() if escena.begins_with(CARPETA_NIVELES) else "")
					return
			Opcion.COMBATE:
				Transicion.cambiar_escena(ESCENA_PRUEBA_COMBATE)
				return
			Opcion.SALIR:
				Sonido.cerrar_juego()
				return


## "PULSA ACEPTAR": el tambor, un destello blanco como de nieve, y el menú entra desde la derecha.
func _pulsar_aceptar() -> void:
	while not Input.is_action_just_pressed(&"aceptar"):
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


## Lista con la última partida guardada. True si el jugador la elige.
func _elegir_partida() -> bool:
	var partida: Dictionary = EstadoJuego.partida_guardada()
	if partida.is_empty():
		_hay_partida = false   # está dañada
		_llenar_menu()
		return false
	var dinos: Array = partida["dinos"]
	_panel_menu.visible = false
	var panel: Panel = _panel(RECT_PARTIDA, &"Marco")
	_lista_partidas = MenuOpciones.new()
	_lista_partidas.position = Vector2(8, 7)
	panel.add_child(_lista_partidas)
	_lista_partidas.configurar([partida["nombre"]])
	_etiqueta(partida["nivel"], Vector2(98, 7), panel)
	var cuantos: Label = _etiqueta("1 dino" if dinos.size() == 1 else "%d dinos" % dinos.size(), Vector2(160, 7), panel)
	cuantos.size.x = RECT_PARTIDA.size.x - 168.0
	cuantos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i: int in dinos.size():
		if Catalogo.existe_especie(dinos[i]):
			var dibujo: DinoFino = DinoFino.new()
			panel.add_child(dibujo)
			dibujo.mostrar(Catalogo.obtener_especie(dinos[i]), Vector2(11.0 + (i + 0.5) * ANCHO_DINO, RECT_PARTIDA.size.y - 9.0))
	_ayuda.text = "Tu última partida guardada."
	var elegida: bool = await _lista_partidas.elegir() == 0
	if not elegida:
		_lista_partidas = null
		panel.queue_free()
		_panel_menu.visible = true
	return elegida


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
