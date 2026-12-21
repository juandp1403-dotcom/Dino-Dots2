class_name VueloACasa
extends Node2D
## Historia.md, capítulo 5, escena 7: el vuelo a casa. De noche y rápido, el pterosaurio del Vuelo
## lleva al jugador hacia el norte siguiendo las nubecitas de humo de mamá. Debajo pasan los mapas de verdad
## de cada zona, en orden inverso al viaje (volcanes, desierto, ríos, bosque y tundra), vistos desde lo alto y
## a oscuras: solo brillan la lava y, al final, la hoguera de Velecium, de donde sale el humo. Termina sobre la
## hoguera y el vuelo baja en Velecium (`Vuelo.aterrizar`), donde espera la madre.
## En los finales (`PantallaFinal.pendiente`) sale de Pueblo Espejismo, al atardecer.
## Los vuelos normales (`Vuelo.despegar`, con `viaje`) se ven igual pero de día y más cortos: el mapa de donde se sale,
## un sitio representativo de cada región que se cruza (`REPRESENTANTES`) y el mapa de llegada.

const ESCENA: String = "res://scenes/cinematicas/vuelo_a_casa.tscn"

const VELECIUM: String = "res://scenes/niveles/velecium.tscn"
const PUNTO_LLEGADA: StringName = &"Hoguera"
const RUTA_MAPA: String = "res://assets/sprites/mapas/%s.png"
## De norte (arriba) a sur: el vuelo empieza abajo, en Ciudad Ceniza, y sube.
const MAPAS: PackedStringArray = ["velecium", "deshielo", "bosque_hondo_1", "rio_grande", "dunas_blancas",
		"campos_de_ceniza", "ciudad_ceniza"]
## Cada mapa (480×320) se ve entero en la pantalla: a la mitad.
const ESCALA: float = 0.5
const ALTO: float = 160.0
const SEGUNDOS: float = 10.0
const NOCHE: Color = Color(0.3, 0.33, 0.56)
const ATARDECER: Color = Color(0.96, 0.74, 0.64)
## La hoguera de Velecium (casillas 13-16 × 10-11) en la tira.
const HOGUERA: Vector2 = Vector2(120, 86)
## Las grietas de lava de Ciudad Ceniza (CiudadCeniza.GRIETAS_LAVA), en píxeles de su mapa.
const LAVA: Array[Vector2] = [Vector2(210, 40), Vector2(260, 70), Vector2(300, 110), Vector2(345, 95), Vector2(420, 20),
		Vector2(280, 130)]
## Dónde va el pterosaurio en la pantalla (sus pies, con el jugador colgado).
const SITIO_AVE: Vector2 = Vector2(120, 128)
## El sitio que se ve desde el aire al cruzar cada región.
const REPRESENTANTES: Dictionary[String, String] = {"Tundra": "deshielo", "Bosque": "aldea_raiz",
		"Ladera": "risco_sendero", "Ríos": "rio_grande", "Desierto": "dunas_blancas", "Volcanes": "campos_de_ceniza",
		"Cumbre": "lago_cumbre"}
const DIA: Color = Color(1.0, 0.98, 0.94)
## Segundos por cada mapa que pasa en un vuelo normal, y los mínimos.
const SEGUNDOS_POR_MAPA: float = 1.6
const SEGUNDOS_MINIMOS: float = 3.2

## Un vuelo normal: {"origen": lugar, "mapa_origen": nombre del mapa de salida, "destino": lugar}. Vacío, el vuelo a casa.
static var viaje: Dictionary = {}

signal termino

var suelo: Node2D
var mapas: PackedStringArray = MAPAS
var ave: Sprite2D
var _cielo: CanvasLayer
var _sombra: Sprite2D
var _reloj: float = 0.0
var _humo_cada: float = 0.0
var _destino: StringName = &""
var segundos: float = SEGUNDOS


func _ready() -> void:
	var final: bool = PantallaFinal.pendiente != &""
	if not viaje.is_empty():
		_destino = viaje["destino"]
		mapas = tramo(viaje.get("origen", &""), viaje.get("mapa_origen", ""), _destino)
		viaje = {}
		segundos = maxf(SEGUNDOS_MINIMOS, SEGUNDOS_POR_MAPA * (mapas.size() - 1))
	elif final:
		mapas = MAPAS + PackedStringArray(["pueblo_espejismo"])
	if _destino == &"":
		Sonido.musica(&"final_feliz" if PantallaFinal.pendiente == PantallaFinal.GANAR else &"intro_invierno")
	Sonido.ambiente(&"viento")
	_poner_suelo()
	var noche: CanvasModulate = CanvasModulate.new()
	noche.color = DIA if _destino != &"" else (ATARDECER if final else NOCHE)
	add_child(noche)
	_cielo = CanvasLayer.new()
	_cielo.layer = 1
	add_child(_cielo)
	_poner_ave()
	_poner_viento()
	_volar()


func _process(delta: float) -> void:
	_reloj += delta
	if ave != null:
		ave.position.x = SITIO_AVE.x + sin(_reloj * 1.7) * 6.0
		ave.position.y = SITIO_AVE.y + sin(_reloj * 2.3) * 2.0
		ave.rotation = cos(_reloj * 1.7) * 0.05
		_sombra.position = ave.position + Vector2(10, 18)
	# Las señales de mamá: de tres en tres, desde la hoguera (o desde el borde de arriba mientras no se ve).
	if _destino != &"":
		return
	_humo_cada -= delta
	if _humo_cada <= 0.0:
		_humo_cada = 2.2
		_tanda_de_humo()


## Los mapas de cada zona, uno encima del otro; el primero (Velecium) arriba.
func _poner_suelo() -> void:
	suelo = Node2D.new()
	suelo.name = "Suelo"
	suelo.position.y = -ALTO * (mapas.size() - 1)
	add_child(suelo)
	for i: int in mapas.size():
		var mapa: Sprite2D = Sprite2D.new()
		mapa.name = mapas[i]
		mapa.texture = TexturaHD.cargar(RUTA_MAPA % mapas[i])
		TexturaHD.filtrar(mapa)
		mapa.centered = false
		# Cada mapa, entero en la pantalla: a la mitad los de 480×320, a un tercio los grandes de 720×480.
		var escala: float = 240.0 / mapa.texture.get_width() if mapa.texture != null else ESCALA
		mapa.scale = Vector2(escala, escala)
		mapa.position.y = ALTO * i
		suelo.add_child(mapa)
	if _destino == &"":
		var ciudad: float = ALTO * mapas.find("ciudad_ceniza")
		for grieta: Vector2 in LAVA:
			_luz(Vector2(0, ciudad) + grieta * ESCALA, Color("#FF5A1E"), 0.5, 1.1)
		_luz(HOGUERA, Color("#FF9840"), 1.0, 1.4)
	# Bancos de nubes de noche sobre cada cambio de zona: tapan la costura entre un mapa y otro.
	for i: int in range(1, mapas.size()):
		for j: int in 11:
			var nube: Sprite2D = Sprite2D.new()
			nube.texture = EscenaViva.textura_humo()
			nube.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			nube.position = Vector2(-20.0 + j * 28.0 + randf_range(-6, 6), ALTO * i + randf_range(-7, 7))
			nube.scale = Vector2(randf_range(52, 70), randf_range(34, 46))
			nube.rotation = randf_range(-0.3, 0.3)
			nube.self_modulate = Color(0.78, 0.8, 0.92, 0.95) if _destino == &"" else Color(1, 1, 1, 0.95)
			suelo.add_child(nube)
			nube.create_tween().tween_property(nube, "position:x", nube.position.x - 30.0, segundos)


func _luz(sitio: Vector2, color: Color, energia: float, tamano: float) -> void:
	var luz: PointLight2D = PointLight2D.new()
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color.WHITE)
	degradado.set_color(1, Color(1, 1, 1, 0))
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 48
	textura.height = 48
	luz.texture = textura
	luz.texture_scale = tamano
	luz.color = color
	luz.energy = energia
	luz.position = sitio
	suelo.add_child(luz)
	var tiembla: Tween = luz.create_tween().set_loops()
	tiembla.tween_property(luz, "energy", energia * 0.75, randf_range(0.12, 0.2))
	tiembla.tween_property(luz, "energy", energia, randf_range(0.12, 0.2))


## El pterosaurio de espaldas (va hacia el norte) con el jugador colgado, y su sombra lejos, en el suelo.
func _poner_ave() -> void:
	_sombra = Sprite2D.new()
	_sombra.texture = Vuelo.hoja()
	TexturaHD.filtrar(_sombra)
	_sombra.region_enabled = true
	_sombra.region_rect = Rect2(Vuelo.LADO, 0, Vuelo.LADO, Vuelo.ALTO_DINO)
	_sombra.scale = Vector2(0.45, 0.45)
	_sombra.modulate = Color(0, 0, 0.05, 0.35)
	_cielo.add_child(_sombra)
	ave = Sprite2D.new()
	ave.name = "Pterosaurio"
	ave.texture = Vuelo.hoja()
	TexturaHD.filtrar(ave)
	ave.region_enabled = true
	ave.region_rect = Rect2(Vuelo.LADO, 0, Vuelo.LADO, Vuelo.LADO)
	ave.offset = Vector2(0, Vuelo.OFFSET.y + Vuelo.LADO / 2.0)
	ave.position = SITIO_AVE
	ave.modulate = Color(0.62, 0.66, 0.9) if _destino == &"" else Color.WHITE
	_cielo.add_child(ave)
	Vuelo._aletear(ave, segundos + 2.0)


## Rayas de viento que pasan hacia abajo: la velocidad.
func _poner_viento() -> void:
	var imagen: Image = Image.create(4, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		for x: int in 4:
			imagen.set_pixel(x, y, Color(1, 1, 1, sin(PI * y / 31.0) * (1.0 if x in [1, 2] else 0.4)))
	var raya: ImageTexture = ImageTexture.create_from_image(imagen)
	raya.set_size_override(Vector2i(1, 8))
	var viento: CPUParticles2D = CPUParticles2D.new()
	viento.texture = raya
	viento.position = Vector2(120, -10)
	viento.amount = 18
	viento.lifetime = 0.7
	viento.preprocess = 0.7
	viento.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	viento.emission_rect_extents = Vector2(130, 4)
	viento.direction = Vector2.DOWN
	viento.spread = 0.0
	viento.gravity = Vector2.ZERO
	viento.initial_velocity_min = 260.0
	viento.initial_velocity_max = 340.0
	viento.color = Color(0.8, 0.85, 1.0, 0.3)
	_cielo.add_child(viento)


## Tres bocanadas que suben de la hoguera y se abren. Mientras la hoguera está lejos, salen del borde de arriba,
## pequeñas: es la columna que se ve a lo lejos.
func _tanda_de_humo() -> void:
	var sitio: Vector2 = suelo.position + HOGUERA
	var lejos: bool = sitio.y < 14.0
	sitio.y = maxf(sitio.y, 14.0)
	for i: int in 3:
		var nube: Sprite2D = Sprite2D.new()
		nube.texture = EscenaViva.textura_humo()
		nube.position = sitio + Vector2(randf_range(-3, 3), 0)
		nube.scale = Vector2.ONE * (8.0 if lejos else 14.0)
		nube.modulate = Color(0.72, 0.74, 0.84, 0.0)
		_cielo.add_child(nube)
		var sube: Tween = nube.create_tween().set_parallel()
		sube.tween_property(nube, "position:y", sitio.y - 12.0, 1.8).set_delay(i * 0.4)
		sube.tween_property(nube, "scale", nube.scale * 1.8, 1.8).set_delay(i * 0.4)
		sube.tween_property(nube, "modulate:a", 0.85, 0.3).set_delay(i * 0.4)
		sube.chain().tween_property(nube, "modulate:a", 0.0, 0.6)
		sube.chain().tween_callback(nube.queue_free)


func _volar() -> void:
	Sonido.efecto(&"ataque_vuelo_veloz")
	var viaje: Tween = create_tween()
	viaje.tween_property(suelo, "position:y", 0.0, segundos).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await viaje.finished
	await get_tree().create_timer(0.8 if _destino == &"" else 0.4).timeout
	await terminar()


## Baja en Velecium, en el punto junto a la hoguera (o, en un vuelo normal, en el punto de aterrizaje del destino).
func terminar() -> void:
	set_process(false)
	EstadoJuego.punto_entrada = PUNTO_LLEGADA if _destino == &"" else MapaMundo.punto_aterrizaje(_destino)
	EstadoJuego.llega_volando = true
	termino.emit()
	await Transicion.cambiar_escena(VELECIUM if _destino == &"" else MapaMundo.escena_de(_destino))


## La tira de un vuelo normal, de norte a sur de la pantalla: arriba el mapa de llegada, abajo el de salida, y entre
## ellos un sitio representativo de cada región que cruza la línea recta del vuelo (sin repetir las de los extremos).
static func tramo(origen: StringName, mapa_origen: String, destino: StringName) -> PackedStringArray:
	var tira: PackedStringArray = [_mapa_de(destino, "")]
	if not MapaMundo.LUGARES.has(origen):
		return tira
	var region_origen: String = MapaMundo.LUGARES[origen]["region"]
	var region_destino: String = MapaMundo.LUGARES[destino]["region"]
	var desde: Vector2 = Vector2(MapaMundo.LUGARES[origen]["pos"])
	var hasta: Vector2 = Vector2(MapaMundo.LUGARES[destino]["pos"])
	var regiones: PackedStringArray = []
	for i: int in range(1, 40):
		var region: String = _region_cercana(desde.lerp(hasta, i / 40.0))
		if region != region_origen and region != region_destino and not region in regiones:
			regiones.append(region)
	regiones.reverse()   # de la llegada hacia la salida
	for region: String in regiones:
		tira.append(REPRESENTANTES[region])
	tira.append(_mapa_de(origen, mapa_origen))
	return tira


## La región del lugar más cercano a un punto del dibujo del Mapa.
static func _region_cercana(punto: Vector2) -> String:
	var mejor: float = INF
	var region: String = ""
	for id: StringName in MapaMundo.LUGARES:
		var distancia: float = punto.distance_squared_to(Vector2(MapaMundo.LUGARES[id]["pos"]))
		if distancia < mejor:
			mejor = distancia
			region = MapaMundo.LUGARES[id]["region"]
	return region


## El mapa exterior de un lugar visto desde el aire: el mapa de salida si es exterior, si no, el primero del lugar.
static func _mapa_de(lugar: StringName, preferido: String) -> String:
	if preferido != "" and preferido in MapaMundo.LUGARES[lugar]["escenas"] and _es_exterior(preferido):
		return preferido
	return MapaMundo.LUGARES[lugar]["escenas"][0]


## Los mapas de afuera miden 480×320; los interiores, 240×160.
static func _es_exterior(mapa: String) -> bool:
	var textura: Texture2D = load(RUTA_MAPA % mapa) as Texture2D if ResourceLoader.exists(RUTA_MAPA % mapa) else null
	return textura != null and textura.get_width() >= 480
