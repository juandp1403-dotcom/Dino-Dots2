class_name ControlesTactiles
extends Control
## Controles en pantalla para Android, al estilo de un emulador de GBA: cruceta, A, B, L, R,
## MENU, SELECT y START, semitransparentes y encima del juego.
##   Cruceta  -> moverse          A -> aceptar        B / SELECT -> volver
##   MENU / START -> menú         L -> velocidad x2   R -> controles más o menos visibles
## Varios dedos a la vez; se puede deslizar el dedo por la cruceta o pasar de A a B sin
## levantarlo. Cada botón pulsa la acción del juego (Input.action_press), así que el código
## del juego no cambia: lee las mismas acciones que con el teclado o un mando.

signal visibilidad_cambiada

## Una pulsación más corta que esto se alarga, para que el juego la vea al menos un cuadro de física.
const MS_MINIMO_PULSADO: int = 70
const ID_RATON: int = 1000

const VIDRIO: Color = Color(1.0, 1.0, 1.0, 0.16)
const VIDRIO_PULSADO: Color = Color(1.0, 1.0, 1.0, 0.42)
const BORDE: Color = Color(1.0, 1.0, 1.0, 0.55)
const BRILLO: Color = Color(1.0, 1.0, 1.0, 0.22)
const SOMBRA: Color = Color(0.0, 0.0, 0.0, 0.22)
const TEXTO: Color = Color(1.0, 1.0, 1.0, 0.9)
const ACENTO: Color = Color(1.0, 0.62, 0.3, 0.55)
const FUENTE: Font = preload("res://assets/fuentes/dino_pixel.fnt")
const ALTO_FUENTE: int = 11
## Opacidad de todo el panel en modo normal y en modo discreto (botón R).
const OPACIDADES: Array[float] = [1.0, 0.4]

enum Zona { NADA, CRUCETA, BOTONES, BOTON_SUELTO }

## Botones con forma de pastilla: nombre -> [rect, texto, acción o &"" si es especial].
var _pastillas: Dictionary[StringName, Array] = {}
var _centro_cruceta: Vector2
var _radio_cruceta: float = 100.0
var _centro_a: Vector2
var _centro_b: Vector2
var _radio_boton: float = 40.0
var _escala_texto: int = 3

## Dedo -> [zona, posición actual, pastilla tocada (o &"")].
var _dedos: Dictionary[int, Array] = {}
## Acciones que tenemos pulsadas -> momento (ms) en que se pulsaron.
var _pulsadas: Dictionary[StringName, int] = {}
## Acciones soltadas antes de tiempo -> momento (ms) en que de verdad se sueltan.
var _por_soltar: Dictionary[StringName, int] = {}
## Pastillas que se ven pulsadas ahora.
var _pastillas_pulsadas: Dictionary[StringName, bool] = {}
var _veloz: bool = false
var _opacidad: int = 0
var _estilo: StyleBoxFlat
var _estilo_pulsado: StyleBoxFlat
var _estilo_activo: StyleBoxFlat
var _barra: StyleBoxFlat


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_estilo = _pastilla(VIDRIO)
	_estilo_pulsado = _pastilla(VIDRIO_PULSADO)
	_estilo_activo = _pastilla(ACENTO)
	# Al pulsar un botón de un mando los controles se esconden; al tocar la pantalla vuelven.
	# (No se mira si hay mandos conectados: algunos móviles anuncian sensores como mandos.)


func _pastilla(relleno: Color) -> StyleBoxFlat:
	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.bg_color = relleno
	estilo.border_color = BORDE
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(999)
	estilo.shadow_color = SOMBRA
	estilo.shadow_size = 4
	estilo.shadow_offset = Vector2(0, 3)
	estilo.anti_aliasing = true
	return estilo


## Una pantalla cuyo lado corto mide al menos esto (en pulgadas) es una tableta.
const PULGADAS_TABLETA: float = 3.4
## En pantallas grandes, los controles miden lo mismo que en un celular de este lado corto (pulgadas).
const PULGADAS_CONTROLES: float = 2.6


## Lado corto con el que se dimensionan los controles. En un celular es el de la pantalla; en una
## tableta se limita al de un celular, para que no salgan gigantes ni tapen el juego.
func _corto_controles(corto: float) -> float:
	var dpi: float = float(DisplayServer.screen_get_dpi())
	return corto if dpi <= 0.0 else minf(corto, dpi * PULGADAS_CONTROLES)


func es_tableta(seguro: Rect2) -> bool:
	var dpi: float = float(DisplayServer.screen_get_dpi())
	return dpi > 0.0 and minf(seguro.size.x, seguro.size.y) / dpi >= PULGADAS_TABLETA


## Ancho que necesita cada columna lateral para los controles sin tapar el juego (en horizontal).
## 0 en celulares: ahí el juego ocupa todo lo posible y los controles van en las franjas que sobren.
func ancho_columna(seguro: Rect2) -> float:
	if not visible or not es_tableta(seguro):
		return 0.0
	var corto: float = _corto_controles(minf(seguro.size.x, seguro.size.y))
	# Margen y media más la cruceta (radio 0.17): la cruceta apenas roza el borde del juego, como en un celular.
	return corto * (0.045 * 1.5 + 0.17 * 2.0)


## Coloca los controles. En horizontal van encima del juego, pegados a los bordes;
## en vertical, en el espacio que queda debajo del juego.
func acomodar(_tamano: Vector2, seguro: Rect2, juego: Rect2, vertical: bool) -> void:
	var zona: Rect2 = seguro
	var corto: float = _corto_controles(minf(seguro.size.x, seguro.size.y))
	if vertical:
		zona = Rect2(Vector2(seguro.position.x, juego.end.y), Vector2(seguro.size.x, seguro.end.y - juego.end.y))
		corto = minf(zona.size.x, zona.size.y * 1.1)
	var margen: float = corto * 0.045
	_radio_cruceta = corto * (0.2 if vertical else 0.17)
	_radio_boton = _radio_cruceta * 0.5
	var pastilla_grande: Vector2 = Vector2(corto * 0.27, corto * 0.1)
	var pastilla: Vector2 = Vector2(corto * 0.21, corto * 0.075)

	# Arriba: L y R (y MENU al centro, salvo que se mueva más abajo).
	var arriba: float = zona.position.y + margen * (1.0 if vertical else 0.6)
	_pastillas[&"L"] = [Rect2(Vector2(zona.position.x + margen, arriba), pastilla_grande), "L", &""]
	_pastillas[&"R"] = [Rect2(Vector2(zona.end.x - margen - pastilla_grande.x, arriba), pastilla_grande), "R", &""]
	_pastillas[&"MENU"] = [Rect2(Vector2(zona.get_center().x - pastilla.x / 2.0, arriba + (pastilla_grande.y - pastilla.y) / 2.0), pastilla), "MENU", &"menu"]

	# Abajo al centro: SELECT y START.
	var abajo: float = zona.end.y - margen - pastilla.y
	var hueco: float = pastilla.x * 0.15
	var x_select: float = zona.get_center().x - hueco - pastilla.x
	var x_start: float = zona.get_center().x + hueco
	var carril: float = juego.position.x - zona.position.x
	if not vertical and carril >= pastilla.x + margen * 2.0:
		# Si sobran franjas a los lados del juego, van ahí para no tapar los textos de abajo.
		x_select = zona.position.x + (carril - pastilla.x) / 2.0
		x_start = zona.end.x - carril + (carril - pastilla.x) / 2.0
		# MENU, en la franja derecha debajo de R: arriba al centro tapaba títulos y textos.
		_pastillas[&"MENU"][0] = Rect2(Vector2(x_start, arriba + pastilla_grande.y + margen * 2.0), pastilla)
	elif not vertical:
		# Sin franjas libres (pantallas casi 3:2), MENU taparía el juego; START hace lo mismo.
		_pastillas.erase(&"MENU")
	_pastillas[&"SELECT"] = [Rect2(Vector2(x_select, abajo), pastilla), "SELECT", &"cancelar"]
	_pastillas[&"START"] = [Rect2(Vector2(x_start, abajo), pastilla), "START", &"menu"]

	# Cruceta a la izquierda y A/B a la derecha, en la parte baja.
	var fila: float = zona.position.y + zona.size.y * (0.5 if vertical else 0.62)
	fila = minf(fila, abajo - _radio_cruceta * 0.3)
	_centro_cruceta = Vector2(zona.position.x + margen + _radio_cruceta * 1.12, fila)
	_centro_a = Vector2(zona.end.x - margen - _radio_boton * 1.15, fila - _radio_boton * 0.7)
	_centro_b = _centro_a + Vector2(-_radio_boton * 2.3, _radio_boton * 1.15)
	_escala_texto = maxi(1, roundi(pastilla.y * 0.45 / ALTO_FUENTE))

	_barra = StyleBoxFlat.new()
	_barra.bg_color = Color(1, 1, 1, 0.14)
	_barra.border_color = BORDE
	_barra.set_border_width_all(3)
	_barra.set_corner_radius_all(int(_radio_cruceta * 0.14))
	_barra.anti_aliasing = true
	queue_redraw()


# --- Entrada -----------------------------------------------------------------

func _input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		_mostrar_si_hace_falta()
		_tocar(evento.index, evento.position, evento.pressed)
	elif evento is InputEventScreenDrag:
		_arrastrar(evento.index, evento.position)
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		# Para probar en el PC con el ratón.
		_tocar(ID_RATON, evento.position, evento.pressed)
	elif evento is InputEventMouseMotion and _dedos.has(ID_RATON):
		_arrastrar(ID_RATON, evento.position)
	elif evento is InputEventJoypadButton and evento.pressed and visible:
		visible = false
		soltar_todo()
		visibilidad_cambiada.emit()


func _tocar(dedo: int, posicion: Vector2, pulsado: bool) -> void:
	if not visible:
		return
	if pulsado:
		var tocada: StringName = _pastilla_en(posicion)
		var zona: Zona = Zona.NADA
		if tocada != &"":
			zona = Zona.BOTON_SUELTO
			_al_pulsar_pastilla(tocada)
		elif posicion.distance_to(_centro_cruceta) <= _radio_cruceta * 1.35:
			zona = Zona.CRUCETA
		elif posicion.distance_to(_centro_a) <= _radio_boton * 1.7 or posicion.distance_to(_centro_b) <= _radio_boton * 1.7:
			zona = Zona.BOTONES
		_dedos[dedo] = [zona, posicion, tocada]
	else:
		_dedos.erase(dedo)
	_actualizar()


func _arrastrar(dedo: int, posicion: Vector2) -> void:
	if _dedos.has(dedo):
		_dedos[dedo][1] = posicion
		_actualizar()


func _pastilla_en(p: Vector2) -> StringName:
	for nombre: StringName in _pastillas:
		var rect: Rect2 = _pastillas[nombre][0]
		if rect.grow(rect.size.y * 0.4).has_point(p):
			return nombre
	return &""


## L y R no son acciones del juego: cambian la velocidad y la visibilidad de los controles.
func _al_pulsar_pastilla(nombre: StringName) -> void:
	match nombre:
		&"L":
			_veloz = not _veloz
			Engine.time_scale = 2.0 if _veloz else 1.0
			_vibrar()
		&"R":
			_opacidad = (_opacidad + 1) % OPACIDADES.size()
			modulate.a = OPACIDADES[_opacidad]
			_vibrar()


## Recalcula qué acciones están pulsadas a partir de todos los dedos.
func _actualizar() -> void:
	var quiere: Dictionary[StringName, bool] = {}
	_pastillas_pulsadas.clear()
	for dedo: int in _dedos:
		var zona: Zona = _dedos[dedo][0]
		var p: Vector2 = _dedos[dedo][1]
		match zona:
			Zona.CRUCETA:
				for accion: StringName in _direcciones(p - _centro_cruceta):
					quiere[accion] = true
			Zona.BOTONES:
				var da: float = p.distance_to(_centro_a)
				var db: float = p.distance_to(_centro_b)
				if minf(da, db) <= _radio_boton * 2.0:
					quiere[&"aceptar" if da <= db else &"cancelar"] = true
			Zona.BOTON_SUELTO:
				var nombre: StringName = _dedos[dedo][2]
				if not _pastillas.has(nombre):
					continue
				var rect: Rect2 = _pastillas[nombre][0]
				if rect.grow(rect.size.y).has_point(p):
					_pastillas_pulsadas[nombre] = true
					var accion: StringName = _pastillas[nombre][2]
					if accion != &"":
						quiere[accion] = true
	var ahora: int = Time.get_ticks_msec()
	for accion: StringName in quiere:
		if _por_soltar.has(accion):
			_por_soltar.erase(accion)
		elif not _pulsadas.has(accion):
			_pulsadas[accion] = ahora
			Input.action_press(accion)
			_vibrar()
	for accion: StringName in _pulsadas.keys():
		if not quiere.has(accion) and not _por_soltar.has(accion):
			var desde: int = _pulsadas[accion]
			if ahora - desde < MS_MINIMO_PULSADO:
				_por_soltar[accion] = desde + MS_MINIMO_PULSADO
			else:
				_soltar(accion)
	queue_redraw()


## Ocho sectores: las diagonales pulsan dos direcciones. En el centro, nada.
func _direcciones(v: Vector2) -> Array[StringName]:
	var lista: Array[StringName] = []
	if v.length() < _radio_cruceta * 0.18:
		return lista
	var sector: int = posmod(roundi(rad_to_deg(v.angle()) / 45.0), 8)   # 0 = derecha, 2 = abajo
	match sector:
		0: lista = [&"mover_derecha"]
		1: lista = [&"mover_derecha", &"mover_abajo"]
		2: lista = [&"mover_abajo"]
		3: lista = [&"mover_abajo", &"mover_izquierda"]
		4: lista = [&"mover_izquierda"]
		5: lista = [&"mover_izquierda", &"mover_arriba"]
		6: lista = [&"mover_arriba"]
		7: lista = [&"mover_arriba", &"mover_derecha"]
	return lista


func _process(_delta: float) -> void:
	if _por_soltar.is_empty():
		return
	var ahora: int = Time.get_ticks_msec()
	for accion: StringName in _por_soltar.keys():
		if ahora >= _por_soltar[accion]:
			_por_soltar.erase(accion)
			_soltar(accion)
			queue_redraw()


func _soltar(accion: StringName) -> void:
	_pulsadas.erase(accion)
	Input.action_release(accion)


## Una pulsación corta desde fuera (el botón "atrás" de Android).
func pulsar_breve(accion: StringName) -> void:
	if _pulsadas.has(accion):
		return
	_pulsadas[accion] = Time.get_ticks_msec()
	Input.action_press(accion)
	_por_soltar[accion] = Time.get_ticks_msec() + MS_MINIMO_PULSADO


func soltar_todo() -> void:
	_dedos.clear()
	_por_soltar.clear()
	_pastillas_pulsadas.clear()
	for accion: StringName in _pulsadas.keys():
		_soltar(accion)
	queue_redraw()


func _vibrar() -> void:
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(12)


func _mostrar_si_hace_falta() -> void:
	if not visible:
		visible = true
		visibilidad_cambiada.emit()


# --- Dibujo ------------------------------------------------------------------

func _draw() -> void:
	if _barra == null:
		return
	_dibujar_cruceta()
	_dibujar_boton(_centro_b, "B", _pulsadas.has(&"cancelar") and not _pastillas_pulsadas.has(&"SELECT"))
	_dibujar_boton(_centro_a, "A", _pulsadas.has(&"aceptar"))
	for nombre: StringName in _pastillas:
		var datos: Array = _pastillas[nombre]
		var activa: bool = (nombre == &"L" and _veloz) or (nombre == &"R" and _opacidad > 0)
		var texto: String = datos[1]
		if nombre == &"L" and _veloz:
			texto = "L x2"
		var estilo: StyleBoxFlat = _estilo_pulsado if _pastillas_pulsadas.has(nombre) else (_estilo_activo if activa else _estilo)
		draw_style_box(estilo, datos[0])
		var escala: int = _escala_texto + (1 if nombre == &"L" or nombre == &"R" else 0)
		_texto((datos[0] as Rect2).get_center(), texto, escala)


func _circulo_vidrio(centro: Vector2, radio: float, pulsado: bool) -> void:
	draw_circle(centro + Vector2(0, radio * 0.06), radio, SOMBRA)
	draw_circle(centro, radio, VIDRIO_PULSADO if pulsado else VIDRIO)
	# Reflejo en la mitad de arriba.
	draw_arc(centro, radio * 0.86, deg_to_rad(200), deg_to_rad(340), 32, BRILLO, radio * 0.08, true)
	draw_arc(centro, radio, 0.0, TAU, 64, BORDE, 3.0, true)


func _dibujar_cruceta() -> void:
	var c: Vector2 = _centro_cruceta
	_circulo_vidrio(c, _radio_cruceta * 1.12, false)
	var largo: float = _radio_cruceta * 0.92
	var ancho: float = _radio_cruceta * 0.62
	var brazos: Array = [
		[&"mover_arriba", Vector2(0, -1)],
		[&"mover_abajo", Vector2(0, 1)],
		[&"mover_izquierda", Vector2(-1, 0)],
		[&"mover_derecha", Vector2(1, 0)],
	]
	# La cruz: dos barras redondeadas de vidrio.
	draw_style_box(_barra, Rect2(c - Vector2(largo, ancho / 2.0), Vector2(largo * 2.0, ancho)))
	draw_style_box(_barra, Rect2(c - Vector2(ancho / 2.0, largo), Vector2(ancho, largo * 2.0)))
	# Tapa el cruce de los bordes para que se vea una sola pieza.
	draw_rect(Rect2(c - Vector2(ancho, ancho) * 0.5 + Vector2(3, 3), Vector2(ancho, ancho) - Vector2(6, 6)), Color(1, 1, 1, 0.14))
	for brazo: Array in brazos:
		var dir: Vector2 = brazo[1]
		if _pulsadas.has(brazo[0]):
			var centro_brazo: Vector2 = c + dir * (largo + ancho * 0.5) / 2.0
			var tam: Vector2 = Vector2(largo - ancho * 0.5, ancho) if dir.y == 0 else Vector2(ancho, largo - ancho * 0.5)
			draw_rect(Rect2(centro_brazo - tam / 2.0, tam).grow(-4), Color(1, 1, 1, 0.3))
		var punta: Vector2 = c + dir * largo * 0.82
		var base: Vector2 = c + dir * largo * 0.48
		var lado: Vector2 = Vector2(-dir.y, dir.x) * ancho * 0.3
		draw_colored_polygon(PackedVector2Array([punta, base + lado, base - lado]), Color(1, 1, 1, 0.6))
	draw_arc(c, ancho * 0.3, 0.0, TAU, 32, Color(1, 1, 1, 0.45), 3.0, true)


func _dibujar_boton(centro: Vector2, letra: String, pulsado: bool) -> void:
	_circulo_vidrio(centro, _radio_boton, pulsado)
	_texto(centro, letra, _escala_texto + 2)


## Texto centrado con la fuente pixelada del juego, a escala entera para que se vea nítido.
func _texto(centro: Vector2, texto: String, escala: int) -> void:
	var tam_fuente: int = ALTO_FUENTE * escala
	var medida: Vector2 = FUENTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_fuente)
	var ascenso: float = FUENTE.get_ascent(tam_fuente)
	var origen: Vector2 = (centro - Vector2(medida.x / 2.0, medida.y / 2.0 - ascenso)).round()
	draw_string(FUENTE, origen + Vector2(0, escala), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_fuente, Color(0, 0, 0, 0.3))
	draw_string(FUENTE, origen, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_fuente, TEXTO)
