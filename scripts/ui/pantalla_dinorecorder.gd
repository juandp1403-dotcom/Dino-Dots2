class_name PantallaDinorecorder
extends Control
## La Dinorecorder (GDD 6.3.3, interfaz.md 6, imagen "Idea DinoRecorder" del autor): un libro abierto
## con tapas de madera, hojas de pergamino y anillas de cuerda. Una hoja por dino, en el orden de su
## número (cada evolución detrás de su dino).
## - Página izquierda: número, nombre, frase, tipo en huesos, el dibujo en su marco y altura y peso.
## - Página derecha: NOTAS DE CAMPO (hábitat, dieta y biología).
## Si solo se ha visto, el dibujo es un boceto a lápiz sin color y las notas están por escribir.
## Si se ha capturado, el dibujo sale a color, con su paisaje, y se llenan los datos.
## Los textos salen de data/dinorecorder.json (generado desde dinorecorder.md de la sesión de diseño).
## Uso:  var libro: PantallaDinorecorder = PantallaDinorecorder.new(); padre.add_child(libro)
##       await libro.abrir()

signal cerrada

const RUTA_DATOS: String = "res://data/dinorecorder.json"
const RUTA_FONDO: String = "res://assets/sprites/ui/combate_%s.png"
## El paisaje detrás del dibujo, por la zona que dice su hábitat (el primero que aparezca).
const FONDOS_POR_ZONA: Array[Array] = [
	["glaciar", "glaciar"], ["colmillo", "colmillo"], ["barranco", "barranco"], ["tundra", "tundra"],
	["volc", "nivel_3_ladera"], ["desiert", "nivel_2_tesos"], ["bosque", "nivel_1_guanaco"],
	["río", "colmillo"], ["rio", "colmillo"], ["pantano", "nivel_1_guanaco"],
]
const FONDO_POR_DEFECTO: String = "tundra"
## La parte del fondo de combate que se ve en el marco: alrededor de la plataforma del rival.
const CENTRO_PAISAJE: Vector2 = Vector2(186, 54)
const COLOR_ROCA: Color = Color("#2E241D")
const COLOR_PAPEL: Color = Color("#F3E6C6")
const COLOR_PAPEL_BORDE: Color = Color("#B79C6E")
const COLOR_PAPEL_SOMBRA: Color = Color("#DCC9A0")
const COLOR_TINTA: Color = Color("#3A2A1C")
const COLOR_TINTA_SUAVE: Color = Color("#7A664E")
const COLOR_TITULO_NOTA: Color = Color("#8A5A2E")
const COLOR_SELLO: Color = Color("#A8402C")
const COLOR_CUERDA: Color = Color("#9A6A3A")
const COLOR_CUERDA_OSCURA: Color = Color("#4E3420")
const PAGINA_IZQUIERDA: Rect2 = Rect2(9, 22, 108, 128)
const PAGINA_DERECHA: Rect2 = Rect2(123, 22, 108, 128)
const RECT_MARCO: Rect2 = Rect2(12, 59, 102, 58)
## Hasta este ancho, el nombre va al doble (escala entera: a 1,5 la letra pixel se deformaba).
const ANCHO_NOMBRE_GRANDE: float = 98.0
## Hasta dónde puede bajar el texto de la página derecha.
const FONDO_NOTAS: float = 148.5
const ALTO_LINEA: float = LetraChica.ALTO_LINEA
## `_texto(…, LETRA_PEQUENA)`: la letra chica (LetraChica), dibujada a su tamaño. Antes era la normal al 75 %,
## que solo era nítida a ×4: en pantalla completa (×6) se deformaba.
const LETRA_PEQUENA: float = 0.75
const SALTO_RAPIDO: int = 10
const TEXTO_SIN_NOTAS: String = "Sin anotar. Captúralo para saber más."
const TEXTO_NO_VISTO: String = "Todavía no has visto este dino."
const AYUDA: String = "Z: grito  X: volver  Flechas: página"

## Para las pruebas: el número de la hoja abierta (1…).
var numero: int = 1
var _especies: Array[DinoEspecie] = []
var _datos: Dictionary = {}
var _hoja: Control
var _contador: Label
var _cuadro_apertura: int = 0
var _abierta: bool = false


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(240, 160)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_especies = especies_en_orden()
	_datos = cargar_datos()
	_construir_libro()


## Todas las especies, por su número.
static func especies_en_orden() -> Array[DinoEspecie]:
	var lista: Array[DinoEspecie] = []
	for id: StringName in Catalogo.ids_especies():
		lista.append(Catalogo.obtener_especie(id))
	lista.sort_custom(func(a: DinoEspecie, b: DinoEspecie) -> bool: return a.numero < b.numero)
	return lista


## {id: {frase, altura, peso, habitat, dieta, biologia}}; vacío si aún no hay textos.
static func cargar_datos() -> Dictionary:
	if not FileAccess.file_exists(RUTA_DATOS):
		return {}
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(RUTA_DATOS))
	return datos if datos is Dictionary else {}


## Abre el libro en la primera hoja vista (o en `p_numero`) y espera a que se cierre.
func abrir(p_numero: int = -1) -> void:
	numero = p_numero if p_numero > 0 else _primera_vista()
	_mostrar_hoja()
	_cuadro_apertura = Engine.get_process_frames()
	_abierta = true
	Sonido.efecto(&"menu")
	await cerrada


func esta_abierta() -> bool:
	return _abierta


func _primera_vista() -> int:
	for especie: DinoEspecie in _especies:
		if EstadoJuego.dino_visto(especie.id):
			return especie.numero
	return 1


func _process(_delta: float) -> void:
	if not _abierta or Engine.get_process_frames() == _cuadro_apertura:
		return
	var nuevo: int = numero
	if Input.is_action_just_pressed(&"mover_derecha"):
		nuevo += 1
	elif Input.is_action_just_pressed(&"mover_izquierda"):
		nuevo -= 1
	elif Input.is_action_just_pressed(&"mover_abajo"):
		nuevo += SALTO_RAPIDO
	elif Input.is_action_just_pressed(&"mover_arriba"):
		nuevo -= SALTO_RAPIDO
	elif Input.is_action_just_pressed(&"aceptar"):
		var especie: DinoEspecie = _especies[numero - 1]
		if EstadoJuego.dino_visto(especie.id):
			Sonido.callar_gritos()
			Sonido.grito(especie.id)
	elif Input.is_action_just_pressed(&"cancelar"):
		Sonido.efecto(&"cancelar")
		_abierta = false
		cerrada.emit()
		return
	nuevo = wrapi(nuevo, 1, _especies.size() + 1)
	if nuevo != numero:
		numero = nuevo
		Sonido.efecto(&"cursor")
		_mostrar_hoja()


# ------------------------------------------------------------------ el libro (lo que no cambia)

func _construir_libro() -> void:
	var roca: ColorRect = ColorRect.new()
	roca.color = COLOR_ROCA
	roca.size = size
	add_child(roca)
	# Las tapas de madera y las dos hojas de pergamino.
	var tapas: Panel = Panel.new()
	tapas.theme_type_variation = &"Tabla"
	tapas.position = Vector2(2, 12)
	tapas.size = Vector2(236, 146)
	add_child(tapas)
	for pagina: Rect2 in [PAGINA_IZQUIERDA, PAGINA_DERECHA]:
		var hoja: Panel = Panel.new()
		hoja.position = pagina.position
		hoja.size = pagina.size
		hoja.add_theme_stylebox_override(&"panel", _papel())
		add_child(hoja)
	# Anillas de cuerda en el lomo.
	var anillas: Control = Control.new()
	anillas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anillas.size = size
	anillas.draw.connect(_dibujar_anillas.bind(anillas))
	add_child(anillas)
	# El título y el número, en tablillas.
	var titulo: Panel = _tablilla(Rect2(4, 2, 92, 18))
	_texto(titulo, "DINORECORDER", Vector2(6, 2), &"TextoTabla")
	var paginas: Panel = _tablilla(Rect2(160, 2, 76, 18))
	var izquierda: TextureRect = MenuOpciones.crear_cursor(0.6)
	izquierda.flip_h = true
	izquierda.position = Vector2(4, 6)
	paginas.add_child(izquierda)
	var derecha: TextureRect = MenuOpciones.crear_cursor(0.6)
	derecha.position = Vector2(64, 6)
	paginas.add_child(derecha)
	_contador = _texto(paginas, "", Vector2(14, 2), &"TextoTabla")
	_contador.size = Vector2(48, 13)
	_contador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Abajo, en la madera: cuántos se han visto y capturado, y las teclas.
	var cuenta: Label = _texto(self, "Vistos %d  Capturados %d" % [EstadoJuego.dinos_vistos.size(), EstadoJuego.dinos_capturados.size()],
			Vector2(10, 149), &"TextoTabla", LETRA_PEQUENA)
	cuenta.name = &"Cuenta"
	var ayuda: Label = _texto(self, Movil.ayuda(AYUDA), Vector2(232, 149), &"TextoTabla", LETRA_PEQUENA)
	ayuda.size.x = 160
	ayuda.position.x = 232 - 160
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hoja = Control.new()
	_hoja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hoja.size = size
	add_child(_hoja)


func _papel() -> StyleBoxFlat:
	var papel: StyleBoxFlat = StyleBoxFlat.new()
	papel.bg_color = COLOR_PAPEL
	papel.border_color = COLOR_PAPEL_BORDE
	papel.set_border_width_all(1)
	papel.shadow_color = Color(0, 0, 0, 0.25)
	papel.shadow_size = 1
	papel.shadow_offset = Vector2(1, 1)
	return papel


func _dibujar_anillas(lienzo: Control) -> void:
	# El pliegue entre las hojas.
	lienzo.draw_line(Vector2(120, 23), Vector2(120, 149), COLOR_PAPEL_SOMBRA, 2.0)
	for i: int in 7:
		var y: float = 32.0 + i * 18.0
		var centro: Vector2 = Vector2(120, y)
		var puntos: PackedVector2Array = []
		for k: int in 13:
			var a: float = TAU * k / 12.0
			puntos.append(centro + Vector2(cos(a) * 5.0, sin(a) * 2.2))
		lienzo.draw_polyline(puntos, COLOR_CUERDA_OSCURA, 2.0)
		lienzo.draw_polyline(puntos, COLOR_CUERDA, 1.0)


# ------------------------------------------------------------------ una hoja

func _mostrar_hoja() -> void:
	for hijo: Node in _hoja.get_children():
		hijo.queue_free()
	var especie: DinoEspecie = _especies[numero - 1]
	_contador.text = "%03d/%03d" % [numero, _especies.size()]
	var visto: bool = EstadoJuego.dino_visto(especie.id)
	var capturado: bool = EstadoJuego.dino_capturado(especie.id)
	var notas: Dictionary = _datos.get(String(especie.id), {})
	var x: float = PAGINA_IZQUIERDA.position.x + 5.0
	_texto(_hoja, "No. %03d" % numero, Vector2(x, 24), &"", LETRA_PEQUENA, COLOR_TINTA_SUAVE)
	if capturado:
		# El sello de capturado: la palabra en tinta roja dentro de un recuadro.
		var sello: Label = _texto(_hoja, "CAPTURADO", Vector2.ZERO, &"", LETRA_PEQUENA, COLOR_SELLO)
		var caja: StyleBoxFlat = StyleBoxFlat.new()
		caja.draw_center = false
		caja.border_color = COLOR_SELLO
		caja.set_border_width_all(1)
		caja.content_margin_left = 3
		caja.content_margin_right = 2
		sello.add_theme_stylebox_override(&"normal", caja)
		sello.position = Vector2(PAGINA_IZQUIERDA.end.x - 5 - sello.get_combined_minimum_size().x, 23)
	var nombre: Label = _texto(_hoja, especie.nombre.to_upper() if visto else "???", Vector2(x, 33), &"", 1.0, COLOR_TINTA)
	if _ancho(nombre) * 2.0 <= ANCHO_NOMBRE_GRANDE:
		nombre.scale = Vector2(2, 2)   # debajo del sello de CAPTURADO y encima de la frase
		nombre.position.y -= 1.0
	var frase: String = String(notas.get("frase", "")) if capturado else ""
	_texto(_hoja, frase, Vector2(x, 50), &"", LETRA_PEQUENA, COLOR_TINTA_SUAVE)
	_dibujo(especie, visto, capturado, notas)
	if visto:
		var hx: float = x - 2.0
		for tipo: String in especie.tipos():
			var hueso: HuesoTipo = HuesoTipo.new(tipo)
			hueso.position = Vector2(hx, RECT_MARCO.end.y + 2)
			_hoja.add_child(hueso)
			hx += hueso.size.x + 2.0
	var medidas: String = "Alt. %s   Peso %s" % [notas.get("altura", "?"), notas.get("peso", "?")] if capturado else "Alt. ?   Peso ?"
	_texto(_hoja, medidas, Vector2(x, RECT_MARCO.end.y + 16), &"", LETRA_PEQUENA, COLOR_TINTA)
	_notas(especie, visto, capturado, notas)


## El dibujo en su marco de ramas: a color sobre su paisaje (capturado), a lápiz (visto) o vacío.
func _dibujo(especie: DinoEspecie, visto: bool, capturado: bool, notas: Dictionary) -> void:
	var marco: Panel = Panel.new()
	marco.theme_type_variation = &"Tabla"
	marco.position = RECT_MARCO.position
	marco.size = RECT_MARCO.size
	_hoja.add_child(marco)
	var interior: Rect2 = Rect2(Vector2(6, 6), RECT_MARCO.size - Vector2(12, 12))
	var lienzo: Control = Control.new()
	lienzo.position = interior.position
	lienzo.size = interior.size
	lienzo.clip_contents = true
	marco.add_child(lienzo)
	if capturado:
		var paisaje: TextureRect = TextureRect.new()
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = load(RUTA_FONDO % _zona(String(notas.get("habitat", ""))))
		atlas.region = Rect2((CENTRO_PAISAJE - interior.size / 2.0).round(), interior.size)
		paisaje.texture = atlas
		lienzo.add_child(paisaje)
	else:
		var papel: ColorRect = ColorRect.new()
		papel.color = COLOR_PAPEL
		papel.size = interior.size
		lienzo.add_child(papel)
	if not visto:
		var duda: Label = _texto(lienzo, "?", Vector2.ZERO, &"", 2.0, COLOR_PAPEL_BORDE)
		duda.position = ((interior.size - Vector2(_ancho(duda), 13) * 2.0) / 2.0).round()
		return
	var textura: Texture2D = especie.sprite_frente
	if textura == null:
		return
	var dino: TextureRect = TextureRect.new()
	dino.texture = textura
	dino.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dino.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dino.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var tam: Vector2 = textura.get_size()
	var escala: float = minf(1.0, minf((interior.size.x - 6.0) / tam.x, (interior.size.y - 4.0) / tam.y))
	dino.size = (tam * escala).round()
	# Apoyado sobre la plataforma del paisaje (o abajo del papel, si es un boceto).
	dino.position = Vector2(roundf((interior.size.x - dino.size.x) / 2.0), interior.size.y - dino.size.y - (6.0 if capturado else 3.0))
	if not capturado:
		# El paso del lápiz, en la medida de la pantalla (unos 2 píxeles reales a ×4), sea HD o no.
		dino.material = Boceto.material(Vector2(2.0, 2.0) / (dino.size * 4.0))
	lienzo.add_child(dino)


func _notas(especie: DinoEspecie, visto: bool, capturado: bool, notas: Dictionary) -> void:
	var x: float = PAGINA_DERECHA.position.x + 5.0
	var ancho: float = PAGINA_DERECHA.size.x - 10.0
	var titulo: Label = _texto(_hoja, "NOTAS DE CAMPO", Vector2(x, 24), &"", 1.0, COLOR_TINTA)
	titulo.size.x = ancho
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var raya: ColorRect = ColorRect.new()
	raya.color = COLOR_TINTA_SUAVE
	raya.position = Vector2(x + 10, 37)
	raya.size = Vector2(ancho - 20, 1)
	_hoja.add_child(raya)
	if not visto:
		_parrafo(TEXTO_NO_VISTO, Vector2(x, 46), ancho, 4)
		return
	if not capturado or notas.is_empty():
		_parrafo(TEXTO_SIN_NOTAS, Vector2(x, 46), ancho, 4)
		return
	var y: float = 40.0
	for apartado: Array in [["HÁBITAT", "habitat", 2], ["DIETA", "dieta", 2], ["BIOLOGÍA", "biologia", 0]]:
		_texto(_hoja, apartado[0], Vector2(x, y), &"", LETRA_PEQUENA, COLOR_TITULO_NOTA)
		y += 9.0
		# La biología usa todo lo que quede de página.
		var maximo: int = apartado[2] if apartado[2] > 0 else int((FONDO_NOTAS - y) / ALTO_LINEA)
		var lineas: int = _parrafo(String(notas.get(apartado[1], "")), Vector2(x, y), ancho, maximo)
		y += lineas * ALTO_LINEA + 1.0


## Un texto en letra pequeña que se parte en líneas; devuelve cuántas ocupó (hasta `maximo`).
func _parrafo(texto: String, posicion: Vector2, ancho: float, maximo: int) -> int:
	var etiqueta: Label = _texto(_hoja, "", posicion, &"", LETRA_PEQUENA, COLOR_TINTA)
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.clip_text = true
	etiqueta.max_lines_visible = maximo
	etiqueta.size = Vector2(ancho, ALTO_LINEA * maximo)
	etiqueta.text = texto
	return clampi(etiqueta.get_line_count(), 1, maximo)


func _zona(habitat: String) -> String:
	var texto: String = habitat.to_lower()
	for par: Array in FONDOS_POR_ZONA:
		if par[0] in texto and ResourceLoader.exists(RUTA_FONDO % par[1]):
			return par[1]
	return FONDO_POR_DEFECTO


func _tablilla(rect: Rect2) -> Panel:
	var tablilla: Panel = Panel.new()
	tablilla.theme_type_variation = &"Tablon"
	tablilla.position = rect.position
	tablilla.size = rect.size
	add_child(tablilla)
	return tablilla


func _texto(padre: Node, texto: String, posicion: Vector2, variacion: StringName = &"", escala: float = 1.0,
		color: Color = Color.TRANSPARENT) -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	etiqueta.theme_type_variation = variacion
	if color.a > 0.0:
		etiqueta.add_theme_color_override(&"font_color", color)
		etiqueta.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0))
	if escala == LETRA_PEQUENA:
		LetraChica.aplicar(etiqueta)
	else:
		etiqueta.scale = Vector2(escala, escala)
	padre.add_child(etiqueta)
	return etiqueta


static func _ancho(etiqueta: Label) -> float:
	return etiqueta.get_theme_font(&"font").get_string_size(etiqueta.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			etiqueta.get_theme_font_size(&"font_size")).x


## El tipo dentro de un hueso (interfaz.md 1: etiquetas de tipo): el hueso crema y, dentro, la placa
## del color del tipo con su nombre.
class HuesoTipo:
	extends Control

	const COLOR_HUESO: Color = Color("#EFE3C8")
	const COLOR_HUESO_SOMBRA: Color = Color("#BCA984")
	const COLOR_BORDE: Color = Color("#3A2A1C")
	var _tipo: String

	func _init(tipo: String) -> void:
		_tipo = tipo
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var texto: Label = Label.new()
		texto.text = tipo
		texto.theme_type_variation = &"TextoTabla"
		LetraChica.aplicar(texto)
		add_child(texto)
		# La placa a la medida del nombre del tipo, con 3 píxeles de aire a cada lado.
		var ancho: float = LetraChica.ancho(tipo) + 6.0
		size = Vector2(maxf(ancho, 26.0) + 12.0, 12)
		texto.size = Vector2(size.x - 12.0, 10)
		texto.position = Vector2(6, 1)
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	func _draw() -> void:
		# Las cabezas del hueso (dos bultos a cada lado) y la caña.
		for x: float in [3.0, size.x - 3.0]:
			for y: float in [3.0, size.y - 3.0]:
				draw_circle(Vector2(x, y), 3.5, COLOR_BORDE)
		draw_rect(Rect2(3, 2, size.x - 6, size.y - 4), COLOR_BORDE)
		for x: float in [3.0, size.x - 3.0]:
			for y: float in [3.0, size.y - 3.0]:
				draw_circle(Vector2(x, y), 2.5, COLOR_HUESO)
		draw_rect(Rect2(3, 3, size.x - 6, size.y - 6), COLOR_HUESO)
		draw_rect(Rect2(4, size.y - 4, size.x - 8, 1), COLOR_HUESO_SOMBRA)
		var color: Color = CartaDino.color_de_tipo(_tipo)
		draw_rect(Rect2(6, 2, size.x - 12, size.y - 4), COLOR_BORDE)
		draw_rect(Rect2(7, 3, size.x - 14, size.y - 6), color)


## El boceto a lápiz (GDD 6.3.3): el dibujo sin color, con los bordes marcados en grafito sobre el papel.
class Boceto:
	const CODIGO: String = """
shader_type canvas_item;
uniform vec3 papel = vec3(0.953, 0.902, 0.776);
uniform vec3 grafito = vec3(0.23, 0.2, 0.18);
uniform vec2 paso = vec2(0.01);

// La luz de un punto (blanco donde no hay dibujo).
float luz(vec4 c) {
	return mix(1.0, dot(c.rgb, vec3(0.3, 0.59, 0.11)), c.a);
}

void fragment() {
	vec2 px = paso;
	vec4 centro = texture(TEXTURE, UV);
	// Bordes (Sobel) de la luz y del contorno: las líneas del lápiz.
	float gx = luz(texture(TEXTURE, UV + vec2(px.x, 0))) - luz(texture(TEXTURE, UV - vec2(px.x, 0)));
	float gy = luz(texture(TEXTURE, UV + vec2(0, px.y))) - luz(texture(TEXTURE, UV - vec2(0, px.y)));
	float borde = smoothstep(0.12, 0.45, length(vec2(gx, gy)));
	float sombra = smoothstep(0.45, 0.85, 1.0 - luz(centro)) * 0.5;
	// Rayado diagonal en las sombras, como un sombreado a mano.
	float rayas = step(0.5, fract((FRAGCOORD.x + FRAGCOORD.y) * 0.25));
	float trazo = max(borde, sombra * (0.6 + 0.4 * rayas));
	COLOR = vec4(mix(papel, grafito, trazo), max(centro.a, borde) * clamp(trazo * 1.6 + centro.a * 0.15, 0.0, 1.0));
}
"""
	static var _shader: Shader

	## `paso`: la distancia (en UV) a la que el lápiz busca los bordes.
	static func material(paso: Vector2) -> ShaderMaterial:
		if _shader == null:
			_shader = Shader.new()
			_shader.code = CODIGO
		var material: ShaderMaterial = ShaderMaterial.new()
		material.shader = _shader
		material.set_shader_parameter(&"paso", paso)
		return material
