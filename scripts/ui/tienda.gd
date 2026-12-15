class_name Tienda
extends CanvasLayer
## Tienda de Arthur (GDD 7.2), como las de los RPG de GBA: a la derecha, la lista de artículos con su
## precio (se desplaza si no caben; flechitas arriba y abajo); a la izquierda, las monedas y la ficha del
## artículo señalado (su icono en grande, su nombre y cuántos tiene ya); abajo, lo que hace. Al comprar,
## el panel de abajo pasa a ser el selector de cantidad. Cantidad: arriba/abajo ±1 (da la vuelta),
## izquierda/derecha ±10.
## Uso:  var tienda: Tienda = ESCENA.instantiate(); add_child(tienda)
##       await tienda.abrir([{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION}])
##       tienda.queue_free()

signal cantidad_elegida(cantidad: int)

const SI_NO: PackedStringArray = ["SÍ", "NO"]
const MAX_CANTIDAD: int = 99
const TEXTO_SIN_MONEDAS: String = "No tienes suficientes monedas."
const TEXTO_CONFIRMAR: String = "%s ×%d por %d monedas. ¿Te parece bien?"
const TEXTO_GRACIAS: String = "¡Aquí tienes! Gracias por tu compra."
const TEXTO_SALIR: String = "Termina de comprar."
const TEXTO_AYUDA_CANTIDAD: String = "¿Cuántos? Arriba/abajo: de 1 en 1 · izq./der.: de 10 en 10"
const RUTA_ICONO: String = "res://assets/sprites/ui/objetos/%s.png"
const RECT_MONEDAS: Rect2 = Rect2(2, 2, 92, 22)
const RECT_FICHA: Rect2 = Rect2(2, 27, 92, 82)
const RECT_LISTA: Rect2 = Rect2(97, 2, 141, 107)
const RECT_ABAJO: Rect2 = Rect2(0, 112, 240, 48)
const ALTO_FILA: float = 13.0
const FILAS_VISIBLES: int = 7
## Hueco para el precio ("150 m."): los nombres que no caben pasan a letra chica.
const ANCHO_PRECIO: float = 38.0
const COLOR_FLECHA: Color = Color(0.36, 0.22, 0.12)

## Quién atiende (su nombre sale en la caja de texto).
var vendedor: String = ""
## Para las pruebas: true mientras se elige la cantidad.
var eligiendo_cantidad: bool = false
var cantidad: int = 1

var lista: MenuOpciones
var _precio: int = 0
var _maximo: int = 1
var _cuadro_inicio: int = 0
var _articulos: Array[Dictionary] = []
var _monedas: Label
var _tienes: Label
var _icono: TextureRect
var _nombre: Label
var _precios: Control
var _flechas: Control
var _panel_cantidad: Panel
var _texto_cantidad: Label
var _texto_total: Label
var _panel_descripcion: Panel
var _descripcion: Label


func _ready() -> void:
	layer = 12


## Muestra la tienda hasta que el jugador elige SALIR o cancela.
func abrir(articulos: Array[Dictionary]) -> void:
	_articulos = articulos
	_construir()
	while true:
		_actualizar()
		var eleccion: int = await lista.elegir()
		if eleccion < 0 or eleccion >= _articulos.size():
			break
		await _comprar(_articulos[eleccion])


func _construir() -> void:
	var panel_monedas: Panel = _panel(RECT_MONEDAS)
	_monedas = _etiqueta(panel_monedas, Vector2(6, 5))

	# La ficha del artículo señalado: icono grande, nombre y cuántos tiene.
	var ficha: Panel = _panel(RECT_FICHA)
	_icono = TextureRect.new()
	_icono.size = Vector2(32, 32)
	_icono.position = Vector2((RECT_FICHA.size.x - 32.0) / 2.0, 6)
	_icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ficha.add_child(_icono)
	_nombre = _etiqueta(ficha, Vector2(4, 41))
	_nombre.size = Vector2(RECT_FICHA.size.x - 8.0, 20)
	_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LetraChica.aplicar(_nombre)
	_tienes = _etiqueta(ficha, Vector2(6, 63))

	# La lista: nombre a la izquierda, precio a la derecha; se desplaza con el cursor.
	var panel_lista: Panel = _panel(RECT_LISTA)
	lista = MenuOpciones.new()
	lista.position = Vector2(6, 5)
	lista.ancho_columna = RECT_LISTA.size.x - 12.0
	lista.alto_fila = ALTO_FILA
	lista.filas_visibles = FILAS_VISIBLES
	panel_lista.add_child(lista)
	var opciones: PackedStringArray = []
	for articulo: Dictionary in _articulos:
		opciones.append(Objetos.nombre(articulo["id"]).to_upper())
	opciones.append("SALIR")
	lista.configurar(opciones, 1)
	var ancho_nombre: float = lista.ancho_columna - MenuOpciones.ANCHO_CURSOR - ANCHO_PRECIO - 4.0
	for etiqueta: Label in lista._etiquetas:
		if etiqueta.get_minimum_size().x > ancho_nombre:
			LetraChica.aplicar(etiqueta)
	_precios = Control.new()
	_precios.position = lista.position
	_precios.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_lista.add_child(_precios)
	_flechas = Control.new()
	_flechas.size = RECT_LISTA.size
	_flechas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flechas.draw.connect(_dibujar_flechas)
	panel_lista.add_child(_flechas)
	lista.seleccion_cambiada.connect(func(_i: int) -> void: _actualizar())

	# Abajo: lo que hace el artículo; al comprar, el mismo hueco es el selector de cantidad.
	_panel_descripcion = _panel(RECT_ABAJO)
	_descripcion = _etiqueta(_panel_descripcion, Vector2(8, 9))
	_descripcion.size = Vector2(224, 32)
	_descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel_cantidad = _panel(RECT_ABAJO)
	var ayuda: Label = _etiqueta(_panel_cantidad, Vector2(8, 7))
	ayuda.text = TEXTO_AYUDA_CANTIDAD
	LetraChica.aplicar(ayuda)
	ayuda.modulate.a = 0.7
	_texto_cantidad = _etiqueta(_panel_cantidad, Vector2(8, 22))
	_texto_total = _etiqueta(_panel_cantidad, Vector2(100, 22))
	_texto_total.size = Vector2(130, ALTO_FILA)
	_texto_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_panel_cantidad.visible = false


func _actualizar() -> void:
	_monedas.text = "Monedas: %d" % EstadoJuego.monedas
	var i: int = lista.indice
	if i < _articulos.size():
		var id: StringName = _articulos[i]["id"]
		_tienes.text = "Tienes: %d" % EstadoJuego.cantidad_objeto(id)
		_descripcion.text = Objetos.descripcion(id)
		_nombre.text = Objetos.nombre(id).to_upper()
		var ruta: String = RUTA_ICONO % id
		_icono.texture = TexturaHD.cargar(ruta) if ResourceLoader.exists(ruta) else null
	else:
		_tienes.text = ""
		_nombre.text = ""
		_icono.texture = null
		_descripcion.text = TEXTO_SALIR
	_dibujar_precios()
	_flechas.queue_redraw()


## Los precios de las filas a la vista (la lista se desplaza con el cursor).
func _dibujar_precios() -> void:
	for hijo: Node in _precios.get_children():
		hijo.queue_free()
	var primera: int = lista._primera_fila
	for i: int in _articulos.size():
		if i < primera or i >= primera + FILAS_VISIBLES:
			continue
		var precio: Label = _etiqueta(_precios, Vector2(lista.ancho_columna - ANCHO_PRECIO - 9.0, (i - primera) * ALTO_FILA))
		precio.size = Vector2(ANCHO_PRECIO, ALTO_FILA)
		precio.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		precio.text = "%d m." % int(_articulos[i]["precio"])
		if EstadoJuego.monedas < int(_articulos[i]["precio"]):
			precio.modulate = MenuOpciones.COLOR_DESHABILITADO


## Flechitas que avisan de que hay más artículos arriba o abajo.
func _dibujar_flechas() -> void:
	var total: int = _articulos.size() + 1
	var primera: int = lista._primera_fila
	# En el margen derecho, junto a los precios: no tapan el borde del panel ni el texto.
	var x: float = RECT_LISTA.size.x - 10.0
	if primera > 0:
		_flechas.draw_colored_polygon(PackedVector2Array([Vector2(x - 3, 11), Vector2(x + 3, 11), Vector2(x, 7)]), COLOR_FLECHA)
	if primera + FILAS_VISIBLES < total:
		var y: float = RECT_LISTA.size.y - 8.0
		_flechas.draw_colored_polygon(PackedVector2Array([Vector2(x - 3, y - 4), Vector2(x + 3, y - 4), Vector2(x, y)]), COLOR_FLECHA)


func _comprar(articulo: Dictionary) -> void:
	var id: StringName = articulo["id"]
	var precio: int = int(articulo["precio"])
	if EstadoJuego.monedas < precio:
		await _decir(TEXTO_SIN_MONEDAS)
		return
	var maximo: int = mini(MAX_CANTIDAD, EstadoJuego.monedas / precio)
	var n: int = await _elegir_cantidad(precio, maximo)
	if n <= 0:
		return
	_panel_descripcion.visible = false
	var respuesta: int = await Dialogo.preguntar(TEXTO_CONFIRMAR % [Objetos.nombre(id), n, n * precio], SI_NO, true, vendedor)
	_panel_descripcion.visible = true
	if respuesta != 0:
		return
	for k: int in n:
		EstadoJuego.comprar(id, precio)
	Sonido.efecto(&"monedas")
	_actualizar()
	await _decir(TEXTO_GRACIAS)


## Devuelve la cantidad elegida, o 0 si se canceló. Las teclas se leen en `_process`.
func _elegir_cantidad(precio: int, maximo: int) -> int:
	cantidad = 1
	_precio = precio
	_maximo = maximo
	_cuadro_inicio = Engine.get_process_frames()
	_mostrar_cantidad()
	_panel_cantidad.visible = true
	_panel_descripcion.visible = false
	eligiendo_cantidad = true
	var resultado: int = await cantidad_elegida
	_panel_cantidad.visible = false
	_panel_descripcion.visible = true
	# La pulsación que cerró el selector no debe llegar a lo siguiente.
	await get_tree().process_frame
	return resultado


func _process(_delta: float) -> void:
	if not eligiendo_cantidad or Engine.get_process_frames() == _cuadro_inicio:
		return
	var anterior: int = cantidad
	if Input.is_action_just_pressed(&"mover_arriba"):
		cantidad = cantidad % _maximo + 1
	elif Input.is_action_just_pressed(&"mover_abajo"):
		cantidad = (cantidad - 2 + _maximo) % _maximo + 1
	elif Input.is_action_just_pressed(&"mover_derecha"):
		cantidad = mini(cantidad + 10, _maximo)
	elif Input.is_action_just_pressed(&"mover_izquierda"):
		cantidad = maxi(cantidad - 10, 1)
	elif Input.is_action_just_pressed(&"aceptar"):
		eligiendo_cantidad = false
		cantidad_elegida.emit(cantidad)
		return
	elif Input.is_action_just_pressed(&"cancelar"):
		eligiendo_cantidad = false
		cantidad_elegida.emit(0)
		return
	if cantidad != anterior:
		Sonido.efecto(&"cursor")
		_mostrar_cantidad()


func _mostrar_cantidad() -> void:
	_texto_cantidad.text = "×%02d" % cantidad
	_texto_total.text = "Total: %d m." % (cantidad * _precio)


func _decir(texto: String) -> void:
	_panel_descripcion.visible = false
	await Dialogo.decir(texto, vendedor)
	_panel_descripcion.visible = true


func _panel(rect: Rect2) -> Panel:
	var panel: Panel = Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	add_child(panel)
	return panel


func _etiqueta(padre: Node, posicion: Vector2) -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.position = posicion
	padre.add_child(etiqueta)
	return etiqueta
