class_name PantallaMochila
extends Control
## La mochila (interfaz.md 5, imagen "Idea Mochila" del autor), a pantalla completa sobre roca oscura:
## arriba, tres bolsillos en tablillas (CURAS · REDES · OBJETOS) que se cambian con izquierda y
## derecha; a la izquierda, la mochila de cuero sobre mimbre y la placa del bolsillo abierto; a la
## derecha, la lista con icono y cantidad; abajo, el pergamino con el nombre y lo que hace.
## La usan el menú de pausa y el combate (en combate, lo que no sirve allí sale en gris).
## Uso:  var mochila: PantallaMochila = PantallaMochila.new(); padre.add_child(mochila)
##       var id: StringName = await mochila.elegir(en_combate)   # &"" si se cierra

enum Bolsillo { CURAS, REDES, OBJETOS }
const NOMBRES_BOLSILLO: PackedStringArray = ["CURAS", "REDES", "OBJETOS"]
const ICONOS_BOLSILLO: PackedStringArray = ["hoja", "red", "colmillo"]
## Lo que guarda cada bolsillo, en orden (objetos.md).
const CONTENIDO: Array[Array] = [
	[Objetos.POCION, Objetos.SUPERPOCION, Objetos.MEGAPOCION, Objetos.HIERBA, Objetos.RAIZ_VIGOROSA, Objetos.HOJA_CALMANTE, Objetos.UNGUENTO, Objetos.ANTIDOTO],
	[Objetos.RED, Objetos.RED_CUERO, Objetos.RED_HUESO, Objetos.RED_METALICA],
	[Objetos.MAPA, Objetos.AMBAR, Objetos.LENA_TRIBU, Objetos.COLMILLO_HIELO, Objetos.HOJA_ROBLE, Objetos.PLUMA_VIENTO, Objetos.ESCAMA_RIO, Objetos.RAYO_AMBAR, Objetos.SOL_ARENA, Objetos.MARTILLO_OBSIDIANA, Objetos.BRASA_ETERNA],
]
const RUTA_ICONO: String = "res://assets/sprites/ui/objetos/%s.png"
const RUTA_MOCHILA: String = "res://assets/sprites/ui/mochila.png"
const RUTA_BOLSILLO: String = "res://assets/sprites/ui/bolsillo.png"
const COLOR_ROCA: Color = Color("#352A22")
const COLOR_ROCA_CLARA: Color = Color("#43352B")
const COLOR_LIANA: Color = Color("#5E8C3A")
const COLOR_LIANA_OSCURA: Color = Color("#2F4A1E")
const COLOR_HOJA: Color = Color("#8CC152")
const COLOR_PESTANA_ELEGIDA: Color = Color(1.25, 1.18, 1.05)
const COLOR_PESTANA: Color = Color(0.82, 0.78, 0.74)
const RECT_PESTANAS: Rect2 = Rect2(4, 3, 232, 20)
const RECT_MOCHILA: Rect2 = Rect2(4, 26, 90, 66)
const RECT_PLACA: Rect2 = Rect2(4, 93, 90, 17)
const RECT_LISTA: Rect2 = Rect2(97, 26, 139, 84)
const RECT_DESCRIPCION: Rect2 = Rect2(0, 112, 240, 48)
const ALTO_FILA: float = 16.0
const FILAS_VISIBLES: int = 4
const TEXTO_VACIO: String = "Este bolsillo está vacío."
const AYUDA_SIN_FLECHAS: String = "Z: usar   X: cerrar   Flechas: bolsillo"

## Para las pruebas: la lista de objetos del bolsillo abierto y el bolsillo.
var lista: MenuOpciones
var bolsillo: int = Bolsillo.CURAS
## Los objetos de la lista abierta (vacía si el bolsillo no tiene nada).
var ids: Array[StringName] = []
var en_combate: bool = false
var _pestanas: Array[Panel] = []
var _lianas: Array[Control] = []
var _nombre_bolsillo: Label
var _filas: Control
var _titulo: Label
var _ayuda: Label
var _descripcion: Label
var _cambio: int = 0


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(240, 160)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_construir()


func _construir() -> void:
	var roca: ColorRect = ColorRect.new()
	roca.color = COLOR_ROCA
	roca.size = size
	add_child(roca)
	# Vetas de la roca: unas pocas franjas más claras, quietas.
	for veta: Rect2 in [Rect2(0, 24, 240, 1), Rect2(0, 111, 240, 1)]:
		var linea: ColorRect = ColorRect.new()
		linea.color = COLOR_ROCA_CLARA
		linea.position = veta.position
		linea.size = veta.size
		add_child(linea)

	# Los tres bolsillos, en tablillas.
	var ancho: float = (RECT_PESTANAS.size.x - 4.0) / NOMBRES_BOLSILLO.size()
	for i: int in NOMBRES_BOLSILLO.size():
		var pestana: Panel = Panel.new()
		pestana.theme_type_variation = &"Tablon"
		pestana.position = RECT_PESTANAS.position + Vector2(i * (ancho + 2.0), 0)
		pestana.size = Vector2(ancho, RECT_PESTANAS.size.y)
		add_child(pestana)
		var icono: TextureRect = _icono(ICONOS_BOLSILLO[i])
		icono.position = Vector2(5, 2)
		pestana.add_child(icono)
		var texto: Label = _etiqueta(pestana, NOMBRES_BOLSILLO[i], Vector2(22, 3))
		texto.theme_type_variation = &"TextoTabla"
		_pestanas.append(pestana)
		var liana: Control = Control.new()
		liana.position = pestana.position - Vector2(2, 2)
		liana.size = pestana.size + Vector2(4, 4)
		liana.mouse_filter = Control.MOUSE_FILTER_IGNORE
		liana.draw.connect(_dibujar_liana.bind(liana))
		add_child(liana)
		_lianas.append(liana)

	# La mochila de cuero sobre mimbre, en su marco de madera.
	var marco: Panel = Panel.new()
	marco.theme_type_variation = &"Tabla"
	marco.position = RECT_MOCHILA.position
	marco.size = RECT_MOCHILA.size
	add_child(marco)
	var mochila: TextureRect = TextureRect.new()
	mochila.texture = TexturaHD.cargar(RUTA_MOCHILA)
	TexturaHD.filtrar(mochila)
	mochila.position = ((RECT_MOCHILA.size - mochila.texture.get_size()) / 2.0).round()
	marco.add_child(mochila)
	# La placa del bolsillo abierto, con la vasija.
	var placa: Panel = Panel.new()
	placa.theme_type_variation = &"Tablon"
	placa.position = RECT_PLACA.position
	placa.size = RECT_PLACA.size
	add_child(placa)
	var vasija: TextureRect = TextureRect.new()
	vasija.texture = TexturaHD.cargar(RUTA_BOLSILLO)
	TexturaHD.filtrar(vasija)
	vasija.position = Vector2(1, 0.5)
	placa.add_child(vasija)
	_nombre_bolsillo = _etiqueta(placa, "", Vector2(22, 1))
	_nombre_bolsillo.theme_type_variation = &"TextoTabla"

	# La lista, en su tabla.
	var tabla: Panel = Panel.new()
	tabla.theme_type_variation = &"Tabla"
	tabla.position = RECT_LISTA.position
	tabla.size = RECT_LISTA.size
	add_child(tabla)
	_filas = Control.new()
	_filas.position = Vector2(6, 6)
	_filas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tabla.add_child(_filas)
	lista = MenuOpciones.new()
	# El cursor asoma por el borde izquierdo de la tabla; entre él y el nombre va el icono.
	lista.position = Vector2(10, 8)
	lista.sangria = 18.0
	lista.alto_fila = ALTO_FILA
	lista.ancho_columna = RECT_LISTA.size.x - 20.0
	lista.variacion_texto = &"TextoTabla"
	lista.filas_visibles = FILAS_VISIBLES
	tabla.add_child(lista)
	lista.seleccion_cambiada.connect(_al_senalar)

	# El pergamino de abajo: nombre, lo que hace y las teclas.
	var pergamino: Panel = Panel.new()
	pergamino.position = RECT_DESCRIPCION.position
	pergamino.size = RECT_DESCRIPCION.size
	add_child(pergamino)
	_titulo = _etiqueta(pergamino, "", Vector2(8, 5))
	_descripcion = _etiqueta(pergamino, "", Vector2(8, 18))
	_descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descripcion.size = Vector2(224, 27)
	# Las teclas, a la derecha del nombre: la descripción tiene dos líneas enteras debajo.
	var ayuda: Label = _etiqueta(pergamino, Movil.ayuda(AYUDA_SIN_FLECHAS), Vector2(8, 5))
	ayuda.size = Vector2(224, 13)
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ayuda.modulate.a = 0.6
	_ayuda = ayuda


## Abre la mochila y espera: el objeto elegido, o &"" si se cierra. Izquierda y derecha cambian de
## bolsillo. Se puede volver a llamar (la mochila recuerda el bolsillo y la fila).
func elegir(p_en_combate: bool = false) -> StringName:
	en_combate = p_en_combate
	visible = true
	while true:
		_llenar()
		_cambio = 0
		var indice: int = await lista.elegir()
		if _cambio != 0:
			bolsillo = wrapi(bolsillo + _cambio, 0, NOMBRES_BOLSILLO.size())
			lista.indice = 0
			Sonido.efecto(&"cursor")
			continue
		if indice < 0:
			return &""
		if indice < ids.size():
			return ids[indice]
	return &""


## Lo que hay en un bolsillo: los objetos que tiene el jugador, en su orden.
static func objetos_de(p_bolsillo: int) -> Array[StringName]:
	var salida: Array[StringName] = []
	for id: StringName in CONTENIDO[p_bolsillo]:
		if EstadoJuego.cantidad_objeto(id) > 0:
			salida.append(id)
	return salida


func _process(_delta: float) -> void:
	if not lista.activo:
		return
	if Input.is_action_just_pressed(&"mover_izquierda"):
		_cambio = -1
		lista.cancelar()
	elif Input.is_action_just_pressed(&"mover_derecha"):
		_cambio = 1
		lista.cancelar()


func _llenar() -> void:
	ids = objetos_de(bolsillo)
	for i: int in _pestanas.size():
		_pestanas[i].modulate = COLOR_PESTANA_ELEGIDA if i == bolsillo else COLOR_PESTANA
		_lianas[i].visible = i == bolsillo
		_lianas[i].queue_redraw()
	_nombre_bolsillo.text = NOMBRES_BOLSILLO[bolsillo]
	for hijo: Node in _filas.get_children():
		hijo.queue_free()
	var nombres: PackedStringArray = []
	var habilitadas: Array[bool] = []
	for i: int in ids.size():
		nombres.append(Objetos.nombre(ids[i]))
		habilitadas.append(not en_combate or ids[i] in Objetos.EN_COMBATE)
	if ids.is_empty():
		nombres.append("(vacío)")
		habilitadas.append(false)
	lista.indice = clampi(lista.indice, 0, nombres.size() - 1)
	lista.configurar(nombres, 1, habilitadas)
	_dibujar_filas()
	_al_senalar(lista.indice)


## El icono y la cantidad de cada fila (a la vista: la lista se desplaza con el cursor).
func _dibujar_filas() -> void:
	for hijo: Node in _filas.get_children():
		hijo.queue_free()
	var primera: int = lista._primera_fila
	for i: int in ids.size():
		if i < primera or i >= primera + FILAS_VISIBLES:
			continue
		var y: float = (i - primera) * ALTO_FILA
		var icono: TextureRect = _icono(String(ids[i]))
		icono.position = Vector2(13, y + 1)
		_filas.add_child(icono)
		if Objetos.es_clave(ids[i]):
			if en_combate:
				icono.modulate = MenuOpciones.COLOR_DESHABILITADO
			continue
		var cantidad: Label = _etiqueta(_filas, "×%02d" % EstadoJuego.cantidad_objeto(ids[i]), Vector2(RECT_LISTA.size.x - 46, y + 1))
		cantidad.theme_type_variation = &"NivelTabla"
		cantidad.size = Vector2(32, 13)
		cantidad.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if en_combate and ids[i] not in Objetos.EN_COMBATE:
			icono.modulate = MenuOpciones.COLOR_DESHABILITADO
			cantidad.modulate = MenuOpciones.COLOR_DESHABILITADO


func _al_senalar(indice: int) -> void:
	_dibujar_filas()
	if indice < ids.size():
		_titulo.text = Objetos.nombre(ids[indice]).to_upper()
		var texto: String = Objetos.descripcion(ids[indice])
		if en_combate and ids[indice] not in Objetos.EN_COMBATE:
			texto += " No sirve en combate."
		_descripcion.text = texto
	else:
		_titulo.text = NOMBRES_BOLSILLO[bolsillo]
		_descripcion.text = TEXTO_VACIO
	# La de los premios tiene tres líneas: en letra chica cabe entera.
	_descripcion.remove_theme_font_override(&"font")
	_descripcion.remove_theme_font_size_override(&"font_size")
	if _descripcion.get_line_count() > 2:
		LetraChica.aplicar(_descripcion)
	# Un nombre largo (LEÑA DE LA TRIBU) taparía la ayuda: entonces la ayuda se aparta.
	var libre: float = _ayuda.size.x - _titulo.get_minimum_size().x - 6.0
	_ayuda.visible = _ayuda.get_minimum_size().x <= libre


## Una liana verde enrollada alrededor del bolsillo abierto, con unas hojitas.
func _dibujar_liana(liana: Control) -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, liana.size).grow(-0.5)
	var puntos: PackedVector2Array = []
	var pasos: int = 60
	var perimetro: float = 2.0 * (r.size.x + r.size.y)
	for i: int in pasos + 1:
		var d: float = perimetro * i / pasos
		var p: Vector2 = _en_borde(r, d)
		var hacia_dentro: Vector2 = (r.get_center() - p).normalized()
		puntos.append(p + hacia_dentro * sin(i * 1.7) * 0.8)
	liana.draw_polyline(puntos, COLOR_LIANA_OSCURA, 2.0)
	liana.draw_polyline(puntos, COLOR_LIANA, 1.0)
	for i: int in 6:
		var p: Vector2 = _en_borde(r, perimetro * (i + 0.3) / 6.0)
		liana.draw_circle(p, 1.3, COLOR_HOJA)


static func _en_borde(r: Rect2, d: float) -> Vector2:
	var arriba: float = r.size.x
	var derecha: float = arriba + r.size.y
	var abajo: float = derecha + r.size.x
	if d <= arriba:
		return r.position + Vector2(d, 0)
	if d <= derecha:
		return r.position + Vector2(r.size.x, d - arriba)
	if d <= abajo:
		return r.position + Vector2(r.size.x - (d - derecha), r.size.y)
	return r.position + Vector2(0, r.size.y - (d - abajo))


func _icono(id: String) -> TextureRect:
	var icono: TextureRect = TextureRect.new()
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ruta: String = RUTA_ICONO % id
	if ResourceLoader.exists(ruta):
		icono.texture = TexturaHD.cargar(ruta)
	icono.size = Vector2(16, 16)
	return icono


func _etiqueta(padre: Node, texto: String, posicion: Vector2) -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	padre.add_child(etiqueta)
	return etiqueta
