class_name PantallaCorral
extends CanvasLayer
## El corral de Rufina (objetos.md, Redes), como el PC de Pokémon: 5 corrales, uno por región, con el
## paisaje de la región de fondo y 15 espacios cada uno (75 en total); los dinos se ven en pequeño.
## A la izquierda, el equipo; arriba, el nombre del corral (izquierda/derecha cambian de corral);
## abajo, el pergamino con el dino señalado. Z toma un dino y lo suelta en otro sitio: si allí hay
## otro, se cambian. X lo devuelve a su sitio o cierra el corral.
## Uso:  var corral: PantallaCorral = PantallaCorral.new(); add_child(corral)
##       await corral.abrir(); corral.queue_free()

signal cerrado

enum Zona { EQUIPO, CABECERA, CORRAL }

const REGIONES: PackedStringArray = ["tundra", "bosque", "rios", "desierto", "volcan"]
const NOMBRES_CORRAL: PackedStringArray = [
	"CORRAL DE LA TUNDRA", "CORRAL DEL BOSQUE", "CORRAL DE LOS RÍOS", "CORRAL DEL DESIERTO", "CORRAL DEL VOLCÁN",
]
## Fondos hechos con tests/herramientas/corrales_dd2.py.
const RUTA_FONDO: String = "res://assets/sprites/ui/corral_%s.png"
const COLUMNAS: int = 5
const FILAS: int = 3
const RECT_EQUIPO: Rect2 = Rect2(3, 3, 58, 122)
const RECT_CABECERA: Rect2 = Rect2(64, 3, 174, 15)
const RECT_MARCO: Rect2 = Rect2(64, 19, 174, 106)
## Lo que se ve del corral (el fondo mide esto) y la rejilla de 5×3 espacios dentro.
const RECT_VISTA: Rect2 = Rect2(66, 21, 170, 102)
const ORIGEN_REJILLA: Vector2 = Vector2(3, 2)
const CELDA: Vector2 = Vector2(33, 33)
const CAJA_DINO: Vector2 = Vector2(28, 26)
const ORIGEN_EQUIPO: Vector2 = Vector2(3, 16)
const FILA_EQUIPO: Vector2 = Vector2(52, 17)
const CAJA_DINO_EQUIPO: Vector2 = Vector2(18, 15)
const RECT_INFO: Rect2 = Rect2(0, 127, 240, 33)
const COLOR_ROCA: Color = Color("#352A22")
const COLOR_ESPACIO: Color = Color(0.1, 0.07, 0.04, 0.22)
const COLOR_ESPACIO_BORDE: Color = Color(1.0, 0.96, 0.85, 0.28)
const COLOR_SENALADO: Color = Color(1.0, 0.93, 0.62, 0.55)
const COLOR_FLECHA: Color = Color("#F4E6C4")
const COLOR_FLECHA_SOMBRA: Color = Color("#2B1A0E")
const COLOR_AVISO: Color = Color("#A8402C")
const SEGUNDOS_CAMBIO: float = 0.14
const SALTO_SENALADO: float = 2.0
const AYUDA: String = "Z: tomar   X: salir"
const AYUDA_EN_MANO: String = "Z: soltar   X: devolver"
const TEXTO_UNO_AL_MENOS: String = "Debe quedar un dino en tu equipo."
const TEXTO_VACIO: String = "Espacio vacío"

## Dónde está el cursor: zona, fila del equipo, espacio (0–14) del corral a la vista y qué corral es.
var zona: int = Zona.CORRAL
var fila_equipo: int = 0
var celda: int = 0
var numero_corral: int = 0
## El dino tomado: {"zona": Zona.EQUIPO o Zona.CORRAL, "indice": fila del equipo o espacio del corral}.
var en_mano: Dictionary = {}

var _equipo: Panel
var _huecos_equipo: Control
var _cabecera_texto: Label
var _flechas: Control
var _vista: Control
var _pagina: Control
var _fondo: TextureRect
var _espacios: Control
var _dinos_equipo: Array[DinoFino] = []
var _niveles_equipo: Array[Label] = []
var _dinos_corral: Array[DinoFino] = []
var _cursor: TextureRect
var _dino_en_mano: DinoFino
var _info_nombre: Label
var _info_nivel: Label
var _info_tipos: Control
var _info_ps: Control
var _info_cuenta: Label
var _ayuda: Label
var _ocupado: bool = false
var _abierto: bool = false
var _cuadro_apertura: int = -1
var _aviso_hasta: int = 0


func _ready() -> void:
	layer = 14
	_construir()
	visible = false


## Abre el corral y espera a que se cierre.
func abrir() -> void:
	visible = true
	_abierto = true
	_cuadro_apertura = Engine.get_process_frames()
	_refrescar()
	await cerrado


func _construir() -> void:
	var raiz: Control = Control.new()
	raiz.size = Vector2(240, 160)
	raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(raiz)
	var roca: ColorRect = ColorRect.new()
	roca.color = COLOR_ROCA
	roca.size = raiz.size
	raiz.add_child(roca)

	# El equipo, en su tabla: el título y seis huecos.
	_equipo = Panel.new()
	_equipo.theme_type_variation = &"Tabla"
	_equipo.position = RECT_EQUIPO.position
	_equipo.size = RECT_EQUIPO.size
	raiz.add_child(_equipo)
	var titulo: Label = _etiqueta(_equipo, "EQUIPO", Vector2(0, 2), &"TextoTabla")
	titulo.size = Vector2(RECT_EQUIPO.size.x, 13)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_huecos_equipo = Control.new()
	_huecos_equipo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_huecos_equipo.draw.connect(_dibujar_huecos_equipo)
	_equipo.add_child(_huecos_equipo)
	for i: int in Balance.MAX_EQUIPO:
		var dino: DinoFino = DinoFino.new()
		dino.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_equipo.add_child(dino)
		_dinos_equipo.append(dino)
		var nivel: Label = _etiqueta(_equipo, "", _fila_equipo(i).position + Vector2(22, 1), &"NivelTabla")
		_niveles_equipo.append(nivel)

	# El nombre del corral, con flechas a los lados.
	var cabecera: Panel = Panel.new()
	cabecera.theme_type_variation = &"Tablon"
	cabecera.position = RECT_CABECERA.position
	cabecera.size = RECT_CABECERA.size
	raiz.add_child(cabecera)
	_cabecera_texto = _etiqueta(cabecera, "", Vector2(0, 1), &"TextoTabla")
	_cabecera_texto.size = Vector2(RECT_CABECERA.size.x, 13)
	_cabecera_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_flechas = Control.new()
	_flechas.size = RECT_CABECERA.size
	_flechas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flechas.draw.connect(_dibujar_flechas)
	cabecera.add_child(_flechas)

	# El corral: marco de madera y, dentro, el paisaje con los 15 espacios (se desliza al cambiar).
	var marco: Panel = Panel.new()
	marco.theme_type_variation = &"Tabla"
	marco.position = RECT_MARCO.position
	marco.size = RECT_MARCO.size
	raiz.add_child(marco)
	_vista = Control.new()
	_vista.position = RECT_VISTA.position
	_vista.size = RECT_VISTA.size
	_vista.clip_contents = true
	_vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_vista)
	_pagina = Control.new()
	_pagina.size = RECT_VISTA.size
	_pagina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vista.add_child(_pagina)
	_fondo = TextureRect.new()
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pagina.add_child(_fondo)
	_espacios = Control.new()
	_espacios.size = RECT_VISTA.size
	_espacios.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_espacios.draw.connect(_dibujar_espacios)
	_pagina.add_child(_espacios)
	for i: int in Balance.ESPACIOS_POR_CORRAL:
		var dino: DinoFino = DinoFino.new()
		dino.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pagina.add_child(dino)
		_dinos_corral.append(dino)

	# El pergamino: el dino señalado (o el que se lleva en la mano).
	var pergamino: Panel = Panel.new()
	pergamino.position = RECT_INFO.position
	pergamino.size = RECT_INFO.size
	raiz.add_child(pergamino)
	_info_nombre = _etiqueta(pergamino, "", Vector2(8, 3))
	_info_nivel = _etiqueta(pergamino, "", Vector2(104, 3))
	_info_tipos = Control.new()
	_info_tipos.position = Vector2(7, 18)
	_info_tipos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pergamino.add_child(_info_tipos)
	_info_ps = Control.new()
	_info_ps.position = Vector2(104, 19)
	_info_ps.size = Vector2(46, 9)   # corta: a su derecha va la ayuda, sin pisarla
	_info_ps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_ps.draw.connect(_dibujar_ps)
	pergamino.add_child(_info_ps)
	_info_cuenta = _etiqueta(pergamino, "", Vector2(168, 3))
	_info_cuenta.size = Vector2(64, 13)
	_info_cuenta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# La ayuda en letra chica, a su tamaño (la normal encogida al 75 % se deformaba en pantalla completa).
	_ayuda = _etiqueta(pergamino, "", Vector2(154, 20))
	LetraChica.aplicar(_ayuda)
	_ayuda.size = Vector2(77, 10)
	_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ayuda.modulate.a = 0.65

	# Encima de todo: el dino que se lleva y el cursor de hueso.
	_dino_en_mano = DinoFino.new()
	_dino_en_mano.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dino_en_mano.visible = false
	raiz.add_child(_dino_en_mano)
	_cursor = MenuOpciones.crear_cursor()
	raiz.add_child(_cursor)


# --- Controles ---

func _process(_delta: float) -> void:
	if not _abierto:
		return
	_animar()
	if _ocupado or Engine.get_process_frames() <= _cuadro_apertura:
		return
	if Input.is_action_just_pressed(&"mover_arriba"):
		mover(Vector2i.UP)
	elif Input.is_action_just_pressed(&"mover_abajo"):
		mover(Vector2i.DOWN)
	elif Input.is_action_just_pressed(&"mover_izquierda"):
		mover(Vector2i.LEFT)
	elif Input.is_action_just_pressed(&"mover_derecha"):
		mover(Vector2i.RIGHT)
	elif Input.is_action_just_pressed(&"aceptar"):
		aceptar()
	elif Input.is_action_just_pressed(&"cancelar"):
		cancelar()


## Mueve el cursor (también lo usan las pruebas).
func mover(direccion: Vector2i) -> void:
	match zona:
		Zona.EQUIPO:
			if direccion == Vector2i.RIGHT:
				zona = Zona.CORRAL
				celda = mini(fila_equipo / 2, FILAS - 1) * COLUMNAS
			elif direccion.y != 0:
				fila_equipo = clampi(fila_equipo + direccion.y, 0, Balance.MAX_EQUIPO - 1)
		Zona.CABECERA:
			if direccion.x != 0:
				cambiar_corral(direccion.x)
				return
			if direccion == Vector2i.DOWN:
				zona = Zona.CORRAL
		Zona.CORRAL:
			var columna: int = celda % COLUMNAS
			var fila: int = celda / COLUMNAS
			if direccion == Vector2i.UP and fila == 0:
				zona = Zona.CABECERA
			elif direccion == Vector2i.LEFT and columna == 0:
				zona = Zona.EQUIPO
				fila_equipo = fila * 2
			else:
				columna = clampi(columna + direccion.x, 0, COLUMNAS - 1)
				fila = clampi(fila + direccion.y, 0, FILAS - 1)
				celda = fila * COLUMNAS + columna
	Sonido.efecto(&"cursor")
	_refrescar()


## Pasa al corral de al lado (`paso` = −1 o 1), deslizándolo.
func cambiar_corral(paso: int) -> void:
	numero_corral = wrapi(numero_corral + paso, 0, Balance.CORRALES)
	Sonido.efecto(&"cursor")
	if not visible:
		_refrescar()
		return
	_ocupado = true
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_pagina, "position:x", -paso * RECT_VISTA.size.x, SEGUNDOS_CAMBIO).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		_refrescar()
		_pagina.position.x = paso * RECT_VISTA.size.x)
	tween.tween_property(_pagina, "position:x", 0.0, SEGUNDOS_CAMBIO).set_ease(Tween.EASE_OUT)
	await tween.finished
	_ocupado = false


## Z: toma el dino señalado o suelta el que se lleva.
func aceptar() -> void:
	if zona == Zona.CABECERA:
		return
	if en_mano.is_empty():
		if _dino_senalado() != null:
			en_mano = {"zona": zona, "indice": _indice_senalado()}
			Sonido.efecto(&"aceptar")
		_refrescar()
		return
	if _soltar():
		Sonido.efecto(&"objeto")
		en_mano = {}
	_refrescar()


## X: devuelve el dino que se lleva a su sitio o cierra el corral.
func cancelar() -> void:
	Sonido.efecto(&"cancelar")
	if not en_mano.is_empty():
		en_mano = {}
		_refrescar()
		return
	_abierto = false
	visible = false
	cerrado.emit()


## Suelta el dino de la mano donde está el cursor. False si no se puede (y avisa por qué).
func _soltar() -> bool:
	var desde: int = en_mano["indice"]
	var hasta: int = _indice_senalado()
	var equipo: Array[DinoInstancia] = EstadoJuego.equipo
	if en_mano["zona"] == Zona.EQUIPO:
		if zona == Zona.EQUIPO:
			return EstadoJuego.ordenar_equipo(desde, mini(hasta, equipo.size() - 1))
		if EstadoJuego.corral[hasta] != null:
			return EstadoJuego.cambiar_con_corral(desde, hasta)
		if EstadoJuego.dejar_en_corral(desde, hasta):
			return true
		_avisar(TEXTO_UNO_AL_MENOS)
		return false
	if zona == Zona.CORRAL:
		return EstadoJuego.mover_en_corral(desde, hasta)
	if hasta < equipo.size():
		return EstadoJuego.cambiar_con_corral(hasta, desde)
	return EstadoJuego.sacar_del_corral(desde)


## Fila del equipo o espacio del corral (0–74) donde está el cursor.
func _indice_senalado() -> int:
	return fila_equipo if zona == Zona.EQUIPO else numero_corral * Balance.ESPACIOS_POR_CORRAL + celda


func _dino_senalado() -> DinoInstancia:
	match zona:
		Zona.EQUIPO:
			return EstadoJuego.equipo[fila_equipo] if fila_equipo < EstadoJuego.equipo.size() else null
		Zona.CORRAL:
			return EstadoJuego.corral[_indice_senalado()]
	return null


func _dino_de_la_mano() -> DinoInstancia:
	if en_mano.is_empty():
		return null
	if en_mano["zona"] == Zona.EQUIPO:
		return EstadoJuego.equipo[en_mano["indice"]]
	return EstadoJuego.corral[en_mano["indice"]]


func _avisar(texto: String) -> void:
	_aviso_hasta = Time.get_ticks_msec() + 1800
	_info_nombre.text = texto
	_info_nombre.modulate = COLOR_AVISO
	_info_nivel.text = ""
	for hijo: Node in _info_tipos.get_children():
		hijo.queue_free()
	_info_ps.set_meta(&"dino", null)
	_info_ps.queue_redraw()
	Sonido.efecto(&"cancelar")


# --- Dibujo ---

func _refrescar() -> void:
	var equipo: Array[DinoInstancia] = EstadoJuego.equipo
	var mano: DinoInstancia = _dino_de_la_mano()
	for i: int in Balance.MAX_EQUIPO:
		var dino: DinoInstancia = equipo[i] if i < equipo.size() else null
		var fila: Rect2 = _fila_equipo(i)
		_mostrar_dino(_dinos_equipo[i], dino, fila.position + Vector2(11, fila.size.y - 1), CAJA_DINO_EQUIPO)
		_dinos_equipo[i].modulate.a = 0.35 if dino != null and dino == mano else 1.0
		_niveles_equipo[i].text = "Nv%d" % dino.nivel if dino != null else ""
	_cabecera_texto.text = NOMBRES_CORRAL[numero_corral]
	_fondo.texture = TexturaHD.cargar(RUTA_FONDO % REGIONES[numero_corral])
	TexturaHD.filtrar(_fondo)
	for i: int in Balance.ESPACIOS_POR_CORRAL:
		var dino: DinoInstancia = EstadoJuego.corral[numero_corral * Balance.ESPACIOS_POR_CORRAL + i]
		var caja: Rect2 = _rect_celda(i)
		_mostrar_dino(_dinos_corral[i], dino, caja.position + Vector2(caja.size.x / 2.0, caja.size.y - 3), CAJA_DINO)
		_dinos_corral[i].modulate.a = 0.35 if dino != null and dino == mano else 1.0
	_dino_en_mano.visible = mano != null
	if mano != null:
		_mostrar_dino(_dino_en_mano, mano, Vector2.ZERO, CAJA_DINO)
	_espacios.queue_redraw()
	_huecos_equipo.queue_redraw()
	_flechas.queue_redraw()
	_ayuda.text = Movil.ayuda(AYUDA_EN_MANO if mano != null else AYUDA)
	_info_cuenta.text = "%d/%d" % [EstadoJuego.dinos_en_corral(numero_corral), Balance.ESPACIOS_POR_CORRAL]
	if Time.get_ticks_msec() >= _aviso_hasta:
		_mostrar_info(mano if mano != null else _dino_senalado())
	_animar()


func _mostrar_dino(nodo: DinoFino, dino: DinoInstancia, pies: Vector2, caja: Vector2) -> void:
	nodo.visible = dino != null
	if dino != null:
		nodo.mostrar(dino.especie, pies, caja)
		nodo.position = nodo.position.round()
		nodo.set_meta(&"base_y", nodo.position.y)


func _mostrar_info(dino: DinoInstancia) -> void:
	_info_nombre.modulate = Color.WHITE
	for hijo: Node in _info_tipos.get_children():
		hijo.queue_free()
	_info_ps.set_meta(&"dino", dino)
	_info_ps.queue_redraw()
	if dino == null:
		_info_nombre.text = "" if zona == Zona.CABECERA else TEXTO_VACIO
		_info_nivel.text = ""
		return
	_info_nombre.text = dino.nombre_mayusculas()
	_info_nivel.text = "Nv.%d" % dino.nivel
	var x: float = 0.0
	for tipo: String in dino.especie.tipos():
		var hueso: Control = PantallaDinorecorder.HuesoTipo.new(tipo)
		hueso.position = Vector2(x, 0)
		_info_tipos.add_child(hueso)
		x += hueso.size.x + 2.0


func _dibujar_ps() -> void:
	var dino: DinoInstancia = _info_ps.get_meta(&"dino") if _info_ps.has_meta(&"dino") else null
	if dino == null:
		return
	var fraccion: float = clampf(float(dino.ps_actual) / maxf(1.0, dino.ps_max()), 0.0, 1.0)
	var ancho_placa: float = BarraPS.dibujar_placa(_info_ps, "PS", _info_ps.size.y)
	BarraPS.dibujar_barra(_info_ps, Rect2(ancho_placa, 2, _info_ps.size.x - ancho_placa, 5), fraccion, BarraPS.color_para(fraccion))


## Los 15 espacios: un recuadro claro sobre el paisaje (el señalado, más brillante) y la sombra del dino.
func _dibujar_espacios() -> void:
	for i: int in Balance.ESPACIOS_POR_CORRAL:
		var caja: Rect2 = _rect_celda(i).grow(-1)
		var senalado: bool = zona == Zona.CORRAL and i == celda
		_espacios.draw_rect(caja, COLOR_SENALADO if senalado else COLOR_ESPACIO)
		_espacios.draw_rect(caja, COLOR_ESPACIO_BORDE, false, 1.0)
		var suelo: Vector2 = caja.position + Vector2(caja.size.x / 2.0, caja.size.y - 2)
		_espacios.draw_set_transform(suelo, 0.0, Vector2(1.0, 0.35))
		_espacios.draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.2))
		_espacios.draw_set_transform(Vector2.ZERO)


func _dibujar_huecos_equipo() -> void:
	for i: int in Balance.MAX_EQUIPO:
		var fila: Rect2 = _fila_equipo(i).grow(-0.5)
		var senalado: bool = zona == Zona.EQUIPO and i == fila_equipo
		_huecos_equipo.draw_rect(fila, COLOR_SENALADO if senalado else COLOR_ESPACIO)
		_huecos_equipo.draw_rect(fila, COLOR_ESPACIO_BORDE, false, 1.0)


## Flechas a los lados del nombre: laten cuando el cursor está en la cabecera.
func _dibujar_flechas() -> void:
	var latido: float = MenuOpciones.vaiven_cursor() if zona == Zona.CABECERA else 0.0
	var centro_y: float = RECT_CABECERA.size.y / 2.0
	for lado: int in [-1, 1]:
		var x: float = (7.0 - latido) if lado < 0 else (RECT_CABECERA.size.x - 7.0 + latido)
		var punta: PackedVector2Array = [
			Vector2(x + lado * 3.0, centro_y), Vector2(x - lado * 2.0, centro_y - 4.0), Vector2(x - lado * 2.0, centro_y + 4.0),
		]
		var sombra: PackedVector2Array = []
		for p: Vector2 in punta:
			sombra.append(p + Vector2(1, 1))
		_flechas.draw_colored_polygon(sombra, COLOR_FLECHA_SOMBRA)
		_flechas.draw_colored_polygon(punta, COLOR_FLECHA)


## Cursor que va y viene, dino señalado que salta y el de la mano que flota sobre el cursor.
func _animar() -> void:
	var t: float = Time.get_ticks_msec() / 1000.0
	var salto: float = roundf(absf(sin(t * 5.0)) * SALTO_SENALADO)
	for i: int in _dinos_corral.size():
		_saltar(_dinos_corral[i], zona == Zona.CORRAL and i == celda, salto)
	for i: int in _dinos_equipo.size():
		_saltar(_dinos_equipo[i], zona == Zona.EQUIPO and i == fila_equipo, salto)
	var destino: Rect2 = _rect_senalado()
	_cursor.visible = zona != Zona.CABECERA
	_cursor.position = (destino.position + Vector2(-7.0 + MenuOpciones.vaiven_cursor(), destino.size.y / 2.0 - 4.0)).round()
	if _dino_en_mano.visible:
		_dino_en_mano.position = (Vector2(destino.get_center().x - _dino_en_mano.size.x / 2.0,
				destino.position.y - _dino_en_mano.size.y + 8.0 + sin(t * 4.0) * 1.5)).round()
	if zona == Zona.CABECERA:
		_flechas.queue_redraw()


func _saltar(dino: DinoFino, senalado: bool, salto: float) -> void:
	if dino.has_meta(&"base_y"):
		dino.position.y = dino.get_meta(&"base_y") - (salto if senalado and en_mano.is_empty() else 0.0)


## Dónde está el cursor, en la pantalla.
func _rect_senalado() -> Rect2:
	match zona:
		Zona.EQUIPO:
			var fila: Rect2 = _fila_equipo(fila_equipo)
			return Rect2(fila.position + RECT_EQUIPO.position, fila.size)
		Zona.CABECERA:
			return RECT_CABECERA
	var caja: Rect2 = _rect_celda(celda)
	return Rect2(caja.position + RECT_VISTA.position + _pagina.position, caja.size)


## El espacio `i` (0–14) del corral, dentro de la vista.
func _rect_celda(i: int) -> Rect2:
	return Rect2(ORIGEN_REJILLA + Vector2(i % COLUMNAS, i / COLUMNAS) * CELDA, CELDA)


## La fila `i` del equipo, dentro de su tabla.
func _fila_equipo(i: int) -> Rect2:
	return Rect2(ORIGEN_EQUIPO + Vector2(0, i * FILA_EQUIPO.y), FILA_EQUIPO - Vector2(0, 1))


func _etiqueta(padre: Node, texto: String, posicion: Vector2, variacion: StringName = &"") -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if variacion != &"":
		etiqueta.theme_type_variation = variacion
	padre.add_child(etiqueta)
	return etiqueta
