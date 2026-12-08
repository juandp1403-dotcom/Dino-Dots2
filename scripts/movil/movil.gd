extends Node
## Autoload Movil. Solo actúa en Android (y en cualquier exportación "mobile"): en PC y en la web
## se queda inactivo y el juego funciona exactamente igual que sin él.
## El juego (240x160) corre dentro de un SubViewport que se dibuja a un múltiplo entero de su
## tamaño, cercano a la resolución real del teléfono, y se muestra a pantalla completa (lo más
## grande que cabe sin recortar nada): píxeles nítidos y parejos en cualquier pantalla. El espacio que sobra a los lados se llena con el mismo juego, desenfocado.
## Encima van los controles táctiles semitransparentes, como en un emulador de GBA.
## En vertical el juego va arriba y los controles debajo. Con un mando, los controles se esconden.

const TAMANO_JUEGO: Vector2i = Vector2i(240, 160)
const ESCENA_INICIAL: String = "res://scenes/ui/titulo.tscn"
const TECLAS_MOVIL: Dictionary = {"Z": "A", "X": "B", "Esc": "START", "Flechas": "Cruceta"}
const COLOR_FONDO: Color = Color("#1A110A")
## Tope del múltiplo de dibujo (12 x 240 = 2880 px de ancho: tabletas grandes).
const MULTIPLO_MAXIMO: int = 12
## Escalado nítido: cada píxel del juego mide lo mismo; solo se suaviza el borde entre dos.
const SHADER_NITIDO: String = """
shader_type canvas_item;
void fragment() {
	vec2 tam = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 p = UV * tam;
	vec2 ancho = max(fwidth(p), vec2(0.0001));
	vec2 f = fract(p);
	vec2 q = floor(p) + clamp((f - 0.5) / ancho + 0.5, 0.0, 1.0);
	COLOR = texture(TEXTURE, q / tam);
}
"""
## Fondo: el mismo juego, ampliado, desenfocado y oscurecido.
const SHADER_FONDO: String = """
shader_type canvas_item;
uniform float radio = 0.035;
uniform float brillo = 0.38;
void fragment() {
	vec4 suma = vec4(0.0);
	float total = 0.0;
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			float peso = 1.0 / (1.0 + float(x * x + y * y));
			suma += texture(TEXTURE, UV + vec2(float(x), float(y)) * radio / 3.0) * peso;
			total += peso;
		}
	}
	COLOR = vec4((suma / total).rgb * brillo, 1.0);
}
"""

## Donde se dibuja el juego. Transicion y Dialogo viven aquí dentro.
var pantalla: SubViewport
var _fondo: ColorRect
var _vista: TextureRect
var _material_nitido: ShaderMaterial
var _ambiente: TextureRect
var _controles: ControlesTactiles
var _escena: Node = null
## Dinos "finos" en pantalla (en móvil ya no cambia nada: siempre se dibuja a alta resolución).
var _detalle: bool = false
var _rect_juego: Rect2 = Rect2()
## true solo en el celular: la pantalla del juego, los controles táctiles y los textos de ayuda.
var activo: bool = false


func _ready() -> void:
	activo = OS.has_feature("mobile")
	if not activo:
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().quit_on_go_back = false
	var ventana: Window = get_window()
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	ventana.size_changed.connect(_reacomodar)
	_montar.call_deferred()


func _montar() -> void:
	var raiz: Window = get_tree().root

	_fondo = ColorRect.new()
	_fondo.color = COLOR_FONDO
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(_fondo)

	pantalla = SubViewport.new()
	pantalla.name = "Pantalla"
	pantalla.size = TAMANO_JUEGO
	pantalla.transparent_bg = false
	pantalla.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	pantalla.snap_2d_transforms_to_pixel = true
	pantalla.snap_2d_vertices_to_pixel = true
	pantalla.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	pantalla.audio_listener_enable_2d = true
	_fondo.add_child(pantalla)

	# Copia de 240x160 del juego para el fondo desenfocado: tomar el centro de cada bloque de la
	# pantalla en alta resolución da los píxeles originales, y el desenfoque queda suave (sin bloques).
	var copia: SubViewport = SubViewport.new()
	copia.name = "CopiaFondo"
	copia.size = TAMANO_JUEGO
	copia.transparent_bg = false
	copia.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	copia.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var reducida: TextureRect = TextureRect.new()
	reducida.texture = pantalla.get_texture()
	reducida.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	reducida.stretch_mode = TextureRect.STRETCH_SCALE
	reducida.size = Vector2(TAMANO_JUEGO)
	reducida.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	copia.add_child(reducida)
	_fondo.add_child(copia)

	_ambiente = TextureRect.new()
	_ambiente.texture = copia.get_texture()
	_ambiente.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ambiente.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ambiente.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_ambiente.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ambiente.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ambiente.material = _material(SHADER_FONDO)
	_fondo.add_child(_ambiente)

	_vista = TextureRect.new()
	_vista.texture = pantalla.get_texture()
	_vista.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_material_nitido = _material(SHADER_NITIDO)
	_vista.material = _material_nitido
	_vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vista.stretch_mode = TextureRect.STRETCH_SCALE
	_vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondo.add_child(_vista)

	_controles = ControlesTactiles.new()
	_controles.set_anchors_preset(Control.PRESET_FULL_RECT)
	_controles.visibilidad_cambiada.connect(_reacomodar)
	_fondo.add_child(_controles)

	# Los autoloads que dibujan (fundidos y diálogos) pasan a la pantalla del juego.
	for nombre: String in ["Transicion", "Dialogo"]:
		var nodo: Node = raiz.get_node_or_null(nombre)
		if nodo != null:
			nodo.reparent(pantalla, false)

	# La escena con la que arrancó Godot pasa a la pantalla del juego. Si es la de arranque
	# (export Android), solo servía para esperar a que todo esté listo: entra el título.
	var inicial: String = ESCENA_INICIAL
	var arranque: Node = get_tree().current_scene
	if arranque != null:
		if not arranque.scene_file_path.begins_with("res://scenes/movil/") and not arranque.scene_file_path.is_empty():
			inicial = arranque.scene_file_path
		arranque.queue_free()

	_reacomodar()
	cambiar_escena(inicial)


## Sustituye a get_tree().change_scene_to_file(): en el celular, la escena nueva entra en la
## pantalla del juego.
func cambiar_escena(ruta: String) -> Error:
	if not activo:
		return get_tree().change_scene_to_file(ruta)
	var empacada: PackedScene = ResourceLoader.load(ruta) as PackedScene
	if empacada == null:
		return ERR_CANT_OPEN
	var nueva: Node = empacada.instantiate()
	if nueva == null:
		return ERR_CANT_CREATE
	_poner_escena.call_deferred(nueva)
	return OK


## Sustituye a get_tree().current_scene.
func escena_actual() -> Node:
	if not activo:
		return get_tree().current_scene
	return _escena if is_instance_valid(_escena) else null


func _poner_escena(nueva: Node) -> void:
	if is_instance_valid(_escena):
		pantalla.remove_child(_escena)
		_escena.queue_free()
	_escena = nueva
	pantalla.add_child(nueva)


## La tecla que se ve en los textos de ayuda: la del teclado en PC y la del botón en el celular
## (Z → A, X → B, Esc → START, Flechas → Cruceta).
func tecla(en_pc: String) -> String:
	if not activo:
		return en_pc
	return TECLAS_MOVIL.get(en_pc, en_pc)


## Un texto de ayuda ("Z: seguir   Esc: saltar") con las teclas del celular si hace falta.
func ayuda(texto: String) -> String:
	if not activo:
		return texto
	for pc: String in TECLAS_MOVIL:
		texto = texto.replace(pc + ":", TECLAS_MOVIL[pc] + ":").replace("(" + pc + ")", "(" + TECLAS_MOVIL[pc] + ")")
	return texto


## Lo llama DinoFino. En móvil el juego ya se dibuja siempre a alta resolución, así que solo se anota.
func detalle(encendido: bool) -> void:
	_detalle = encendido


func _reacomodar() -> void:
	if _fondo == null:
		return
	var tamano: Vector2 = Vector2(get_window().size)
	var seguro: Rect2 = _area_segura(tamano)
	var con_controles: bool = _controles.visible
	var vertical: bool = tamano.y > tamano.x

	var escala: float
	var origen: Vector2
	if vertical and con_controles:
		# Juego arriba a todo lo ancho; los controles, debajo.
		escala = minf(seguro.size.x / TAMANO_JUEGO.x, seguro.size.y * 0.55 / TAMANO_JUEGO.y)
		origen = Vector2(seguro.position.x + (seguro.size.x - TAMANO_JUEGO.x * escala) / 2.0, seguro.position.y)
	else:
		var columna: float = _controles.ancho_columna(seguro) if con_controles else 0.0
		if columna > 0.0:
			# Tableta: el juego deja una columna libre a cada lado para los controles.
			escala = minf((seguro.size.x - columna * 2.0) / TAMANO_JUEGO.x, seguro.size.y / TAMANO_JUEGO.y)
			origen = seguro.position + (seguro.size - Vector2(TAMANO_JUEGO) * escala) / 2.0
		else:
			# Celular: lo más grande que cabe sin recortar; los controles van en las franjas o encima.
			escala = minf(tamano.x / TAMANO_JUEGO.x, tamano.y / TAMANO_JUEGO.y)
			origen = (tamano - Vector2(TAMANO_JUEGO) * escala) / 2.0

	_rect_juego = Rect2(origen.round(), (Vector2(TAMANO_JUEGO) * escala).round())
	_vista.position = _rect_juego.position
	_vista.size = _rect_juego.size
	_controles.acomodar(tamano, seguro, _rect_juego, vertical)
	_ajustar_resolucion()


func _material(codigo: String) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = codigo
	return material


## El juego siempre se dibuja a alta resolución: un múltiplo ENTERO de 240x160 (cada píxel del juego
## es un bloque exacto de N x N), igual o un poco mayor que el hueco en pantalla. Así los píxeles
## quedan parejos y nítidos, los textos y bordes no se emborronan, y lo que se mueve, rota o se
## achica (dinos finos, ataques, cámara) se ve con detalle. Del múltiplo al tamaño final solo
## hay un ajuste mínimo (menos de un píxel de la pantalla por bloque).
func _ajustar_resolucion() -> void:
	if pantalla == null:
		return
	var multiplo: int = _multiplo()
	if multiplo > 1:
		pantalla.size = TAMANO_JUEGO * multiplo
		pantalla.size_2d_override = TAMANO_JUEGO
		pantalla.size_2d_override_stretch = true
		# Reducir un poco con filtro lineal ya es nítido; el shader solo hace falta al ampliar.
		_vista.material = null if pantalla.size.x >= int(_rect_juego.size.x) else _material_nitido
	else:
		pantalla.size = TAMANO_JUEGO
		pantalla.size_2d_override = Vector2i.ZERO
		pantalla.size_2d_override_stretch = false
		_vista.material = _material_nitido


## El múltiplo entero de 240x160 más pequeño que cubre el hueco del juego en pantalla.
func _multiplo() -> int:
	if _rect_juego.size.x <= 0.0:
		return 1
	var escala: float = maxf(_rect_juego.size.x / TAMANO_JUEGO.x, _rect_juego.size.y / TAMANO_JUEGO.y)
	return clampi(ceili(escala - 0.02), 1, MULTIPLO_MAXIMO)


## La parte de la ventana libre de muescas y bordes redondeados.
func _area_segura(tamano: Vector2) -> Rect2:
	var completa: Rect2 = Rect2(Vector2.ZERO, tamano)
	var segura: Rect2i = DisplayServer.get_display_safe_area()
	if segura.size.x <= 0 or segura.size.y <= 0:
		return completa
	var local: Rect2 = Rect2(Vector2(segura.position - get_window().position), Vector2(segura.size))
	var recorte: Rect2 = local.intersection(completa)
	return recorte if recorte.size.x > tamano.x * 0.5 and recorte.size.y > tamano.y * 0.5 else completa


func _notification(que: int) -> void:
	if not activo:
		return
	match que:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# El botón "atrás" de Android hace de B.
			if _controles != null:
				_controles.pulsar_breve(&"cancelar")
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if _controles != null:
				_controles.soltar_todo()
