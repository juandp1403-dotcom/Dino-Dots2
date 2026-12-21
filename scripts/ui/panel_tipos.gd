class_name PanelTipos
extends Panel
## Tabla de tipos de Dino-dots 2 (tipos.md 2, GDD 9.1), en dos vistas:
##   FICHA (la que se abre): a la izquierda los 11 tipos; a la derecha, la ficha del elegido, agrupada:
##     SUS ATAQUES   ×2 contra…, ×½ contra…, ×0 contra…
##     SI LE ATACAN  ×2 de…, ×½ de…, ×0 de…  (en verde lo que le conviene, en rojo lo que no)
##   TABLA (Z): la tabla completa, fila = tipo del ataque, columna = tipo del dino que lo recibe; el cursor
##     ilumina su fila y su columna, y el pergamino lo dice con palabras.
## El menú de pausa la abre con `explorar()`; el tutorial de Dino-dots 1 usa `resaltar(tipo)`.

enum Vista { FICHA, TABLA }

## En el orden de tipos.md. Normal solo ataca: ningún dino es de tipo Normal (no tiene columna).
const ATACAN: Array[String] = ["Normal", "Fuego", "Agua", "Planta", "Eléctrico", "Hielo", "Lucha", "Tierra",
		"Volador", "Dragón", "Hierro"]
const RECIBEN: Array[String] = ["Fuego", "Agua", "Planta", "Eléctrico", "Hielo", "Lucha", "Tierra", "Volador",
		"Dragón", "Hierro"]
const RUTA_ICONO: String = "res://assets/sprites/ui/golpe_%s.png"

# --- Ficha ---
const RECT_LISTA: Rect2 = Rect2(3, 3, 76, 154)
const RECT_FICHA: Rect2 = Rect2(81, 3, 156, 154)
const ALTO_FILA_LISTA: float = 12.0
## Dentro de la ficha: margen, alto de cada renglón de chapas y dónde empiezan las chapas.
const MARGEN_FICHA: float = 6.0
const ALTO_RENGLON: float = 12.0
const X_CHAPAS: float = 27.0
const TEXTO_SIN_DINOS: String = "Ningún dino es Normal."
const TEXTO_NADIE: String = "—"
const COLOR_BIEN: Color = Color("#3F8F35")
const COLOR_MAL: Color = Color("#B4402F")
const COLOR_NULO: Color = Color("#1E1612")

# --- Tabla completa ---
const RECT_TABLA: Rect2 = Rect2(3, 3, 234, 132)
const RECT_PERGAMINO: Rect2 = Rect2(3, 137, 234, 21)
const ORIGEN: Vector2 = Vector2(5, 19)
const ANCHO_NOMBRE: float = 61.0
const CASILLA: Vector2 = Vector2(16, 10)
const ALTO_CABECERA: float = 13.0

const COLOR_ROCA: Color = Color("#352A22")
const COLOR_CLARO: Color = Color("#F4E6C4")
const COLOR_SOMBRA: Color = Color("#2B1A0E")
const COLOR_FILA_PAR: Color = Color(0.0, 0.0, 0.0, 0.10)
const COLOR_CRUZ: Color = Color(1.0, 0.92, 0.62, 0.22)
const COLOR_CURSOR: Color = Color("#FFE9A0")
const COLOR_APAGADO: Color = Color(1, 1, 1, 0.3)
## Por encima de esta luminancia, el nombre del tipo va en letra oscura.
const UMBRAL_FONDO_CLARO: float = 0.55
## [fondo, texto, número, lo que dice] de cada multiplicador en la tabla completa.
const MARCAS: Dictionary = {
	2.0: [Color("#3F8F35"), Color("#F4FFE6"), "2", "¡pega durísimo!"],
	0.5: [Color("#B4402F"), Color("#FFEDE6"), "½", "pega pasito"],
	0.0: [Color("#1E1612"), Color("#E8D9B5"), "0", "no le hace nada"],
	1.0: [Color.TRANSPARENT, Color(0.17, 0.11, 0.07, 0.35), "·", "normal"],
}
const AYUDA_FICHA: String = "Z: tabla   X: cerrar"
const AYUDA_TABLA: String = "Z: ficha   X: cerrar"

var vista: Vista = Vista.FICHA
## El tipo elegido (en ATACAN): la ficha que se ve y la fila del cursor en la tabla.
var fila: int = 1
var columna: int = 0
## Tipo que explica el tutorial: se ve su ficha, sin cursor ni teclas.
var _resaltado: String = ""
var _cursor_visible: bool = true
var _iconos: Dictionary[String, Texture2D] = {}
var _vista_ficha: Control
var _vista_tabla: Control
var _lista: Control
var _ficha: Control
var _rejilla: Control
var _texto: Label
var _ayuda: Label
var _ayuda_ficha: Label
var _latido: float = 0.0


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(240, 160)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	for tipo: String in ATACAN:
		_iconos[tipo] = TexturaHD.cargar(RUTA_ICONO % _clave(tipo))
	var roca: ColorRect = ColorRect.new()
	roca.color = COLOR_ROCA
	roca.size = size
	roca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(roca)
	_construir_ficha()
	_construir_tabla()
	_actualizar()


func _construir_ficha() -> void:
	_vista_ficha = _capa()
	_lista = _lienzo(_tabla_de_madera(_vista_ficha, RECT_LISTA), _dibujar_lista)
	var derecha: Panel = _tabla_de_madera(_vista_ficha, RECT_FICHA)
	_ficha = _lienzo(derecha, _dibujar_ficha)
	_ayuda_ficha = Label.new()
	_ayuda_ficha.theme_type_variation = &"TextoTabla"
	_ayuda_ficha.text = AYUDA_FICHA
	_ayuda_ficha.position = Vector2(MARGEN_FICHA, RECT_FICHA.size.y - 17.0)
	_ayuda_ficha.size = Vector2(RECT_FICHA.size.x - 2.0 * MARGEN_FICHA, 13)
	_ayuda_ficha.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ayuda_ficha.modulate.a = 0.7
	derecha.add_child(_ayuda_ficha)


func _construir_tabla() -> void:
	_vista_tabla = _capa()
	_rejilla = _lienzo(_tabla_de_madera(_vista_tabla, RECT_TABLA), _dibujar_tabla)
	var pergamino: Panel = Panel.new()
	pergamino.position = RECT_PERGAMINO.position
	pergamino.size = RECT_PERGAMINO.size
	_vista_tabla.add_child(pergamino)
	_texto = Label.new()
	_texto.position = Vector2(6, 3)
	pergamino.add_child(_texto)
	_ayuda = Label.new()
	_ayuda.text = AYUDA_TABLA
	_ayuda.position = Vector2(6, 3)
	_ayuda.size = Vector2(RECT_PERGAMINO.size.x - 12.0, 13)
	_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ayuda.modulate.a = 0.6
	pergamino.add_child(_ayuda)


func _capa() -> Control:
	var capa: Control = Control.new()
	capa.size = size
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(capa)
	return capa


func _tabla_de_madera(padre: Control, rect: Rect2) -> Panel:
	var tabla: Panel = Panel.new()
	tabla.theme_type_variation = &"Tabla"
	tabla.position = rect.position
	tabla.size = rect.size
	padre.add_child(tabla)
	return tabla


func _lienzo(padre: Control, dibujar: Callable) -> Control:
	var lienzo: Control = Control.new()
	lienzo.size = padre.size
	lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	lienzo.draw.connect(dibujar.bind(lienzo))
	padre.add_child(lienzo)
	return lienzo


# ------------------------------------------------------------------ datos

## "Eléctrico" → "electrico" (el nombre del icono de su golpe).
static func _clave(tipo: String) -> String:
	return tipo.to_lower().replace("é", "e").replace("ó", "o")


static func multiplicador(ataque: String, recibe: String) -> float:
	return TablaTipos.efectividad(ataque, recibe)


## La ficha de un tipo: {"ataca": {2.0: [tipos], 0.5: […], 0.0: […]}, "recibe": {…}}, en el orden de tipos.md.
## "recibe" está vacío para Normal (ningún dino es de tipo Normal).
static func grupos(tipo: String) -> Dictionary:
	var ataca: Dictionary = {2.0: [], 0.5: [], 0.0: []}
	var recibe: Dictionary = {2.0: [], 0.5: [], 0.0: []}
	for otro: String in RECIBEN:
		var m: float = multiplicador(tipo, otro)
		if ataca.has(m):
			ataca[m].append(otro)
	if tipo in RECIBEN:
		for otro: String in ATACAN:
			var m: float = multiplicador(otro, tipo)
			if recibe.has(m):
				recibe[m].append(otro)
	return {"ataca": ataca, "recibe": recibe}


## Lo que dice el pergamino de una casilla: "FUEGO contra PLANTA: ¡muy eficaz! ×2".
static func frase(ataque: String, recibe: String) -> String:
	var m: float = multiplicador(ataque, recibe)
	var marca: Array = MARCAS[m]
	var cuanto: String = "" if m == 1.0 else " ×%s" % marca[2]
	return "%s contra %s: %s%s" % [ataque.to_upper(), recibe.to_upper(), marca[3], cuanto]


# ------------------------------------------------------------------ teclas

## Deja ver la tabla hasta que el jugador la cierra (cancelar). Las flechas eligen el tipo (o la casilla)
## y `aceptar` cambia entre la ficha y la tabla completa.
func explorar() -> void:
	_resaltado = ""
	_cursor_visible = true
	_actualizar()
	await get_tree().process_frame   # la pulsación que abrió la tabla no la cierra
	while is_inside_tree():
		await get_tree().process_frame
		var mover: Vector2i = Vector2i.ZERO
		if Input.is_action_just_pressed(&"mover_derecha"):
			mover.x = 1
		elif Input.is_action_just_pressed(&"mover_izquierda"):
			mover.x = -1
		elif Input.is_action_just_pressed(&"mover_abajo"):
			mover.y = 1
		elif Input.is_action_just_pressed(&"mover_arriba"):
			mover.y = -1
		elif Input.is_action_just_pressed(&"aceptar"):
			cambiar_vista()
			Sonido.efecto(&"cursor")
		elif Input.is_action_just_pressed(&"cancelar"):
			Sonido.efecto(&"cancelar")
			return
		if mover != Vector2i.ZERO and (vista == Vista.TABLA or mover.y != 0):
			mover_cursor(mover)
			Sonido.efecto(&"cursor")


func cambiar_vista() -> void:
	vista = Vista.TABLA if vista == Vista.FICHA else Vista.FICHA
	_actualizar()


## Mueve el cursor (da la vuelta en los bordes): en la ficha, de tipo en tipo; en la tabla, de casilla en casilla.
func mover_cursor(paso: Vector2i) -> void:
	columna = wrapi(columna + paso.x, 0, RECIBEN.size())
	fila = wrapi(fila + paso.y, 0, ATACAN.size())
	_latido = 0.0
	_actualizar()


## El tutorial explica un tipo: se ve su ficha, sin cursor ni teclas ("" = deja el que está).
func resaltar(tipo: String) -> void:
	_resaltado = tipo
	_cursor_visible = false
	vista = Vista.FICHA
	if tipo in ATACAN:
		fila = ATACAN.find(tipo)
	_actualizar()


func _actualizar() -> void:
	if _texto == null:
		return
	_vista_ficha.visible = vista == Vista.FICHA
	_vista_tabla.visible = vista == Vista.TABLA
	_ayuda_ficha.visible = _cursor_visible
	_texto.text = frase(ATACAN[fila], RECIBEN[columna])
	_ayuda.visible = _texto.get_minimum_size().x + _ayuda.get_minimum_size().x + 8.0 <= _ayuda.size.x
	for lienzo: Control in [_lista, _ficha, _rejilla]:
		lienzo.queue_redraw()


func _process(delta: float) -> void:
	if _cursor_visible:
		_latido = fmod(_latido + delta, 1.2)
		(_lista if vista == Vista.FICHA else _rejilla).queue_redraw()


func _brillo() -> float:
	return 0.65 + 0.35 * cos(_latido / 1.2 * TAU)


# ------------------------------------------------------------------ ficha

## Los 11 tipos, uno debajo de otro; el elegido sale un poco hacia la ficha, con su marco que late.
func _dibujar_lista(lienzo: Control) -> void:
	for f: int in ATACAN.size():
		var elegido: bool = f == fila
		var rect: Rect2 = Rect2(5.0 + (3.0 if elegido else 0.0), 5.0 + f * ALTO_FILA_LISTA, 64.0, ALTO_FILA_LISTA - 1.0)
		var alfa: float = 1.0 if elegido else 0.72
		_banda(lienzo, rect, CartaDino.color_de_tipo(ATACAN[f]), alfa)
		lienzo.draw_texture_rect(_iconos[ATACAN[f]], Rect2(rect.position + Vector2(1, 1), Vector2(9, 9)), false, Color(1, 1, 1, alfa))
		_texto_sobre(lienzo, rect.position + Vector2(12, 9), ATACAN[f], CartaDino.color_de_tipo(ATACAN[f]), alfa)
		if elegido:
			var marco: Rect2 = rect.grow(1.0)
			lienzo.draw_rect(marco, COLOR_SOMBRA, false, 1.0)
			lienzo.draw_rect(marco.grow(-1.0), COLOR_CURSOR * Color(1, 1, 1, _brillo() if _cursor_visible else 1.0), false, 1.0)


## La ficha del tipo elegido: su nombre grande y lo que pasa al atacar y al recibir, en renglones de chapas.
func _dibujar_ficha(lienzo: Control) -> void:
	var tipo: String = ATACAN[fila]
	var ancho: float = RECT_FICHA.size.x - 2.0 * MARGEN_FICHA
	var cabecera: Rect2 = Rect2(MARGEN_FICHA, 5, ancho, 15)
	_banda(lienzo, cabecera, CartaDino.color_de_tipo(tipo), 1.0)
	lienzo.draw_texture_rect(_iconos[tipo], Rect2(cabecera.position + Vector2(3, 3), Vector2(9, 9)), false)
	_texto_sobre(lienzo, cabecera.position + Vector2(16, 11), tipo.to_upper(), CartaDino.color_de_tipo(tipo), 1.0)
	var datos: Dictionary = grupos(tipo)
	var y: float = _seccion(lienzo, 25.0, "SUS ATAQUES", datos["ataca"], [COLOR_BIEN, COLOR_MAL, COLOR_NULO])
	if tipo in RECIBEN:
		_seccion(lienzo, y + 4.0, "SI LE ATACAN", datos["recibe"], [COLOR_MAL, COLOR_BIEN, COLOR_BIEN])
	else:
		_titulo_seccion(lienzo, y + 4.0, "SI LE ATACAN")
		_texto_con_sombra(lienzo, Vector2(MARGEN_FICHA, y + 4.0 + 21.0), TEXTO_SIN_DINOS, COLOR_CLARO, 0.75)


func _titulo_seccion(lienzo: Control, y: float, titulo: String) -> void:
	_texto_con_sombra(lienzo, Vector2(MARGEN_FICHA, y + 9.0), titulo, COLOR_CURSOR, 1.0)
	var ancho_titulo: float = _ancho_texto(titulo)
	lienzo.draw_rect(Rect2(MARGEN_FICHA + ancho_titulo + 4.0, y + 5.0, RECT_FICHA.size.x - 2.0 * MARGEN_FICHA - ancho_titulo - 4.0, 1), COLOR_CURSOR * Color(1, 1, 1, 0.4))


## Un apartado: su título y un renglón por multiplicador (×2, ×½, ×0; el ×0 solo si hay alguno), con
## la marca a la izquierda en el color que dice si le conviene. Devuelve dónde acaba.
func _seccion(lienzo: Control, y: float, titulo: String, grupo: Dictionary, colores: Array) -> float:
	_titulo_seccion(lienzo, y, titulo)
	y += 12.0
	var marcas: Array = [[2.0, "×2"], [0.5, "×½"], [0.0, "×0"]]
	for i: int in marcas.size():
		var tipos: Array = grupo[marcas[i][0]]
		if tipos.is_empty() and marcas[i][0] == 0.0:
			continue
		var marca: Rect2 = Rect2(MARGEN_FICHA, y, 18, ALTO_RENGLON - 2.0)
		_banda(lienzo, marca, colores[i], 1.0)
		_texto_centrado(lienzo, marca, marcas[i][1], COLOR_CLARO)
		var x: float = X_CHAPAS
		if tipos.is_empty():
			_texto_con_sombra(lienzo, Vector2(x, y + 8.0), TEXTO_NADIE, COLOR_CLARO, 0.6)
		for otro: String in tipos:
			var ancho_chapa: float = _ancho_texto(otro) + 5.0
			if x + ancho_chapa > RECT_FICHA.size.x - MARGEN_FICHA:
				x = X_CHAPAS
				y += ALTO_RENGLON
			var chapa: Rect2 = Rect2(x, y, ancho_chapa, ALTO_RENGLON - 2.0)
			_banda(lienzo, chapa, CartaDino.color_de_tipo(otro), 1.0)
			_texto_sobre(lienzo, chapa.position + Vector2(3, 8), otro, CartaDino.color_de_tipo(otro), 1.0)
			x += ancho_chapa + 2.0
		y += ALTO_RENGLON
	return y


# ------------------------------------------------------------------ tabla completa

func _dibujar_tabla(lienzo: Control) -> void:
	var x0: float = ORIGEN.x + ANCHO_NOMBRE
	var ancho: float = RECIBEN.size() * CASILLA.x
	var alto: float = ATACAN.size() * CASILLA.y
	# Rayas en las filas pares, para seguir la fila con la vista.
	for f: int in ATACAN.size():
		if f % 2 == 0:
			lienzo.draw_rect(Rect2(ORIGEN.x, ORIGEN.y + f * CASILLA.y, ANCHO_NOMBRE + ancho, CASILLA.y), COLOR_FILA_PAR)
	# La cruz del cursor: su fila y su columna, un poco más claras.
	lienzo.draw_rect(Rect2(ORIGEN.x, ORIGEN.y + fila * CASILLA.y, ANCHO_NOMBRE + ancho, CASILLA.y), COLOR_CRUZ)
	lienzo.draw_rect(Rect2(x0 + columna * CASILLA.x, ORIGEN.y - ALTO_CABECERA - 2.0, CASILLA.x, alto + ALTO_CABECERA + 2.0), COLOR_CRUZ)
	# La esquina: qué es cada eje.
	_texto_con_sombra(lienzo, Vector2(ORIGEN.x + 2.0, ORIGEN.y - 4.0), "ATACA ▼", COLOR_CLARO, 1.0)
	# Cabecera: el icono de cada tipo que recibe, sobre su color.
	for c: int in RECIBEN.size():
		var caja: Rect2 = Rect2(x0 + c * CASILLA.x + 1.0, ORIGEN.y - ALTO_CABECERA - 1.0, CASILLA.x - 2.0, ALTO_CABECERA - 1.0)
		_banda(lienzo, caja, CartaDino.color_de_tipo(RECIBEN[c]), 1.0)
		lienzo.draw_texture_rect(_iconos[RECIBEN[c]], Rect2(caja.position + ((caja.size - Vector2(9, 9)) / 2.0).round(), Vector2(9, 9)), false)
	# Filas: el tipo que ataca y lo que hace contra cada uno.
	for f: int in ATACAN.size():
		var tipo: String = ATACAN[f]
		var y: float = ORIGEN.y + f * CASILLA.y
		_banda(lienzo, Rect2(ORIGEN.x, y + 0.5, ANCHO_NOMBRE - 2.0, CASILLA.y - 1.0), CartaDino.color_de_tipo(tipo), 1.0)
		lienzo.draw_texture_rect(_iconos[tipo], Rect2(ORIGEN.x + 1.0, y + 0.5, 9, 9), false)
		_texto_sobre(lienzo, Vector2(ORIGEN.x + 12.0, y + 8.0), tipo, CartaDino.color_de_tipo(tipo), 1.0)
		for c: int in RECIBEN.size():
			var marca: Array = MARCAS[multiplicador(tipo, RECIBEN[c])]
			var celda: Rect2 = Rect2(x0 + c * CASILLA.x, y, CASILLA.x, CASILLA.y)
			if marca[0] != Color.TRANSPARENT:
				_banda(lienzo, Rect2(celda.position + Vector2(2, 1), Vector2(CASILLA.x - 4.0, CASILLA.y - 2.0)), marca[0], 1.0)
			_texto_centrado(lienzo, celda, marca[2], marca[1])
	# Las líneas que separan los nombres de las casillas y la cabecera.
	lienzo.draw_rect(Rect2(x0 - 1.0, ORIGEN.y - ALTO_CABECERA - 1.0, 1, alto + ALTO_CABECERA + 1.0), COLOR_SOMBRA * Color(1, 1, 1, 0.5))
	lienzo.draw_rect(Rect2(ORIGEN.x, ORIGEN.y - 1.0, ANCHO_NOMBRE + ancho, 1), COLOR_SOMBRA * Color(1, 1, 1, 0.5))
	# El cursor: un marco que late sobre la casilla.
	var celda_cursor: Rect2 = Rect2(x0 + columna * CASILLA.x, ORIGEN.y + fila * CASILLA.y, CASILLA.x, CASILLA.y).grow(1.0)
	lienzo.draw_rect(celda_cursor, COLOR_SOMBRA, false, 1.0)
	lienzo.draw_rect(celda_cursor.grow(-1.0), COLOR_CURSOR * Color(1, 1, 1, _brillo()), false, 1.0)


# ------------------------------------------------------------------ dibujo

func _fuente() -> Font:
	return get_theme_font(&"font", &"Label")


func _tamano() -> int:
	return get_theme_font_size(&"font_size", &"Label")


func _ancho_texto(texto: String) -> float:
	return _fuente().get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamano()).x


func _banda(lienzo: Control, rect: Rect2, color: Color, alfa: float) -> void:
	lienzo.draw_rect(rect, color.darkened(0.4) * Color(1, 1, 1, alfa))
	lienzo.draw_rect(rect.grow(-1.0), color * Color(1, 1, 1, alfa))


## Texto claro con sombra oscura; `donde` es la línea base.
func _texto_con_sombra(lienzo: Control, donde: Vector2, texto: String, color: Color, alfa: float) -> void:
	lienzo.draw_string(_fuente(), donde + Vector2(1, 1), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamano(), COLOR_SOMBRA * Color(1, 1, 1, alfa))
	lienzo.draw_string(_fuente(), donde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamano(), color * Color(1, 1, 1, alfa))


## El nombre de un tipo sobre su color: claro con sombra, o oscuro sin ella si el color es claro (Hielo,
## Eléctrico, Volador), para que se lea igual de bien.
func _texto_sobre(lienzo: Control, donde: Vector2, texto: String, fondo: Color, alfa: float) -> void:
	if fondo.get_luminance() > UMBRAL_FONDO_CLARO:
		lienzo.draw_string(_fuente(), donde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamano(), COLOR_SOMBRA * Color(1, 1, 1, alfa))
	else:
		_texto_con_sombra(lienzo, donde, texto, COLOR_CLARO, alfa)


## Centrado en `rect` (de 10 de alto), con la línea base 8 por debajo de su borde.
func _texto_centrado(lienzo: Control, rect: Rect2, texto: String, color: Color) -> void:
	var donde: Vector2 = Vector2(rect.position.x + roundf((rect.size.x - _ancho_texto(texto)) / 2.0), rect.position.y + 8.0)
	lienzo.draw_string(_fuente(), donde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamano(), color)
