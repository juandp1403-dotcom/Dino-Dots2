class_name PantallaAprender
extends Panel
## Elegir qué ataque olvidar para aprender uno nuevo: a la izquierda los 4 que sabe el dino y,
## aparte, el nuevo que quiere aprender; a la derecha, lo que hace el ataque señalado (tipo, clase,
## potencia, precisión, PA y efectos). Así el jugador compara antes de decidir.
## Uso:  var indice: int = await PantallaAprender.elegir(dino, mov)
##       # 0..3: el ataque que olvida; -1: eligió el nuevo (no aprenderlo) o volvió atrás.

const GRUPO: StringName = &"pantalla_aprender"
const CAPA: int = 21
const ANCHO_LISTA: float = 118.0
const ALTO_FILA: float = 16.0
const Y_FILAS: float = 30.0
const Y_NUEVO: float = 111.0
const RECT_DETALLE: Rect2 = Rect2(128, 6, 106, 148)
const COLOR_CLARO: Color = Color("#FFF6E0")
const COLOR_NUEVO: Color = Color("#F2B33D")
const COLOR_OLVIDO: Color = Color("#E0593A")
const NOMBRE_CATEGORIA: Dictionary[String, String] = {
	Movimiento.CATEGORIA_DANO: "Daño", Movimiento.CATEGORIA_ESTADO: "Estado", Movimiento.CATEGORIA_CURACION: "Curación",
}
const AYUDA_OLVIDAR: String = "Z: olvidar   X: atrás"
const AYUDA_NUEVO: String = "Z: no aprenderlo"

## Para las pruebas: el ataque señalado (4 = el nuevo) y el detalle a la vista.
var indice: int = 0
var detalle: Control
var _dino: DinoInstancia
var _nuevo: Movimiento
var _filas: Array[Control] = []
var _cursor: TextureRect
var _ayuda: Label
var _resultado: int = MenuOpciones.SIN_RESULTADO
var _cuadro_apertura: int = 0
var _tiempo: float = 0.0


## Abre la pantalla encima de todo y espera la elección.
static func elegir(dino: DinoInstancia, mov: Movimiento) -> int:
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = CAPA
	arbol.root.add_child(capa)
	var pantalla: PantallaAprender = PantallaAprender.new()
	capa.add_child(pantalla)
	pantalla.mostrar(dino, mov)
	var tween: Tween = pantalla.create_tween()
	pantalla.modulate.a = 0.0
	tween.tween_property(pantalla, ^"modulate:a", 1.0, 0.15)
	var indice_elegido: int = await pantalla.esperar()
	var salida: Tween = pantalla.create_tween()
	salida.tween_property(pantalla, ^"modulate:a", 0.0, 0.12)
	await salida.finished
	capa.queue_free()
	return indice_elegido


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(240, 160)
	add_to_group(GRUPO)


func mostrar(dino: DinoInstancia, mov: Movimiento) -> void:
	_dino = dino
	_nuevo = mov
	var color: Color = CartaDino.color_de_tipo(dino.tipo())
	HojaDino._banda(self, Rect2(6, 6, ANCHO_LISTA, 20), color)
	var nombre: Label = HojaDino._etiqueta(self, dino.nombre_mayusculas(), Vector2(10, 9), COLOR_CLARO)
	nombre.size = Vector2(ANCHO_LISTA - 36, 13)
	nombre.clip_text = true
	var nivel: Label = HojaDino._etiqueta(self, "Nv%d" % dino.nivel, Vector2(ANCHO_LISTA - 30, 9), COLOR_CLARO)
	nivel.size = Vector2(30, 13)
	nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var ataques: Array[Movimiento] = dino.movimientos()
	for i: int in ataques.size():
		_filas.append(_fila(ataques[i], "%d/%d" % [dino.pa_actuales[i], ataques[i].pa_max], Vector2(6, Y_FILAS + i * ALTO_FILA)))
	var aviso: Label = HojaDino._etiqueta(self, "QUIERE APRENDER", Vector2(10, Y_NUEVO - 15), COLOR_NUEVO.darkened(0.35))
	aviso.modulate.a = 0.9
	# El nuevo, aparte y con marco dorado.
	HojaDino._banda(self, Rect2(4, Y_NUEVO - 2, ANCHO_LISTA + 4, ALTO_FILA + 3), COLOR_NUEVO)
	_filas.append(_fila(mov, "¡NUEVO!", Vector2(6, Y_NUEVO)))

	_ayuda = HojaDino._etiqueta(self, "", Vector2(8, 140))
	_ayuda.modulate.a = 0.65
	_cursor = MenuOpciones.crear_cursor()
	add_child(_cursor)
	_cuadro_apertura = Engine.get_process_frames()
	indice = 0
	_señalar(0)


func esperar() -> int:
	_resultado = MenuOpciones.SIN_RESULTADO
	while _resultado == MenuOpciones.SIN_RESULTADO:
		if not is_inside_tree():
			return -1
		await get_tree().process_frame
	return _resultado


func _fila(mov: Movimiento, derecha: String, posicion: Vector2) -> Control:
	var fila: Panel = Panel.new()
	fila.theme_type_variation = &"Fila"
	fila.position = posicion
	fila.size = Vector2(ANCHO_LISTA, ALTO_FILA - 1.0)
	add_child(fila)
	HojaDino._banda(fila, Rect2(1, 1, 4, ALTO_FILA - 3.0), CartaDino.color_de_tipo(mov.tipo))
	var nombre: Label = HojaDino._etiqueta(fila, mov.nombre, Vector2(20, 1))
	nombre.size = Vector2(ANCHO_LISTA - 62, 13)
	nombre.clip_text = true
	var pa: Label = HojaDino._etiqueta(fila, derecha, Vector2(ANCHO_LISTA - 44, 1))
	pa.size = Vector2(40, 13)
	pa.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return fila


func _process(delta: float) -> void:
	_tiempo += delta
	# El marco del nuevo brilla despacio; el ataque que se olvidaría se tiñe.
	var brillo: float = 0.5 + 0.5 * sin(_tiempo * 4.0)
	_filas[-1].modulate = Color.WHITE.lerp(Color(1.12, 1.05, 0.85), brillo)
	for i: int in _filas.size() - 1:
		_filas[i].modulate = Color.WHITE.lerp(COLOR_OLVIDO.lightened(0.45), 0.35 + 0.15 * brillo) if i == indice else Color.WHITE
	if _cursor != null:
		_cursor.position = _filas[indice].position + Vector2(3.0 + MenuOpciones.vaiven_cursor(), 3.0)
	if _resultado != MenuOpciones.SIN_RESULTADO or Engine.get_process_frames() == _cuadro_apertura:
		return
	var ultimo: int = _filas.size() - 1
	if Input.is_action_just_pressed(&"mover_arriba"):
		_señalar(indice - 1 if indice > 0 else ultimo)
	elif Input.is_action_just_pressed(&"mover_abajo"):
		_señalar(indice + 1 if indice < ultimo else 0)
	elif Input.is_action_just_pressed(&"aceptar"):
		Sonido.efecto(&"aceptar")
		_resultado = indice if indice < ultimo else -1
	elif Input.is_action_just_pressed(&"cancelar"):
		Sonido.efecto(&"cancelar")
		_resultado = -1


func _señalar(nuevo: int) -> void:
	if nuevo != indice:
		Sonido.efecto(&"cursor")
	indice = nuevo
	var es_nuevo: bool = indice == _filas.size() - 1
	_ayuda.text = Movil.ayuda(AYUDA_NUEVO if es_nuevo else AYUDA_OLVIDAR)
	var mov: Movimiento = _nuevo if es_nuevo else _dino.movimientos()[indice]
	var pa: String = ("%d" % mov.pa_max) if es_nuevo else "%d/%d" % [_dino.pa_actuales[indice], mov.pa_max]
	_mostrar_detalle(mov, pa)


## Qué hace el ataque señalado, como en la hoja del dino.
func _mostrar_detalle(mov: Movimiento, pa: String) -> void:
	if detalle != null:
		detalle.queue_free()
	detalle = Panel.new()
	detalle.position = RECT_DETALLE.position
	detalle.size = RECT_DETALLE.size
	add_child(detalle)
	var ancho: float = RECT_DETALLE.size.x
	HojaDino._banda(detalle, Rect2(5, 5, ancho - 10, 15), CartaDino.color_de_tipo(mov.tipo))
	var titulo: Label = HojaDino._etiqueta(detalle, mov.nombre.to_upper(), Vector2(8, 6), COLOR_CLARO)
	titulo.size = Vector2(ancho - 16, 13)
	titulo.clip_text = true
	HojaDino.insignia(detalle, mov.tipo, Vector2(6, 23), 46)
	HojaDino._etiqueta(detalle, NOMBRE_CATEGORIA.get(mov.categoria, mov.categoria), Vector2(56, 22))
	HojaDino._etiqueta(detalle, "Potencia %s" % (str(mov.potencia) if mov.potencia > 0 else "--"), Vector2(7, 37))
	HojaDino._etiqueta(detalle, "Precisión %d" % mov.precision, Vector2(7, 50))
	HojaDino._etiqueta(detalle, "PA %s" % pa, Vector2(7, 63))
	# Primero el ajuste de línea y el tamaño; después el texto (si no, la etiqueta crece a lo ancho).
	var efecto: Label = HojaDino._etiqueta(detalle, "", Vector2(7, 79))
	efecto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	efecto.clip_text = true
	efecto.size = Vector2(ancho - 14, RECT_DETALLE.size.y - 84)
	efecto.text = mov.describir()
