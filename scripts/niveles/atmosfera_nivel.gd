class_name AtmosferaNivel
extends Node2D
## Componente reutilizable de atmósfera y profundidad estilo GBA detallado.
## Añade sombras de nubes (multiply), partículas ambientales por bioma y
## parpadeo cálido en fuentes de luz/fuego.

enum Bioma {
	PRADO,
	VOLCAN,
	CUEVA,
	TUNDRA,
	BOSQUE,
	RIO,
	CIMA,
	LADERA,
	HONDO,
	DESIERTO,
}

const SHADER_ONDAS_CALOR: String = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float intensidad = 0.0018;
uniform float velocidad = 2.6;
void fragment() {
	float onda = sin(SCREEN_UV.y * 42.0 + TIME * velocidad) * intensidad;
	COLOR = texture(screen_tex, SCREEN_UV + vec2(onda, 0.0));
}
"""

@export var bioma: Bioma = Bioma.PRADO
## Rectángulo del mapa en píxeles (por defecto 240x160; escalable a mundos 5x más grandes).
@export var area_mapa: Rect2 = Rect2(0.0, 0.0, 240.0, 160.0)
@export var sombras_nubes: bool = true
@export var particulas_activas: bool = true
@export var ondas_calor_activas: bool = true
@export var velocidad_nubes: Vector2 = Vector2(10.0, 2.5)
## Nodos opcionales (fogatas, antorchas, grietas de lava) donde añadir parpadeo cálido.
@export var luces_fuego: Array[Node2D] = []

## Formas distintas de nube (se reparten entre las sombras).
const FORMAS_NUBE: int = 3
static var _texturas_nube: Dictionary[int, Texture2D] = {}
static var _textura_luz: Texture2D

var _capa_nubes: Node2D
var _nubes: Array[Sprite2D] = []
var _capa_particulas: Node2D
var _capa_luces: Node2D
var _modulador: CanvasModulate
var _capa_calor: ColorRect


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reconstruir()


func _process(delta: float) -> void:
	if _nubes.is_empty():
		return
	var margen: float = 72.0
	var izq: float = area_mapa.position.x - margen
	var der: float = area_mapa.end.x + margen
	var arr: float = area_mapa.position.y - margen
	var aba: float = area_mapa.end.y + margen
	for i: int in _nubes.size():
		var nube: Sprite2D = _nubes[i]
		var factor: float = 0.85 + float(i % 3) * 0.15
		nube.position += velocidad_nubes * factor * delta
		if nube.position.x > der:
			nube.position.x = izq
		elif nube.position.x < izq:
			nube.position.x = der
		if nube.position.y > aba:
			nube.position.y = arr
		elif nube.position.y < arr:
			nube.position.y = aba


## Configura bioma y área de mapa desde código y regenera la atmósfera.
func configurar(p_bioma: Bioma, p_area: Rect2) -> void:
	bioma = p_bioma
	area_mapa = p_area
	if is_inside_tree():
		reconstruir()


## Regenera nubes, partículas, iluminación ambiental, ondas de calor y luces configuradas.
func reconstruir() -> void:
	_limpiar()
	_crear_modulador()
	_crear_capa_nubes()
	_crear_particulas()
	_crear_ondas_calor()
	_crear_luces_configuradas()


## Añade un halo de luz/fuego cálido con PointLight2D y parpadeo orgánico en `sitio` (coordenadas locales).
func agregar_luz_fuego(sitio: Vector2, radio: float = 28.0) -> Node2D:
	if _capa_luces == null:
		_capa_luces = Node2D.new()
		_capa_luces.name = "LucesFuego"
		_capa_luces.z_index = 4
		add_child(_capa_luces)

	var foco: Node2D = Node2D.new()
	foco.position = sitio.round()
	_capa_luces.add_child(foco)

	var luz_2d: PointLight2D = PointLight2D.new()
	luz_2d.texture = _obtener_textura_luz()
	luz_2d.texture_scale = maxf(0.5, radio / 24.0)
	luz_2d.color = Color("#FF9840")
	luz_2d.energy = 0.85
	foco.add_child(luz_2d)

	var mat_aditivo: CanvasItemMaterial = CanvasItemMaterial.new()
	mat_aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	for escala_radio: float in [1.0, 0.58]:
		var r: float = radio * escala_radio
		var halo: Polygon2D = _crear_elipse(Vector2(r, r * 0.56), Color(1.0, 0.58, 0.18, 0.16 if escala_radio > 0.7 else 0.22))
		halo.material = mat_aditivo
		foco.add_child(halo)

		var tween: Tween = halo.create_tween().set_loops()
		var pasos: Array[float] = [0.75, 1.0, 0.82, 0.96, 0.7]
		for alfa: float in pasos:
			var t_paso: float = randf_range(0.09, 0.16)
			tween.tween_property(halo, "modulate:a", alfa, t_paso)
			tween.parallel().tween_property(halo, "scale", Vector2.ONE * randf_range(0.95, 1.05), t_paso)
			if escala_radio > 0.7:
				tween.parallel().tween_property(luz_2d, "energy", 0.65 + alfa * 0.35, t_paso)

	return foco


func _limpiar() -> void:
	_nubes.clear()
	for nodo: Node in [_capa_nubes, _capa_particulas, _capa_luces, _modulador, _capa_calor]:
		if nodo != null and is_instance_valid(nodo):
			nodo.queue_free()
	_capa_nubes = null
	_capa_particulas = null
	_capa_luces = null
	_modulador = null
	_capa_calor = null


func _crear_modulador() -> void:
	var tinte: Color = Color.WHITE
	match bioma:
		Bioma.VOLCAN:
			tinte = Color(0.98, 0.93, 0.89)   # calor sin perder el gris de la ceniza
		Bioma.CUEVA:
			tinte = Color(0.68, 0.72, 0.86)
		Bioma.CIMA:
			tinte = Color(0.88, 0.78, 0.82)
		Bioma.HONDO:
			tinte = Color(0.84, 0.92, 0.86)   # bajo las copas casi no entra el sol
	if tinte == Color.WHITE:
		return
	_modulador = CanvasModulate.new()
	_modulador.name = "ModuladorBioma"
	_modulador.color = tinte
	add_child(_modulador)


func _crear_ondas_calor() -> void:
	if not ondas_calor_activas or (bioma != Bioma.VOLCAN and bioma != Bioma.CIMA):
		return
	var mat: ShaderMaterial = ShaderMaterial.new()
	var sh: Shader = Shader.new()
	sh.code = SHADER_ONDAS_CALOR
	mat.shader = sh
	_capa_calor = ColorRect.new()
	_capa_calor.name = "OndasCalor"
	_capa_calor.position = area_mapa.position
	_capa_calor.size = area_mapa.size
	_capa_calor.z_index = 5
	_capa_calor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_calor.material = mat
	add_child(_capa_calor)


func _crear_capa_nubes() -> void:
	if not sombras_nubes or bioma == Bioma.CUEVA or bioma == Bioma.HONDO:
		return
	_capa_nubes = Node2D.new()
	_capa_nubes.name = "SombrasNubes"
	_capa_nubes.z_index = 3
	add_child(_capa_nubes)

	# La sombra: una mancha suave, transparente por fuera (nada de rectángulos), del color de la
	# sombra del cielo de cada bioma.
	var sombra: Color = Color(0.10, 0.14, 0.30, 0.20)
	if bioma == Bioma.VOLCAN or bioma == Bioma.CIMA:
		sombra = Color(0.18, 0.10, 0.10, 0.24)
	elif bioma == Bioma.TUNDRA:
		sombra = Color(0.12, 0.20, 0.40, 0.16)

	var area_total: float = maxf(1.0, area_mapa.size.x * area_mapa.size.y)
	var cantidad: int = clampi(int(roundf(area_total / (180.0 * 140.0))), 2, 18)
	for i: int in cantidad:
		var nube: Sprite2D = Sprite2D.new()
		nube.texture = _obtener_textura_nube(i % FORMAS_NUBE)
		nube.modulate = sombra
		nube.scale = Vector2(randf_range(1.0, 1.6), randf_range(0.9, 1.3))
		nube.position = Vector2(
			randf_range(area_mapa.position.x - 40.0, area_mapa.end.x + 40.0),
			randf_range(area_mapa.position.y - 30.0, area_mapa.end.y + 30.0)
		)
		_capa_nubes.add_child(nube)
		_nubes.append(nube)


func _crear_particulas() -> void:
	if not particulas_activas:
		return
	_capa_particulas = Node2D.new()
	_capa_particulas.name = "ParticulasBioma"
	_capa_particulas.z_index = 4
	add_child(_capa_particulas)

	var factor_area: float = clampf((area_mapa.size.x * area_mapa.size.y) / (240.0 * 160.0), 1.0, 12.0)
	var centro: Vector2 = area_mapa.get_center()
	var extension: Vector2 = area_mapa.size * 0.5

	match bioma:
		Bioma.PRADO, Bioma.BOSQUE, Bioma.RIO:
			# Polen dorado suave
			var polen: CPUParticles2D = _nueva_particula(centro, extension, int(14 * factor_area), 4.5, Vector2(4.0, 10.0), Vector2(4.0, -1.0))
			polen.direction = Vector2(0.8, -0.2)
			polen.spread = 35.0
			polen.scale_amount_min = 1.0
			polen.scale_amount_max = 1.5
			polen.color_ramp = _degradado(Color("#FFF8B8"), Color(1.0, 0.96, 0.72, 0.0))
			# Hojas al viento
			var hojas: CPUParticles2D = _nueva_particula(centro, extension, int(8 * factor_area), 5.0, Vector2(14.0, 26.0), Vector2(2.0, 3.0))
			hojas.direction = Vector2(1.0, 0.25)
			hojas.spread = 18.0
			hojas.scale_amount_min = 1.5
			hojas.scale_amount_max = 2.2
			hojas.color_ramp = _degradado(Color("#78C850"), Color(0.65, 0.78, 0.3, 0.0))

		Bioma.VOLCAN, Bioma.CIMA:
			# Ceniza descendente
			var ceniza: CPUParticles2D = _nueva_particula(centro, extension, int(18 * factor_area), 4.5, Vector2(10.0, 22.0), Vector2(-2.0, 4.0))
			ceniza.direction = Vector2(-0.35, 1.0)
			ceniza.spread = 22.0
			ceniza.scale_amount_min = 1.0
			ceniza.scale_amount_max = 2.0
			ceniza.color_ramp = _degradado(Color("#B8A8A0"), Color(0.55, 0.48, 0.45, 0.0))
			# Brasas ascendentes
			var brasas: CPUParticles2D = _nueva_particula(centro, extension, int(12 * factor_area), 2.4, Vector2(12.0, 28.0), Vector2(3.0, -6.0))
			brasas.direction = Vector2(0.15, -1.0)
			brasas.spread = 28.0
			brasas.scale_amount_min = 1.0
			brasas.scale_amount_max = 2.0
			brasas.color_ramp = _degradado(Color("#FFE07A"), Color("#D8401E"))

		Bioma.CUEVA:
			# Esporas / polvo mineral tenue
			var esporas: CPUParticles2D = _nueva_particula(centro, extension, int(14 * factor_area), 5.5, Vector2(2.0, 6.0), Vector2(0.0, -1.0))
			esporas.direction = Vector2(0.0, -1.0)
			esporas.spread = 180.0
			esporas.scale_amount_min = 1.0
			esporas.scale_amount_max = 1.5
			esporas.color_ramp = _degradado(Color("#A8E6FF"), Color(0.7, 0.9, 1.0, 0.0))

		Bioma.TUNDRA:
			# Nieve con brisa lateral
			var nieve: CPUParticles2D = _nueva_particula(centro, extension, int(24 * factor_area), 4.0, Vector2(18.0, 34.0), Vector2(-4.0, 6.0))
			nieve.direction = Vector2(-0.4, 1.0)
			nieve.spread = 16.0
			nieve.scale_amount_min = 1.0
			nieve.scale_amount_max = 2.0
			nieve.color_ramp = _degradado(Color("#F4FAFF"), Color(0.88, 0.95, 1.0, 0.0))

		Bioma.HONDO:
			# Luciérnagas que se encienden y se apagan mientras vagan despacio entre los helechos…
			var luciernagas: CPUParticles2D = _nueva_particula(centro, extension, int(7 * factor_area), 6.0, Vector2(3.0, 8.0), Vector2(0.0, -0.6))
			luciernagas.direction = Vector2(0.3, -1.0)
			luciernagas.spread = 180.0
			luciernagas.scale_amount_min = 1.0
			luciernagas.scale_amount_max = 1.8
			var brillo: Gradient = Gradient.new()
			brillo.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
			brillo.colors = PackedColorArray([Color(0.85, 1.0, 0.45, 0.0), Color(0.9, 1.0, 0.5, 1.0),
				Color(0.7, 0.9, 0.35, 0.2), Color(0.95, 1.0, 0.55, 1.0), Color(0.8, 1.0, 0.4, 0.0)])
			luciernagas.color_ramp = brillo
			# …esporas pálidas que flotan en el aire quieto…
			var esporas: CPUParticles2D = _nueva_particula(centro, extension, int(10 * factor_area), 7.0, Vector2(1.5, 4.0), Vector2(0.4, 0.3))
			esporas.direction = Vector2(1.0, 0.4)
			esporas.spread = 120.0
			esporas.color_ramp = _degradado(Color(0.92, 0.96, 0.82, 0.6), Color(0.85, 0.92, 0.78, 0.0))
			# …y alguna hoja oscura que cae sin viento.
			var hojas_hondo: CPUParticles2D = _nueva_particula(centro, extension, int(3 * factor_area), 6.0, Vector2(6.0, 12.0), Vector2(0.5, 4.0))
			hojas_hondo.direction = Vector2(0.3, 1.0)
			hojas_hondo.spread = 30.0
			hojas_hondo.angular_velocity_min = -80.0
			hojas_hondo.angular_velocity_max = 80.0
			hojas_hondo.scale_amount_min = 1.5
			hojas_hondo.scale_amount_max = 2.2
			hojas_hondo.color_ramp = _degradado(Color("#4E8A3A"), Color(0.3, 0.5, 0.22, 0.0))

		Bioma.LADERA:
			# Rachas de viento de montaña: polvo ocre que cruza rápido de lado a lado…
			var polvo: CPUParticles2D = _nueva_particula(centro, extension, int(16 * factor_area), 3.0, Vector2(34.0, 58.0), Vector2(6.0, 1.0))
			polvo.direction = Vector2(1.0, 0.08)
			polvo.spread = 10.0
			polvo.scale_amount_min = 1.0
			polvo.scale_amount_max = 1.6
			polvo.color_ramp = _degradado(Color(0.93, 0.74, 0.48, 0.75), Color(0.85, 0.62, 0.38, 0.0))
			# …y plumas sueltas de los nidos que bajan meciéndose con el viento.
			var plumas: CPUParticles2D = _nueva_particula(centro, extension, int(4 * factor_area), 7.0, Vector2(10.0, 20.0), Vector2(1.5, 2.5))
			plumas.direction = Vector2(1.0, 0.3)
			plumas.spread = 25.0
			plumas.angular_velocity_min = -90.0
			plumas.angular_velocity_max = 90.0
			plumas.scale_amount_min = 1.5
			plumas.scale_amount_max = 2.5
			plumas.color_ramp = _degradado(Color("#FFFFFF"), Color(0.86, 0.92, 1.0, 0.0))


		Bioma.DESIERTO:
			# El viento de las dunas no para: arena fina que cruza rasante de lado a lado…
			var arena: CPUParticles2D = _nueva_particula(centro, extension, int(40 * factor_area), 2.2, Vector2(60.0, 95.0), Vector2(4.0, 0.5))
			arena.direction = Vector2(1.0, 0.04)
			arena.spread = 6.0
			arena.scale_amount_min = 0.8
			arena.scale_amount_max = 1.3
			arena.color_ramp = _degradado(Color(0.98, 0.9, 0.72, 0.8), Color(0.93, 0.82, 0.6, 0.0))
			# …y rachas de polvo más grandes y lentas que se deshacen.
			var rachas: CPUParticles2D = _nueva_particula(centro, extension, int(6 * factor_area), 4.0, Vector2(30.0, 50.0), Vector2(2.0, -0.5))
			rachas.direction = Vector2(1.0, -0.05)
			rachas.spread = 12.0
			rachas.scale_amount_min = 3.0
			rachas.scale_amount_max = 5.0
			rachas.color_ramp = _degradado(Color(0.95, 0.85, 0.65, 0.28), Color(0.9, 0.8, 0.6, 0.0))


func _crear_luces_configuradas() -> void:
	for nodo: Node2D in luces_fuego:
		if nodo != null and is_instance_valid(nodo):
			agregar_luz_fuego(to_local(nodo.global_position) if nodo.is_inside_tree() and is_inside_tree() else nodo.position)


func _nueva_particula(sitio: Vector2, extension: Vector2, cantidad: int, vida: float, velocidad: Vector2, gravedad: Vector2) -> CPUParticles2D:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.position = sitio
	p.amount = maxi(1, cantidad)
	p.lifetime = vida
	p.preprocess = vida
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = extension
	p.initial_velocity_min = velocidad.x
	p.initial_velocity_max = velocidad.y
	p.gravity = gravedad
	_capa_particulas.add_child(p)
	return p


func _crear_elipse(radios: Vector2, color: Color) -> Polygon2D:
	var puntos: PackedVector2Array = []
	for i: int in 20:
		puntos.append(Vector2.from_angle(i * TAU / 20.0) * radios)
	var elipse: Polygon2D = Polygon2D.new()
	elipse.polygon = puntos
	elipse.color = color
	return elipse


func _degradado(desde: Color, hasta: Color) -> Gradient:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, desde)
	grad.set_color(1, hasta)
	return grad


## Una forma de nube: varios lóbulos con el borde difuminado y un poco de ruido, blanca, con la
## forma en el alfa. Se tiñe con `modulate` (el color y la fuerza de la sombra).
static func _obtener_textura_nube(forma: int = 0) -> Texture2D:
	if _texturas_nube.has(forma):
		return _texturas_nube[forma]
	var ancho: int = 128
	var alto: int = 64
	var azar: RandomNumberGenerator = RandomNumberGenerator.new()
	azar.seed = 4021 + forma * 97
	var lobulos: Array[Array] = []
	var x: float = 22.0
	while x < ancho - 22.0:
		var radio: Vector2 = Vector2(azar.randf_range(14, 22), azar.randf_range(10, 16))
		lobulos.append([Vector2(x, alto / 2.0 + azar.randf_range(-6, 6)), radio])
		x += azar.randf_range(12, 20)
	var ruido: FastNoiseLite = FastNoiseLite.new()
	ruido.seed = azar.randi()
	ruido.frequency = 0.08
	var img: Image = Image.create(ancho, alto, false, Image.FORMAT_RGBA8)
	for py: int in alto:
		for px: int in ancho:
			var fuerza: float = 0.0
			for lob: Array in lobulos:
				var c: Vector2 = lob[0]
				var r: Vector2 = lob[1]
				var d: float = pow((px - c.x) / r.x, 2.0) + pow((py - c.y) / r.y, 2.0)
				fuerza = maxf(fuerza, 1.0 - d)
			fuerza += ruido.get_noise_2d(px, py) * 0.18
			var alfa: float = smoothstep(0.0, 0.45, fuerza)
			if alfa > 0.0:
				img.set_pixel(px, py, Color(1, 1, 1, alfa))
	var textura: Texture2D = ImageTexture.create_from_image(img)
	_texturas_nube[forma] = textura
	return textura


static func _obtener_textura_luz() -> Texture2D:
	if _textura_luz != null:
		return _textura_luz
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color.WHITE)
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	_textura_luz = tex
	return _textura_luz