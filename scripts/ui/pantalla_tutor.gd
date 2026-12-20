class_name PantallaTutor
extends PantallaAprender
## El tipo raro enseña ataques (Hito 36, el autor): a la izquierda, los ataques que aprende el dino elegido o su
## línea evolutiva (con su tipo), en una lista que se desplaza; a la derecha, lo que hace el señalado (tipo, clase,
## potencia, precisión, PA y efectos), como en PantallaAprender.
## Uso:  var i: int = await PantallaTutor.elegir_ataque(dino, ataques)   # índice en `ataques`, o -1 si vuelve

const FILAS_VISIBLES: int = 6
const Y_LISTA: float = 30.0
const ANCHO_TIPO: float = 34.0
const AYUDA_TUTOR: String = "Z: enseñar   X: atrás"

var _ataques: Array[Movimiento] = []
var _primera: int = 0
var _flecha_arriba: Label
var _flecha_abajo: Label


static func elegir_ataque(dino: DinoInstancia, ataques: Array[Movimiento]) -> int:
	var arbol: SceneTree = Engine.get_main_loop() as SceneTree
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = CAPA
	arbol.root.add_child(capa)
	var pantalla: PantallaTutor = PantallaTutor.new()
	capa.add_child(pantalla)
	pantalla.mostrar_lista(dino, ataques)
	pantalla.modulate.a = 0.0
	pantalla.create_tween().tween_property(pantalla, ^"modulate:a", 1.0, 0.15)
	var elegido: int = await pantalla.esperar()
	var salida: Tween = pantalla.create_tween()
	salida.tween_property(pantalla, ^"modulate:a", 0.0, 0.12)
	await salida.finished
	capa.queue_free()
	return elegido


## Los ataques de la especie del dino y de toda su línea evolutiva (las formas anteriores y las siguientes),
## sin repetir, en el orden en que se aprenden; sin los que ya sabe.
static func ataques_de_linea(dino: DinoInstancia) -> Array[Movimiento]:
	var primera: DinoEspecie = dino.especie
	while Catalogo.preevolucion(primera) != null:
		primera = Catalogo.preevolucion(primera)
	var lista: Array[Movimiento] = []
	var especie: DinoEspecie = primera
	while especie != null:
		for paso: Dictionary in especie.aprendizaje:
			var mov: Movimiento = Catalogo.obtener_movimiento(paso["movimiento"])
			if mov != null and not lista.has(mov) and not dino.sabe(mov):
				lista.append(mov)
		especie = Catalogo.obtener_especie(especie.evoluciona_a) if especie.evoluciona() else null
	return lista


func mostrar_lista(dino: DinoInstancia, ataques: Array[Movimiento]) -> void:
	_dino = dino
	_ataques = ataques
	var color: Color = CartaDino.color_de_tipo(dino.tipo())
	HojaDino._banda(self, Rect2(6, 6, ANCHO_LISTA, 20), color)
	var nombre: Label = HojaDino._etiqueta(self, dino.nombre_mayusculas(), Vector2(10, 9), COLOR_CLARO)
	nombre.size = Vector2(ANCHO_LISTA - 8, 13)
	nombre.clip_text = true
	for i: int in mini(FILAS_VISIBLES, ataques.size()):
		_filas.append(_fila(ataques[i], "", Vector2(6, Y_LISTA + i * ALTO_FILA)))
	_flecha_arriba = HojaDino._etiqueta(self, "▲", Vector2(ANCHO_LISTA - 2, Y_LISTA - 9))
	_flecha_abajo = HojaDino._etiqueta(self, "▼", Vector2(ANCHO_LISTA - 2, Y_LISTA + FILAS_VISIBLES * ALTO_FILA - 4))
	_ayuda = HojaDino._etiqueta(self, Movil.ayuda(AYUDA_TUTOR), Vector2(8, 140))
	_ayuda.modulate.a = 0.65
	_cursor = MenuOpciones.crear_cursor()
	add_child(_cursor)
	_cuadro_apertura = Engine.get_process_frames()
	indice = 0
	_señalar_tutor(0)


## Cada fila lleva, a la derecha y en letra chica, el tipo del ataque (en su color).
func _fila(mov: Movimiento, derecha: String, posicion: Vector2) -> Control:
	var fila: Control = super(mov, derecha, posicion)
	var hueco: float = ANCHO_LISTA - 24.0 - ANCHO_TIPO
	for hijo: Node in fila.get_children():
		if hijo is Label and (hijo as Label).text == mov.nombre:
			var nombre: Label = hijo
			nombre.size.x = hueco
			if _ancho_texto(nombre, mov.nombre) > hueco:
				LetraChica.aplicar(nombre)
				nombre.position.y = 3
	var tipo: Label = HojaDino._etiqueta(fila, "", Vector2(ANCHO_LISTA - ANCHO_TIPO - 3.0, 3))
	LetraChica.aplicar(tipo)
	tipo.clip_text = true
	tipo.size = Vector2(ANCHO_TIPO, 9)
	tipo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tipo.text = mov.tipo.to_upper()
	tipo.add_theme_color_override(&"font_color", CartaDino.color_de_tipo(mov.tipo).darkened(0.3))
	tipo.add_theme_color_override(&"font_shadow_color", Color.TRANSPARENT)
	return fila


## Rehace las filas visibles desde `_primera`.
func _refrescar_filas() -> void:
	for fila: Control in _filas:
		fila.queue_free()
	_filas.clear()
	for i: int in mini(FILAS_VISIBLES, _ataques.size() - _primera):
		var mov: Movimiento = _ataques[_primera + i]
		_filas.append(_fila(mov, "", Vector2(6, Y_LISTA + i * ALTO_FILA)))
	# Las filas nuevas quedan encima del cursor: se sube otra vez.
	if _cursor != null:
		move_child(_cursor, -1)
	_flecha_arriba.visible = _primera > 0
	_flecha_abajo.visible = _primera + FILAS_VISIBLES < _ataques.size()


func _señalar_tutor(nuevo: int) -> void:
	if nuevo != indice:
		Sonido.efecto(&"cursor")
	indice = nuevo
	var antes: int = _primera
	if indice < _primera:
		_primera = indice
	elif indice >= _primera + FILAS_VISIBLES:
		_primera = indice - FILAS_VISIBLES + 1
	if antes != _primera or _filas.is_empty():
		_refrescar_filas()
	_flecha_arriba.visible = _primera > 0
	_flecha_abajo.visible = _primera + FILAS_VISIBLES < _ataques.size()
	var mov: Movimiento = _ataques[indice]
	_mostrar_detalle(mov, "%d" % mov.pa_max)


func _process(_delta: float) -> void:
	if _cursor != null and not _filas.is_empty():
		var fila: int = clampi(indice - _primera, 0, _filas.size() - 1)
		_cursor.position = _filas[fila].position + Vector2(3.0 + MenuOpciones.vaiven_cursor(), 3.0)
	if _resultado != MenuOpciones.SIN_RESULTADO or Engine.get_process_frames() == _cuadro_apertura:
		return
	var ultimo: int = _ataques.size() - 1
	if Input.is_action_just_pressed(&"mover_arriba"):
		_señalar_tutor(indice - 1 if indice > 0 else ultimo)
	elif Input.is_action_just_pressed(&"mover_abajo"):
		_señalar_tutor(indice + 1 if indice < ultimo else 0)
	elif Input.is_action_just_pressed(&"aceptar"):
		Sonido.efecto(&"aceptar")
		_resultado = indice
	elif Input.is_action_just_pressed(&"cancelar"):
		Sonido.efecto(&"cancelar")
		_resultado = -1
