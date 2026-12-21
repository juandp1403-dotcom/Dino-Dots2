class_name PantallaMapa
extends Control
## El Mapa de la madre (MapaMundo), entero en pantalla, como el mapa de la región de Rojo Fuego: el dibujo del
## mundo visto desde lo alto, los caminos, los pueblos (cuadros grandes), las rutas (cuadros chicos) y los
## santuarios (rombos). Los lugares ya visitados van en color; los demás, apagados. Late una flecha donde está
## el jugador y una estrella donde sigue la historia (`MapaMundo.objetivo`), que se lee en la franja.
## Con las flechas el cursor salta al lugar más cercano en esa dirección y la caja de abajo cuenta qué es. El
## dibujo va reducido (ESCALA) para que no lo tape nada: arriba la franja del objetivo, a la derecha la leyenda.
## En modo volar (`elegir_destino`), `aceptar` elige un lugar ya visitado con dónde aterrizar.
## Uso:  var mapa: PantallaMapa = PantallaMapa.new(); padre.add_child(mapa); await mapa.abrir()

signal cerrada(lugar: StringName)

const RUTA_DIBUJO: String = "res://assets/sprites/ui/mapa_mundo.png"
const ALTO_CAJA: float = 43.0
## La ventana de la meta en la franja de arriba, y cómo corre el texto si no cabe (píxeles y segundos).
const ANCHO_OBJETIVO: float = 218.0
const VELOCIDAD_OBJETIVO: float = 28.0
const PAUSA_OBJETIVO: float = 1.6
const ALTO_FRANJA: float = 13.0
## El dibujo del mundo (240×160) reducido entre la franja y la caja; a su derecha, la leyenda.
const ESCALA: float = 0.65
const ORIGEN: Vector2 = Vector2(2, 13)
const X_LEYENDA: float = 160.0
const LEYENDA: PackedStringArray = ["Pueblo", "Ruta", "Santuario", "Sin visitar", "Estás aquí", "Meta", "Legendario"]
const LEYENDA_VOLAR: PackedStringArray = ["Pueblo", "Ruta", "Santuario", "No se puede", "Estás aquí", "Meta", "Legendario"]
const COLOR_CORONA: Color = Color("#FFC832")
const TEXTO_AYUDA: String = "X: cerrar"
const TEXTO_AYUDA_VOLAR: String = "Z: volar   X: cancelar"
const TEXTO_AQUI: String = "Estás aquí"
const TEXTO_SIN_VISITAR: String = "Sin visitar"
const TEXTO_NO_VISITADO: String = "Solo puedes volar a lugares que ya visitaste."
const TEXTO_SIN_ATERRIZAJE: String = "Ahí no hay dónde aterrizar."
const NOMBRES_TIPO: PackedStringArray = ["Pueblo", "Ruta", "Santuario"]
const COLOR_CAMINO: Color = Color("#F2DFA6")
const COLOR_CAMINO_AGUA: Color = Color("#8FD6FF")
const COLOR_CAMINO_VUELO: Color = Color("#FFFFFF")
const COLOR_BORDE: Color = Color("#2A1D14")
const COLOR_PUEBLO: Color = Color("#E0453A")
const COLOR_RUTA: Color = Color("#F4C43C")
const COLOR_SANTUARIO: Color = Color("#B57CFF")
const COLOR_APAGADO: Color = Color("#8E8478")
const COLOR_JUGADOR: Color = Color("#3FA9F5")
const COLOR_META: Color = Color("#FFE45C")
const COLOR_CURSOR: Color = Color("#FFFFFF")

## Para las pruebas.
var lugares: Array[StringName] = []
var cursor: StringName = &""
var aqui: StringName = &""
var meta: StringName = &""
var modo_volar: bool = false
var _abierta: bool = false
var _cuadro_apertura: int = 0
var _tiempo: float = 0.0
var _dibujo: TextureRect
var _trazos: Control
var _caja: Panel
var _titulo: Label
var _tipo: Label
var _texto: Label
var _franja: Panel
var _objetivo: Label
var _ayuda: Label
var _leyenda: Array[Label] = []


var _tiempo_objetivo: float = 0.0


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(240, 160)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_construir()


func _construir() -> void:
	var fondo: ColorRect = ColorRect.new()
	fondo.color = Color("#1E4F8F")
	fondo.size = size
	add_child(fondo)
	_dibujo = TextureRect.new()
	_dibujo.texture = TexturaHD.cargar(RUTA_DIBUJO)
	_dibujo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dibujo.stretch_mode = TextureRect.STRETCH_SCALE
	_dibujo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_dibujo.position = ORIGEN
	_dibujo.size = size * ESCALA
	add_child(_dibujo)
	_construir_leyenda()
	_trazos = Control.new()
	_trazos.size = size
	_trazos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trazos.draw.connect(_dibujar)
	add_child(_trazos)

	_franja = Panel.new()
	_franja.theme_type_variation = &"Tablon"
	_franja.size = Vector2(240, ALTO_FRANJA)
	add_child(_franja)
	var ventana: Control = Control.new()
	ventana.position = Vector2(16, 1)
	ventana.size = Vector2(ANCHO_OBJETIVO, 11)
	ventana.clip_contents = true
	ventana.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_franja.add_child(ventana)
	_objetivo = _etiqueta(ventana, "", Vector2.ZERO, true)
	_objetivo.theme_type_variation = &"TextoTabla"
	# La estrella de la meta, también en la franja: se lee qué marca.
	var estrella: Control = Control.new()
	estrella.position = Vector2(8, 6.5)
	estrella.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estrella.draw.connect(func() -> void: _estrella(estrella, Vector2.ZERO, 4.5, COLOR_META))
	_franja.add_child(estrella)

	_caja = Panel.new()
	_caja.size = Vector2(240, ALTO_CAJA)
	_caja.position = Vector2(0, 160.0 - ALTO_CAJA)
	add_child(_caja)
	_titulo = _etiqueta(_caja, "", Vector2(7, 1), false)
	_tipo = _etiqueta(_caja, "", Vector2(7, 13), true)
	_tipo.modulate.a = 0.7
	_texto = _etiqueta(_caja, "", Vector2(7, 21), true)
	_texto.size = Vector2(226, 20)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ayuda = _etiqueta(_caja, "", Vector2(7, 3), true)
	_ayuda.size = Vector2(226, 10)
	_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ayuda.modulate.a = 0.55


## La meta que no cabe en la franja corre despacio hacia la izquierda, espera al final y vuelve a empezar.
func _correr_objetivo(delta: float) -> void:
	var sobra: float = maxf(0.0, ceilf(LetraChica.ancho(_objetivo.text)) - ANCHO_OBJETIVO + 2.0)
	_tiempo_objetivo = fmod(_tiempo_objetivo + delta, sobra / VELOCIDAD_OBJETIVO + 2.0 * PAUSA_OBJETIVO)
	_objetivo.position.x = -roundf(clampf((_tiempo_objetivo - PAUSA_OBJETIVO) * VELOCIDAD_OBJETIVO, 0.0, sobra))


## La leyenda, a la derecha del dibujo: una muestra de cada marca y qué es.
func _construir_leyenda() -> void:
	var panel: Panel = Panel.new()
	panel.position = Vector2(X_LEYENDA, ALTO_FRANJA)
	panel.size = Vector2(240.0 - X_LEYENDA, 160.0 - ALTO_FRANJA - ALTO_CAJA)
	add_child(panel)
	var muestras: Control = Control.new()
	muestras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	muestras.draw.connect(_dibujar_leyenda.bind(muestras))
	panel.add_child(muestras)
	for i: int in LEYENDA.size():
		_leyenda.append(_etiqueta(panel, LEYENDA[i], Vector2(19, _fila_leyenda(i) - 6), true))


static func _fila_leyenda(i: int) -> float:
	return 11.0 + i * 13.5


func _dibujar_leyenda(lienzo: Control) -> void:
	var x: float = 10.0
	_cuadro_en(lienzo, Vector2(x, _fila_leyenda(0)), 2.0, COLOR_PUEBLO)
	_cuadro_en(lienzo, Vector2(x, _fila_leyenda(1)), 1.0, COLOR_RUTA)
	_rombo_en(lienzo, Vector2(x, _fila_leyenda(2)), COLOR_SANTUARIO)
	_cuadro_en(lienzo, Vector2(x, _fila_leyenda(3)), 2.0, COLOR_APAGADO)
	_flecha_en(lienzo, Vector2(x + 0.5, _fila_leyenda(4) + 3.0))
	_estrella(lienzo, Vector2(x + 0.5, _fila_leyenda(5) + 0.5), 4.0, COLOR_META)
	if _hay_corona():
		_corona(lienzo, Vector2(x + 0.5, _fila_leyenda(6) + 0.5), COLOR_CORONA)


## Si alguna corona se ve en el Mapa (entonces sale también en la leyenda).
func _hay_corona() -> bool:
	return lugares.any(func(id: StringName) -> bool: return MapaMundo.con_corona(id))


## Abre el Mapa para mirarlo; vuelve al cerrarlo.
func abrir() -> void:
	modo_volar = false
	await _abrir()


## Abre el Mapa para volar: el lugar visitado que se elige, o &"" si se cancela.
func elegir_destino() -> StringName:
	modo_volar = true
	return await _abrir()


func _abrir() -> StringName:
	lugares = MapaMundo.visibles()
	aqui = MapaMundo.lugar_de_escena(EstadoJuego.escena_actual)
	var objetivo: Array = MapaMundo.objetivo()
	meta = objetivo[1]
	_objetivo.text = objetivo[0]
	_tiempo_objetivo = 0.0
	cursor = aqui if aqui in lugares else lugares[0]
	var textos: PackedStringArray = LEYENDA_VOLAR if modo_volar else LEYENDA
	for i: int in _leyenda.size():
		_leyenda[i].text = textos[i] if i < 6 or _hay_corona() else ""
	_cuadro_apertura = Engine.get_process_frames()
	_abierta = true
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)
	Sonido.efecto(&"menu")
	_mostrar()
	return await cerrada


func esta_abierta() -> bool:
	return _abierta


func _process(delta: float) -> void:
	_tiempo += delta
	_correr_objetivo(delta)
	_trazos.queue_redraw()
	if not _abierta or Engine.get_process_frames() <= _cuadro_apertura:
		return
	for accion: StringName in [&"mover_arriba", &"mover_abajo", &"mover_izquierda", &"mover_derecha"]:
		if Input.is_action_just_pressed(accion):
			mover(_direccion(accion))
			return
	if Input.is_action_just_pressed(&"aceptar") and modo_volar:
		if puede_volar_a(cursor):
			Sonido.efecto(&"aceptar")
			_cerrar(cursor)
		else:
			Sonido.efecto(&"cancelar")
			_texto.text = TEXTO_NO_VISITADO if not EstadoJuego.lugar_visitado(cursor) else TEXTO_SIN_ATERRIZAJE
	elif Input.is_action_just_pressed(&"cancelar") or Input.is_action_just_pressed(&"menu"):
		Sonido.efecto(&"cancelar")
		_cerrar(&"")


static func _direccion(accion: StringName) -> Vector2:
	return {&"mover_arriba": Vector2.UP, &"mover_abajo": Vector2.DOWN, &"mover_izquierda": Vector2.LEFT,
		&"mover_derecha": Vector2.RIGHT}[accion]


## Lleva el cursor al lugar más cercano en esa dirección (lo de enfrente pesa más que lo de los lados).
func mover(direccion: Vector2) -> bool:
	var desde: Vector2 = Vector2(MapaMundo.LUGARES[cursor]["pos"])
	var mejor: StringName = &""
	var mejor_coste: float = INF
	for id: StringName in lugares:
		if id == cursor:
			continue
		var d: Vector2 = Vector2(MapaMundo.LUGARES[id]["pos"]) - desde
		var adelante: float = d.dot(direccion)
		if adelante <= 0.0:
			continue
		var lado: float = absf(d.cross(direccion))
		if lado > adelante * 2.0:
			continue
		var coste: float = adelante + lado * 2.5
		if coste < mejor_coste:
			mejor_coste = coste
			mejor = id
	if mejor == &"":
		return false
	cursor = mejor
	Sonido.efecto(&"cursor")
	_mostrar()
	return true


## Volando se llega al punto de llegada de cualquier lugar ya visitado que tenga dónde aterrizar.
static func puede_volar_a(id: StringName) -> bool:
	return (EstadoJuego.lugar_visitado(id) or MapaMundo.abierto_por_aire(id)) and MapaMundo.se_puede_aterrizar(id)


func _cerrar(lugar: StringName) -> void:
	_abierta = false
	cerrada.emit(lugar)


func _mostrar() -> void:
	var datos: Dictionary = MapaMundo.LUGARES[cursor]
	var visitado: bool = EstadoJuego.lugar_visitado(cursor)
	_titulo.text = datos["nombre"]
	var estado: String = TEXTO_AQUI if cursor == aqui else ("" if visitado else TEXTO_SIN_VISITAR)
	_tipo.text = "%s · %s%s" % [NOMBRES_TIPO[datos["tipo"]], datos["region"], (" · " + estado) if estado != "" else ""]
	_texto.text = datos["texto"]
	_ayuda.text = Movil.ayuda(TEXTO_AYUDA_VOLAR if modo_volar else TEXTO_AYUDA)


## Dónde se dibuja un lugar del mapa (sus `pos` son del dibujo de 240×160), ya reducido.
static func en_pantalla(id: StringName) -> Vector2:
	return (ORIGEN + Vector2(MapaMundo.LUGARES[id]["pos"]) * ESCALA).floor() + Vector2(0.5, 0.5)


func _dibujar() -> void:
	for camino: Array in MapaMundo.CAMINOS:
		if not (camino[0] in lugares and camino[1] in lugares):
			continue
		var a: Vector2 = en_pantalla(camino[0])
		var b: Vector2 = en_pantalla(camino[1])
		var clase: String = camino[2] if camino.size() > 2 else ""
		if clase == "":
			_trazos.draw_line(a, b, COLOR_BORDE, 2.0)
			_trazos.draw_line(a, b, COLOR_CAMINO, 1.0)
		else:
			_trazos.draw_dashed_line(a, b, COLOR_CAMINO_AGUA if clase == "agua" else COLOR_CAMINO_VUELO, 1.0, 2.0)
	for id: StringName in lugares:
		_dibujar_lugar(id)
	_dibujar_marcas()


func _dibujar_lugar(id: StringName) -> void:
	var datos: Dictionary = MapaMundo.LUGARES[id]
	var p: Vector2 = en_pantalla(id) - Vector2(0.5, 0.5)
	# Al volar, lo que no se puede elegir se ve apagado.
	var visitado: bool = puede_volar_a(id) if modo_volar else EstadoJuego.lugar_visitado(id)
	match datos["tipo"]:
		MapaMundo.Tipo.PUEBLO:
			_cuadro_en(_trazos, p, 2.0, COLOR_PUEBLO if visitado else COLOR_APAGADO)
		MapaMundo.Tipo.RUTA:
			_cuadro_en(_trazos, p, 1.0, COLOR_RUTA if visitado else COLOR_APAGADO)
		_:
			_rombo_en(_trazos, p, COLOR_SANTUARIO if visitado else COLOR_APAGADO)


## Un cuadro de lado 2·r+1 con borde oscuro y un brillo arriba a la izquierda.
static func _cuadro_en(lienzo: CanvasItem, p: Vector2, r: float, color: Color) -> void:
	lienzo.draw_rect(Rect2(p - Vector2(r + 1, r + 1), Vector2(r * 2 + 3, r * 2 + 3)), COLOR_BORDE)
	lienzo.draw_rect(Rect2(p - Vector2(r, r), Vector2(r * 2 + 1, r * 2 + 1)), color)
	lienzo.draw_rect(Rect2(p - Vector2(r, r), Vector2(r * 2, 1)), color.lightened(0.45))


static func _rombo_en(lienzo: CanvasItem, p: Vector2, color: Color) -> void:
	var rombo: PackedVector2Array = [p + Vector2(0.5, -2.5), p + Vector2(3.5, 0.5), p + Vector2(0.5, 3.5), p + Vector2(-2.5, 0.5)]
	lienzo.draw_colored_polygon(rombo, COLOR_BORDE)
	var dentro: PackedVector2Array = [p + Vector2(0.5, -1.2), p + Vector2(2.2, 0.5), p + Vector2(0.5, 2.2), p + Vector2(-1.2, 0.5)]
	lienzo.draw_colored_polygon(dentro, color)


## La flecha del jugador con la punta en `punta`.
static func _flecha_en(lienzo: CanvasItem, punta: Vector2) -> void:
	var flecha: PackedVector2Array = [punta, punta + Vector2(-3, -4), punta + Vector2(3, -4)]
	var borde: PackedVector2Array = [punta + Vector2(0, 1.5), punta + Vector2(-4.5, -5), punta + Vector2(4.5, -5)]
	lienzo.draw_colored_polygon(borde, COLOR_BORDE)
	lienzo.draw_colored_polygon(flecha, COLOR_JUGADOR)


func _dibujar_marcas() -> void:
	# El camino a un legendario: una corona dorada que flota, arriba a la izquierda del lugar.
	for id: StringName in lugares:
		if MapaMundo.con_corona(id):
			var bote: float = roundf(sin(_tiempo * 3.0) * 1.0)
			_corona(_trazos, en_pantalla(id) + Vector2(-6, -5 + bote), COLOR_CORONA)
	# La meta: una estrella que late.
	if meta in lugares:
		var p: Vector2 = en_pantalla(meta)
		var radio: float = 3.5 + sin(_tiempo * 5.0) * 0.8
		# Arriba a la derecha del lugar, para no chocar con la flecha del jugador.
		_estrella(_trazos, p + Vector2(5, -5), radio, COLOR_META)
	# El jugador: una flecha azul que bota encima de su lugar.
	if aqui in lugares:
		var p: Vector2 = en_pantalla(aqui)
		var bote: float = roundf(absf(sin(_tiempo * 4.0)) * -2.0)
		_flecha_en(_trazos, p + Vector2(0, -4 + bote))
	# El cursor: cuatro esquinas blancas que parpadean.
	if cursor in lugares:
		var c: Vector2 = en_pantalla(cursor) - Vector2(0.5, 0.5)
		var r: float = 5.0 if MapaMundo.es_pueblo(cursor) else 4.0
		var color: Color = COLOR_CURSOR
		color.a = 0.65 + 0.35 * sin(_tiempo * 8.0)
		for esquina: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var punto: Vector2 = c + Vector2(0.5, 0.5) + esquina * r
			_trazos.draw_line(punto, punto - Vector2(esquina.x * 2, 0), COLOR_BORDE, 3.0)
			_trazos.draw_line(punto, punto - Vector2(0, esquina.y * 2), COLOR_BORDE, 3.0)
			_trazos.draw_line(punto, punto - Vector2(esquina.x * 2, 0), color, 1.0)
			_trazos.draw_line(punto, punto - Vector2(0, esquina.y * 2), color, 1.0)


## Una corona de tres puntas con borde oscuro y una gema roja.
static func _corona(lienzo: CanvasItem, centro: Vector2, color: Color) -> void:
	var c: Vector2 = centro
	var forma: PackedVector2Array = [c + Vector2(-3.5, 2.5), c + Vector2(-3.5, -2.5), c + Vector2(-1.5, -0.5), c + Vector2(0, -3.5),
		c + Vector2(1.5, -0.5), c + Vector2(3.5, -2.5), c + Vector2(3.5, 2.5)]
	var borde: PackedVector2Array = [c + Vector2(-4.7, 3.7), c + Vector2(-4.7, -4.6), c + Vector2(-1.6, -1.9), c + Vector2(0, -5.2),
		c + Vector2(1.6, -1.9), c + Vector2(4.7, -4.6), c + Vector2(4.7, 3.7)]
	lienzo.draw_colored_polygon(borde, COLOR_BORDE)
	lienzo.draw_colored_polygon(forma, color)
	lienzo.draw_rect(Rect2(c + Vector2(-3.5, 1.5), Vector2(7, 1)), color.darkened(0.3))
	lienzo.draw_rect(Rect2(c + Vector2(-0.5, 0), Vector2(1, 1)), Color("#E0453A"))


static func _estrella(lienzo: CanvasItem, centro: Vector2, radio: float, color: Color) -> void:
	var puntos: PackedVector2Array = []
	var dentro: PackedVector2Array = []
	for i: int in 10:
		var angulo: float = -PI / 2.0 + i * PI / 5.0
		var r: float = radio if i % 2 == 0 else radio * 0.45
		puntos.append(centro + Vector2(cos(angulo), sin(angulo)) * (r + 1.2))
		dentro.append(centro + Vector2(cos(angulo), sin(angulo)) * r)
	lienzo.draw_colored_polygon(puntos, COLOR_BORDE)
	lienzo.draw_colored_polygon(dentro, color)


func _etiqueta(padre: Node, texto: String, posicion: Vector2, chica: bool) -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if chica:
		LetraChica.aplicar(etiqueta)
	padre.add_child(etiqueta)
	return etiqueta
