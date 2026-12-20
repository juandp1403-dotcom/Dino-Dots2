extends CanvasLayer
## Autoload Dialogo: caja de texto del mapa, letra por letra, y preguntas con opciones
## (GDD 12.1). Mientras está abierta, `activo` es true y el jugador no se mueve.
## Uso:  await Dialogo.decir(["Primera página.", "Segunda."])
##       await Dialogo.decir("¡DETENTE!", "Alfi")   # dice quién habla: "Alfi: ¡DETENTE!"
##       var i: int = await Dialogo.preguntar("¿Guardar?", ["SÍ", "NO"])   # -1 = cancelado
##       await Dialogo.subtitulo("Texto en un pergamino, sobre la pantalla oscurecida.", "TÍTULO")

signal abierto
signal cerrado

const RECT_CAJA: Rect2 = Rect2(0, 112, 240, 48)
const MARGEN_OPCIONES: Vector2 = Vector2(6, 5)
const ALTO_FILA: float = 13.0
const SEGUNDOS_FUNDIDO_SUBTITULO: float = 0.5
## El letrero (`subtitulo`): un pergamino en el centro, con tinta oscura, y el título en una tablilla encima.
const RECT_LETRERO: Rect2 = Rect2(18, 54, 204, 54)
const ALTO_TABLILLA: float = 15.0
const COLOR_VELO: Color = Color(0.05, 0.03, 0.02, 0.86)
const COLOR_TINTA: Color = Color("#2B1D12")
const MARCO_RETRATO: Texture2D = preload("res://assets/sprites/ui/marco.png")

var activo: bool = false
var _caja: CajaTexto
var _marco_retrato: NinePatchRect
var _retrato: TextureRect
var _panel_opciones: Panel
var _menu: MenuOpciones
var _velo: ColorRect
var _letrero: Panel
var _tablilla: Panel
var _titulo_letrero: Label
var _subtitulo: Label
var _indicador_subtitulo: Label


func _ready() -> void:
	layer = 20
	_caja = CajaTexto.new()
	_caja.position = RECT_CAJA.position
	_caja.size = RECT_CAJA.size
	_caja.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_caja.visible = false
	add_child(_caja)
	_marco_retrato = NinePatchRect.new()
	_marco_retrato.texture = MARCO_RETRATO
	_marco_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_marco_retrato.patch_margin_left = 10
	_marco_retrato.patch_margin_top = 10
	_marco_retrato.patch_margin_right = 10
	_marco_retrato.patch_margin_bottom = 10
	_marco_retrato.position = Vector2(2, 56)
	_marco_retrato.size = Vector2(56, 56)
	_marco_retrato.visible = false
	add_child(_marco_retrato)
	_retrato = TextureRect.new()
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retrato.position = Vector2(4, 4)
	_retrato.size = Vector2(48, 48)
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_marco_retrato.add_child(_retrato)
	_panel_opciones = Panel.new()
	_panel_opciones.visible = false
	add_child(_panel_opciones)
	_menu = MenuOpciones.new()
	_menu.position = MARGEN_OPCIONES
	_menu.alto_fila = ALTO_FILA
	_panel_opciones.add_child(_menu)
	_velo = ColorRect.new()
	_velo.color = COLOR_VELO
	_velo.size = Vector2(240, 160)
	_velo.visible = false
	add_child(_velo)
	# El letrero: antes era letra clara flotando sobre el mapa (con la sombra clara del tema se empastaba);
	# ahora es un pergamino con tinta oscura, como la caja de diálogo.
	_letrero = Panel.new()
	_letrero.position = RECT_LETRERO.position
	_letrero.size = RECT_LETRERO.size
	_velo.add_child(_letrero)
	_subtitulo = Label.new()
	_subtitulo.position = Vector2(8, 7)
	_subtitulo.size = RECT_LETRERO.size - Vector2(16, 14)
	_subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitulo.add_theme_color_override(&"font_color", COLOR_TINTA)
	_letrero.add_child(_subtitulo)
	_indicador_subtitulo = Label.new()
	_indicador_subtitulo.text = "▼"
	_indicador_subtitulo.position = RECT_LETRERO.size - Vector2(11, 13)
	_indicador_subtitulo.add_theme_color_override(&"font_color", COLOR_TINTA)
	_letrero.add_child(_indicador_subtitulo)
	_tablilla = Panel.new()
	_tablilla.theme_type_variation = &"Tablon"
	_velo.add_child(_tablilla)
	_titulo_letrero = Label.new()
	_titulo_letrero.theme_type_variation = &"TextoTabla"
	_titulo_letrero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo_letrero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tablilla.add_child(_titulo_letrero)


## Muestra los textos uno tras otro y espera a que el jugador los cierre.
## Opcionalmente muestra un `retrato` (48x48) en marco de madera/hueso y dispara un `emote` en `emisor`.
func decir(textos: Variant, quien: String = "", retrato: Texture2D = null, emisor: Node = null, emote: StringName = &"") -> void:
	if emisor != null and emote != &"" and emisor.has_method(&"mostrar_emote"):
		await emisor.mostrar_emote(emote)
	# Una lista de frases (también PackedStringArray, como los `textos` de un Npc) o una sola frase.
	var lista: Array = textos if textos is Array else (Array(textos) if textos is PackedStringArray else [textos])
	_abrir()
	if retrato != null:
		_retrato.texture = retrato
		_marco_retrato.visible = true
	for texto: Variant in lista:
		await _caja.mostrar(String(texto), 0.0, false, true, quien)
	await _cerrar()


## Escribe la pregunta y muestra las opciones encima de la caja, a la derecha.
## Devuelve el índice elegido, o -1 si se canceló (cuando `permite_cancelar`).
func preguntar(texto: String, opciones: PackedStringArray, permite_cancelar: bool = true, quien: String = "") -> int:
	_abrir()
	await _caja.mostrar(texto, 0.0, false, false, quien)
	var fuente: Font = _caja.get_theme_font(&"font", &"Label")
	var tam: int = _caja.get_theme_font_size(&"font_size", &"Label")
	var ancho: float = 0.0
	for opcion: String in opciones:
		ancho = maxf(ancho, fuente.get_string_size(opcion, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x)
	ancho += MenuOpciones.ANCHO_CURSOR + MARGEN_OPCIONES.x * 2.0 + 2.0
	var alto: float = opciones.size() * ALTO_FILA + MARGEN_OPCIONES.y * 2.0
	_panel_opciones.size = Vector2(ceilf(ancho), alto)
	_panel_opciones.position = Vector2(RECT_CAJA.end.x - _panel_opciones.size.x - 2.0, RECT_CAJA.position.y - alto - 2.0)
	_menu.ancho_columna = ancho
	_menu.permite_cancelar = permite_cancelar
	_menu.indice = 0
	_menu.configurar(opciones, 1)
	_panel_opciones.visible = true
	var eleccion: int = await _menu.elegir()
	_panel_opciones.visible = false
	await _cerrar()
	return eleccion


## Subtítulo (GDD 7.1): texto centrado sobre la pantalla oscurecida. Se cierra con `aceptar`.
func subtitulo(texto: String, titulo: String = "") -> void:
	activo = true
	abierto.emit()
	_subtitulo.text = texto
	_titulo_letrero.text = titulo
	_tablilla.visible = not titulo.is_empty()
	var ancho_titulo: float = _titulo_letrero.get_minimum_size().x + 16.0
	_tablilla.size = Vector2(ancho_titulo, ALTO_TABLILLA)
	_tablilla.position = Vector2(roundf(120.0 - ancho_titulo / 2.0), RECT_LETRERO.position.y - ALTO_TABLILLA + 4.0)
	_titulo_letrero.size = _tablilla.size
	_indicador_subtitulo.visible = false
	_velo.modulate.a = 0.0
	_velo.visible = true
	# El letrero baja un poco mientras aparece.
	_letrero.position.y = RECT_LETRERO.position.y - 6.0
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_velo, "modulate:a", 1.0, SEGUNDOS_FUNDIDO_SUBTITULO)
	tween.tween_property(_letrero, "position:y", RECT_LETRERO.position.y, SEGUNDOS_FUNDIDO_SUBTITULO) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
	var tiempo: float = 0.0
	while true:
		await get_tree().process_frame
		tiempo += get_process_delta_time()
		_indicador_subtitulo.visible = fmod(tiempo, 1.0) < 0.5
		if Input.is_action_just_pressed(&"aceptar"):
			break
	tween = create_tween()
	tween.tween_property(_velo, "modulate:a", 0.0, SEGUNDOS_FUNDIDO_SUBTITULO)
	await tween.finished
	_velo.visible = false
	await _cerrar()


func _abrir() -> void:
	activo = true
	abierto.emit()
	_caja.limpiar()
	_caja.visible = true


func _cerrar() -> void:
	_caja.visible = false
	_marco_retrato.visible = false
	# La pulsación que cerró la caja no debe llegar al jugador en el mismo cuadro.
	await get_tree().process_frame
	activo = false
	cerrado.emit()
