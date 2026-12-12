class_name MenuOpciones
extends Control
## Menú de opciones en cuadrícula con cursor de hueso (interfaz.md: cursores de hueso) (acciones de combate, tienda, Sí/No…).
## Uso:  menu.configurar(["LUCHAR", "MOCHILA", "HUIR"], 2)
##       var i: int = await menu.elegir()   # -1 si se cancela

signal elegido(indice: int)
signal cancelado
signal seleccion_cambiada(indice: int)

const TEXTURA_CURSOR: Texture2D = preload("res://assets/sprites/ui/cursor_menu.png")
const ANCHO_CURSOR: float = 9.0
## El hueso (8×6) sobresale 2 px a la izquierda y queda centrado en la letra.
const DESPLAZAMIENTO_CURSOR: Vector2 = Vector2(-2, 3)
const SIN_RESULTADO: int = -2
const COLOR_DESHABILITADO: Color = Color(1, 1, 1, 0.45)

@export var columnas: int = 1
@export var ancho_columna: float = 60.0
@export var alto_fila: float = 13.0
@export var permite_cancelar: bool = true
## Variación de tema de las etiquetas (p. ej. TextoTabla, letra clara sobre madera).
@export var variacion_texto: StringName = &""
## Filas que caben a la vista (0 = todas). Con más opciones, la lista se desplaza con el cursor.
@export var filas_visibles: int = 0

var indice: int = 0
var activo: bool = false
var _opciones: PackedStringArray = []
var _habilitadas: Array[bool] = []
var _etiquetas: Array[Label] = []
var _cursor: TextureRect
var _resultado: int = SIN_RESULTADO
## Cuadro en que se activó: la pulsación que cerró el texto anterior no debe elegir nada.
var _cuadro_activacion: int = -1
## Primera fila a la vista (lista con desplazamiento).
var _primera_fila: int = 0


func _ready() -> void:
	_cursor = crear_cursor()
	add_child(_cursor)
	_cursor.visible = false


## `habilitadas` (opcional) marca en gris las opciones no disponibles (siguen siendo elegibles:
## quien usa el menú decide qué hacer con ellas).
func configurar(opciones: PackedStringArray, p_columnas: int = -1, habilitadas: Array[bool] = []) -> void:
	if p_columnas > 0:
		columnas = p_columnas
	_opciones = opciones
	_habilitadas = habilitadas
	for etiqueta: Label in _etiquetas:
		etiqueta.queue_free()
	_etiquetas.clear()
	for i: int in _opciones.size():
		var etiqueta: Label = Label.new()
		etiqueta.text = _opciones[i]
		etiqueta.theme_type_variation = variacion_texto
		if i < _habilitadas.size() and not _habilitadas[i]:
			etiqueta.modulate = COLOR_DESHABILITADO
		add_child(etiqueta)
		_etiquetas.append(etiqueta)
	indice = clampi(indice, 0, maxi(0, _opciones.size() - 1))
	_primera_fila = 0
	_actualizar_cursor()


func cambiar_texto(i: int, texto: String) -> void:
	_etiquetas[i].text = texto


## Activa el menú y espera una elección. Devuelve el índice o -1 si se canceló.
func elegir() -> int:
	_resultado = SIN_RESULTADO
	activar()
	while _resultado == SIN_RESULTADO:
		if not is_inside_tree():   # la escena se cambió mientras esperaba
			return -1
		await get_tree().process_frame
	return _resultado


func activar() -> void:
	activo = true
	_cuadro_activacion = Engine.get_process_frames()
	_cursor.visible = true
	_actualizar_cursor()
	seleccion_cambiada.emit(indice)


func desactivar() -> void:
	activo = false


## Cancela desde fuera (p. ej. la tecla `menu` cierra el menú de pausa).
func cancelar() -> void:
	if activo:
		activo = false
		_resultado = -1
		cancelado.emit()


func _process(_delta: float) -> void:
	_process_cursor()
	if not activo or _opciones.is_empty() or Engine.get_process_frames() == _cuadro_activacion:
		return
	var nuevo: int = indice
	var filas: int = ceili(float(_opciones.size()) / columnas)
	var fila: int = indice / columnas
	var columna: int = indice % columnas
	if Input.is_action_just_pressed(&"mover_arriba") and fila > 0:
		nuevo = indice - columnas
	elif Input.is_action_just_pressed(&"mover_abajo") and fila < filas - 1:
		nuevo = mini(indice + columnas, _opciones.size() - 1)
	elif Input.is_action_just_pressed(&"mover_izquierda") and columna > 0:
		nuevo = indice - 1
	elif Input.is_action_just_pressed(&"mover_derecha") and columna < columnas - 1 and indice + 1 < _opciones.size():
		nuevo = indice + 1
	elif Input.is_action_just_pressed(&"aceptar"):
		activo = false
		_resultado = indice
		Sonido.efecto(&"aceptar")
		elegido.emit(indice)
		return
	elif Input.is_action_just_pressed(&"cancelar") and permite_cancelar:
		activo = false
		_resultado = -1
		Sonido.efecto(&"cancelar")
		cancelado.emit()
		return
	if nuevo != indice:
		indice = nuevo
		Sonido.efecto(&"cursor")
		_actualizar_cursor()
		seleccion_cambiada.emit(indice)


## El cursor de hueso, para quien dibuja su propia cuadrícula (teclado de nombre).
static func crear_cursor() -> TextureRect:
	var cursor: TextureRect = TextureRect.new()
	cursor.texture = TEXTURA_CURSOR
	cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return cursor


## Mueve el cursor un píxel adelante y atrás, como si señalara.
func _process_cursor() -> void:
	if _cursor != null and _cursor.visible:
		var paso: float = 1.0 if (Time.get_ticks_msec() / 400) % 2 == 0 else 0.0
		_cursor.position = _posicion(indice) + DESPLAZAMIENTO_CURSOR + Vector2(paso if activo else 0.0, 0)


func _posicion(i: int) -> Vector2:
	return Vector2((i % columnas) * ancho_columna, (i / columnas - _primera_fila) * alto_fila)


## Opción `i` a la vista (siempre, sin desplazamiento).
func _a_la_vista(i: int) -> bool:
	var fila: int = i / columnas
	return filas_visibles <= 0 or (fila >= _primera_fila and fila < _primera_fila + filas_visibles)


func _actualizar_cursor() -> void:
	if filas_visibles > 0:
		var fila: int = indice / columnas
		_primera_fila = clampi(_primera_fila, fila - filas_visibles + 1, fila)
	for i: int in _etiquetas.size():
		_etiquetas[i].position = _posicion(i) + Vector2(ANCHO_CURSOR, 0)
		_etiquetas[i].visible = _a_la_vista(i)
	if _cursor != null:
		_cursor.position = _posicion(indice) + DESPLAZAMIENTO_CURSOR
