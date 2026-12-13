class_name EscenaViva
extends Node2D
## Base de las escenas animadas (la cinemática inicial y los finales): las capas del paisaje (paralaje), los actores, sus
## movimientos y los efectos. Todo va con tweens de sus propios nodos: al borrar la escena, se detiene.

const RUTA: String = "res://assets/sprites/cinematica/%s.png"
const RUTA_PERSONA: String = "res://assets/sprites/personajes/%s.png"
const RUTA_OBJETO: String = "res://assets/sprites/mapas/objetos/%s.png"
const RUTA_EFECTO: String = "res://assets/sprites/ui/ataques/%s.png"
## Tamaño de la franja de las cinemáticas.
const VENTANA: Vector2 = Vector2(240, 112)
## Filas de las hojas de personajes.
const ABAJO: int = 0
const ESPALDA: int = 1
const IZQUIERDA: int = 2
const DERECHA: int = 3
const PIES: Vector2 = Vector2(-12, -32)
const SEGUNDOS_CUADRO: float = 0.14

## Cada capa es el dibujo de su paisaje; los dinos y la gente son hijos suyos.
var capas: Array[Sprite2D] = []


func _init(nombres: Array) -> void:
	for nombre: String in nombres:
		_capa(nombre)


func con_ceniza() -> EscenaViva:
	_ceniza()
	return self


## `t` de 0 a 1: la cámara va de un lado al otro.
func mover(t: float) -> void:
	for capa: Sprite2D in capas:
		capa.position.x = -roundf((capa.texture.get_width() - VENTANA.x) * t)


# ------------------------------------------------------------------ piezas

func _capa(nombre: String) -> void:
	var capa: Sprite2D = Sprite2D.new()
	capa.texture = TexturaHD.cargar(RUTA % nombre)
	TexturaHD.filtrar(capa)
	capa.centered = false
	add_child(capa)
	capas.append(capa)


## Hojas oscuras muy cerca de la cámara.
func _primer_plano() -> void:
	_capa("intro_primer_plano")


func _dino(capa: Sprite2D, id: String, pies: Vector2, a_la_derecha: bool = false) -> DinoVivo:
	return _con_sombra(capa, DinoVivo.new(Catalogo.textura_dino(StringName(id)), pies, a_la_derecha))


func _lejano(capa: Sprite2D, id: String, pies: Vector2, a_la_derecha: bool = false) -> DinoVivo:
	return _con_sombra(capa, DinoVivo.new(load(RUTA % ("intro_lejos_" + id)), pies, a_la_derecha))


func _con_sombra(capa: Sprite2D, dino: DinoVivo) -> DinoVivo:
	var ancho: float = dino.texture.get_width()
	var sombra: Polygon2D = _elipse(Vector2(0, -1), Vector2(ancho * 0.45, maxf(2.0, ancho / 18.0)), Color(0.09, 0.17, 0.1, 0.42))
	sombra.show_behind_parent = true
	dino.add_child(sombra)
	capa.add_child(dino)
	return dino


func _elipse(centro: Vector2, radios: Vector2, color: Color) -> Polygon2D:
	var puntos: PackedVector2Array = []
	for i: int in 20:
		puntos.append(centro + Vector2.from_angle(i * TAU / 20.0) * radios)
	var elipse: Polygon2D = Polygon2D.new()
	elipse.polygon = puntos
	elipse.color = color
	return elipse


func _persona(capa: Sprite2D, nombre: String, pies: Vector2, fila: int) -> Sprite2D:
	var persona: Sprite2D = Sprite2D.new()
	persona.texture = TexturaHD.cargar(RUTA_PERSONA % nombre)
	TexturaHD.filtrar(persona)
	persona.set_meta(&"textura_normal", persona.texture)
	var poses: Texture2D = TexturaHD.cargar(RUTA_PERSONA % (nombre + "_poses"))
	if poses != null:
		persona.set_meta(&"textura_poses", poses)
	persona.hframes = 3
	persona.vframes = 4
	persona.frame = fila * 3
	persona.centered = false
	persona.offset = PIES
	persona.position = pies
	capa.add_child(persona)
	return persona


func _objeto(capa: Sprite2D, nombre: String, pies: Vector2) -> Sprite2D:
	var objeto: Sprite2D = Sprite2D.new()
	objeto.texture = load(RUTA_OBJETO % nombre)
	objeto.centered = false
	objeto.position = pies - Vector2(floorf(objeto.texture.get_width() / 2.0), objeto.texture.get_height())
	capa.add_child(objeto)
	return objeto


func _nubes(capa: Sprite2D, color: Color) -> void:
	for sitio: Vector2 in [Vector2(20, 14), Vector2(128, 10), Vector2(206, 20)]:
		var nube: Sprite2D = Sprite2D.new()
		nube.texture = load(RUTA % "intro_nube")
		nube.position = sitio
		nube.self_modulate = color
		capa.add_child(nube)
		_cambiar(nube, "position:x", sitio.x + 30.0, 14.0)


func _volador(capa: Sprite2D, desde: Vector2, distancia: float, segundos: float) -> Sprite2D:
	var volador: Sprite2D = Sprite2D.new()
	volador.texture = load(RUTA % "intro_volador")
	volador.hframes = 2
	volador.position = desde
	capa.add_child(volador)
	_cambiar(volador, "position:x", desde.x + distancia, segundos)
	var aleteo: Tween = volador.create_tween().set_loops()
	aleteo.tween_interval(randf_range(0.18, 0.24))
	aleteo.tween_callback(func() -> void: volador.frame = 1 - volador.frame)
	return volador


# ------------------------------------------------------------------ movimientos

func _en(segundos: float, hacer: Callable) -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(segundos)
	tween.tween_callback(hacer)


func _cambiar(nodo: Node, propiedad: NodePath, valor: Variant, segundos: float) -> void:
	nodo.create_tween().tween_property(nodo, propiedad, valor, segundos)


func _caminar(dino: DinoVivo, hasta: float, segundos: float) -> void:
	dino.pasos = 3.0
	var tween: Tween = dino.create_tween()
	tween.tween_property(dino, "position:x", hasta, segundos)
	tween.tween_callback(func() -> void: dino.pasos = 0.0)


## Al llegar mira al centro de la escena, o hacia `mira`.
func _andar(persona: Sprite2D, hasta: Vector2, segundos: float, mira: int = -1) -> void:
	_poner_pose(persona, -1)
	var desde: Vector2 = persona.position
	var fila: int = DERECHA if hasta.x > desde.x else IZQUIERDA
	if mira < 0:
		mira = DERECHA if hasta.x < capas[-1].texture.get_width() / 2.0 else IZQUIERDA
	var paso: Callable = func(t: float) -> void:
		persona.position = desde.lerp(hasta, t / segundos)
		persona.frame = fila * 3 + 1 + int(t / SEGUNDOS_CUADRO) % 2
	var tween: Tween = persona.create_tween()
	tween.tween_method(paso, 0.0, segundos, segundos)
	tween.tween_callback(func() -> void: persona.frame = mira * 3)


func _saltar(nodo: Node2D, hasta: Vector2, altura: float, segundos: float) -> Tween:
	var desde: Vector2 = nodo.position
	var tween: Tween = nodo.create_tween()
	tween.tween_method(func(t: float) -> void: nodo.position = desde.lerp(hasta, t) - Vector2(0, sin(t * PI) * altura), 0.0, 1.0, segundos)
	return tween


## Aplica una pose de la hoja 4x2 si el personaje tiene `textura_poses`; con índice < 0 vuelve a 3x4.
func _poner_pose(persona: Sprite2D, indice: int, voltear_h: bool = false) -> void:
	var poses: Texture2D = (persona.get_meta(&"textura_poses") if persona.has_meta(&"textura_poses") else null) as Texture2D
	if indice < 0 or poses == null:
		var normal: Texture2D = (persona.get_meta(&"textura_normal") if persona.has_meta(&"textura_normal") else null) as Texture2D
		if normal != null and persona.texture != normal:
			persona.texture = normal
		persona.hframes = 3
		persona.vframes = 4
		persona.flip_h = false
		return
	if not persona.has_meta(&"textura_normal"):
		persona.set_meta(&"textura_normal", persona.texture)
	persona.texture = poses
	persona.hframes = 4
	persona.vframes = 2
	persona.frame = clampi(indice, 0, 7)
	persona.flip_h = voltear_h


## Sale despedido y cae tendido. Usa pose dedicada (2: caído) si hay hoja de poses; si no, recorte/rotación.
func _tumbar(capa: Sprite2D, persona: Sprite2D, hasta: Vector2, altura: float) -> void:
	if persona.has_meta(&"textura_poses"):
		_poner_pose(persona, 2, hasta.x < persona.position.x)
		persona.rotation = 0.0
		persona.offset = PIES
		_saltar(persona, hasta, altura, 0.5).tween_callback(_polvo.bind(capa, hasta))
		return
	persona.frame = ABAJO * 3
	persona.offset = Vector2(-12, -16)
	_cambiar(persona, "rotation", signf(hasta.x - persona.position.x) * PI / 2.0, 0.3)
	_saltar(persona, hasta - Vector2(0, 8), altura, 0.5).tween_callback(_polvo.bind(capa, hasta))


func _levantar(persona: Sprite2D, suelo: float) -> void:
	if persona.has_meta(&"textura_poses"):
		_poner_pose(persona, -1)
		persona.frame = ABAJO * 3
	persona.rotation = 0.0
	persona.offset = PIES
	persona.position.y = suelo


func _festejar(persona: Sprite2D, saltos: int) -> void:
	var retraso: float = randf() * 0.2
	var suelo: Vector2 = persona.position
	for i: int in saltos:
		_en(retraso + i * 0.45, _saltar.bind(persona, suelo, 7.0, 0.35))


## Tiembla todo menos el cielo, siempre hacia abajo: así no se ve el borde.
func _temblar(segundos: float, fuerza: float) -> void:
	var tween: Tween = create_tween()
	for i: int in int(segundos / 0.1):
		for alto: float in [fuerza, 0.0]:
			tween.tween_callback(func() -> void:
				for capa: Sprite2D in capas.slice(1):
					capa.position.y = alto)
			tween.tween_interval(0.05)


# ------------------------------------------------------------------ efectos

func _destello(color: Color, alfa: float) -> void:
	var velo: ColorRect = ColorRect.new()
	velo.color = Color(color, alfa)
	velo.size = Vector2(VENTANA.x, 160)
	add_child(velo)
	var tween: Tween = velo.create_tween()
	tween.tween_property(velo, "modulate:a", 0.0, 0.45)
	tween.tween_callback(velo.queue_free)


func _rayo(capa: Sprite2D, x: float) -> void:
	Sonido.suceso(&"destello")
	_destello(Color("#D8D0FF"), 0.45)
	var puntos: PackedVector2Array = []
	for i: int in 9:
		puntos.append(Vector2(x + randf_range(-7, 7), i * 9))
	for grosor: float in [4.0, 2.0]:
		var rayo: Line2D = Line2D.new()
		rayo.points = puntos
		rayo.width = grosor
		rayo.default_color = Color("#A898F0") if grosor > 2.0 else Color.WHITE
		capa.add_child(rayo)
		var tween: Tween = rayo.create_tween()
		tween.tween_interval(0.15)
		tween.tween_property(rayo, "modulate:a", 0.0, 0.3)
		tween.tween_callback(rayo.queue_free)


func _estallar(capa: Sprite2D, nombre: String, sitio: Vector2, segundos: float, cuadros: int = 5) -> void:
	var pieza: Sprite2D = Sprite2D.new()
	pieza.texture = load(RUTA_EFECTO % nombre)
	pieza.hframes = cuadros
	pieza.position = sitio
	capa.add_child(pieza)
	var tween: Tween = pieza.create_tween()
	tween.tween_property(pieza, "frame", cuadros - 1, segundos)
	tween.tween_callback(pieza.queue_free)


func _rugido(capa: Sprite2D, boca: Vector2, aro: String) -> void:
	for i: int in 3:
		_en(i * 0.16, _estallar.bind(capa, aro, boca, 0.5, 4))


func _polvo(capa: Sprite2D, pies: Vector2) -> void:
	var p: CPUParticles2D = _estallido(capa, pies - Vector2(0, 2), 8, 0.5, Vector2(8, 26))
	p.emission_rect_extents = Vector2(6, 1)
	p.spread = 80.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color_ramp = _degradado(Color("#EADFB4"), Color(0.8, 0.72, 0.5, 0.0))
	_como_humo(p)


func _polvo_al_correr(capa: Sprite2D, dino: DinoVivo, segundos: float, detras: float = 20.0) -> void:
	var tween: Tween = dino.create_tween().set_loops(int(segundos / 0.15))
	tween.tween_interval(0.15)
	tween.tween_callback(func() -> void: _polvo(capa, dino.position + Vector2(detras, 0)))


func _brillo(capa: Sprite2D, sitio: Vector2) -> void:
	for i: int in 5:
		_en(i * 0.12, _estallar.bind(capa, "brillo", sitio + Vector2(randf_range(-12, 12), randf_range(-8, 8)), 0.4, 2))


## La luz de la fogata, que parpadea.
func _resplandor(capa: Sprite2D, centro: Vector2) -> void:
	for radio: float in [40.0, 24.0]:
		var luz: Polygon2D = _elipse(centro - Vector2(0, 3), Vector2(radio, radio * 0.42), Color(1.0, 0.6, 0.2, 0.13))
		capa.add_child(luz)
		var tween: Tween = luz.create_tween().set_loops()
		for alfa: float in [0.5, 1.0, 0.7, 0.9]:
			tween.tween_property(luz, "modulate:a", alfa, 0.12 + radio * 0.002)


# ------------------------------------------------------------------ partículas

## Formas de las partículas, hechas una sola vez: miden 1 píxel del juego y las partículas las escalan.
## El juego se dibuja a ×4, así que son redondas y suaves en vez de cuadros.
static var _punto: Texture2D
static var _bocanada: Texture2D


## Un disco de borde limpio: gotas, brasas, chispas, nieve.
static func textura_punto() -> Texture2D:
	if _punto == null:
		_punto = _forma(16, [Vector3(0, 0, 1.0)], 4.0, false)
	return _punto


## Una bocanada de humo: varios bultos, más clara arriba y blanda en el borde.
static func textura_humo() -> Texture2D:
	if _bocanada == null:
		_bocanada = _forma(48, [Vector3(0, 0.12, 0.6), Vector3(-0.36, 0.2, 0.42), Vector3(0.36, 0.16, 0.46),
				Vector3(-0.14, -0.3, 0.44), Vector3(0.24, -0.24, 0.4)], 1.5, true)
	return _bocanada


static func _forma(lado: int, bultos: Array, dureza: float, sombreada: bool) -> ImageTexture:
	var imagen: Image = Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	var centro: float = (lado - 1) / 2.0
	for y: int in lado:
		for x: int in lado:
			var punto: Vector2 = Vector2(x - centro, y - centro) / (lado / 2.0)
			var alfa: float = 0.0
			for bulto: Vector3 in bultos:
				var d: float = punto.distance_to(Vector2(bulto.x, bulto.y)) / bulto.z
				alfa = maxf(alfa, clampf((1.0 - d) * dureza, 0.0, 1.0))
			var luz: float = clampf(1.08 - 0.32 * (punto.y + 1.0) / 2.0 - 0.1 * (punto.x + 1.0) / 2.0, 0.0, 1.0) if sombreada else 1.0
			imagen.set_pixel(x, y, Color(luz, luz, luz, alfa))
	imagen.generate_mipmaps()
	var textura: ImageTexture = ImageTexture.create_from_image(imagen)
	textura.set_size_override(Vector2i(1, 1))
	return textura


## Partículas de humo: bocanadas giradas al azar, más grandes que un punto.
func _como_humo(p: CPUParticles2D, crecer: float = 1.7) -> CPUParticles2D:
	p.texture = textura_humo()
	p.scale_amount_min *= crecer
	p.scale_amount_max *= crecer
	p.angle_min = 0.0
	p.angle_max = 360.0
	return p


## Partículas de piedra (la del autor): giran y caen; `caliente` las pone al rojo y se enfrían al caer.
func _como_piedras(p: CPUParticles2D, tamano: Vector2, caliente: bool) -> CPUParticles2D:
	p.texture = TexturaHD.cargar(RUTA % "dd2_piedra")
	p.scale_amount_min = tamano.x
	p.scale_amount_max = tamano.y
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.color_ramp = _degradado(Color(1.6, 0.8, 0.4), Color(0.45, 0.36, 0.34)) if caliente else _degradado(Color(0.8, 0.72, 0.66), Color(0.62, 0.56, 0.52, 0.0))
	return p


func _particulas(padre: Node2D, sitio: Vector2, cuantas: int, vida: float, velocidad: Vector2, gravedad: Vector2 = Vector2.ZERO) -> CPUParticles2D:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.texture = textura_punto()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.position = sitio
	p.amount = cuantas
	p.lifetime = vida
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2.ONE
	p.direction = Vector2.UP
	p.initial_velocity_min = velocidad.x
	p.initial_velocity_max = velocidad.y
	p.gravity = gravedad
	padre.add_child(p)
	return p


## Salen todas de golpe, y se borra.
func _estallido(capa: Sprite2D, sitio: Vector2, cuantas: int, vida: float, velocidad: Vector2, gravedad: Vector2 = Vector2.ZERO) -> CPUParticles2D:
	var p: CPUParticles2D = _particulas(capa, sitio, cuantas, vida, velocidad, gravedad)
	p.one_shot = true
	p.explosiveness = 0.9
	p.finished.connect(p.queue_free)
	return p


## Humo que sube del cráter y chispas de lava que saltan.
func _crater(capa: Sprite2D, sitio: Vector2) -> void:
	var humo: CPUParticles2D = _particulas(capa, sitio, 20, 3.2, Vector2(8, 13), Vector2(4, 0))
	humo.scale_amount_min = 4.0
	humo.scale_amount_max = 9.0
	humo.color_ramp = _degradado(Color("#7A6258"), Color(0.62, 0.5, 0.45, 0.0))
	_como_humo(humo)
	var chispas: CPUParticles2D = _particulas(capa, sitio, 12, 1.1, Vector2(26, 44), Vector2(0, 60))
	chispas.spread = 32.0
	chispas.scale_amount_max = 2.0
	chispas.color_ramp = _degradado(Color("#FFE07A"), Color("#D8401E"))
	for p: CPUParticles2D in [humo, chispas]:
		p.preprocess = p.lifetime
		p.emission_rect_extents = Vector2(5, 1)


func _fuego(capa: Node2D, sitio: Vector2) -> void:
	var p: CPUParticles2D = _particulas(capa, sitio, 24, 1.4, Vector2(10, 30), Vector2(3, -8))
	p.emission_rect_extents = Vector2(4, 1)
	p.spread = 18.0
	p.scale_amount_max = 2.0
	p.color_ramp = _degradado(Color("#FFE07A"), Color(0.9, 0.3, 0.1, 0.0))


func _salpicar(capa: Sprite2D, sitio: Vector2) -> void:
	var p: CPUParticles2D = _estallido(capa, sitio, 16, 0.6, Vector2(30, 60), Vector2(0, 160))
	p.spread = 35.0
	p.scale_amount_max = 2.0
	p.color = Color("#B8F0E8")


func _brasas(capa: Sprite2D, sitio: Vector2) -> void:
	var p: CPUParticles2D = _estallido(capa, sitio, 34, 1.5, Vector2(25, 80), Vector2(0, 70))
	p.spread = 70.0
	p.scale_amount_max = 3.0
	p.color_ramp = _degradado(Color("#FFE07A"), Color("#D8401E"))


func _fuente_de_lava(capa: Sprite2D) -> void:
	var p: CPUParticles2D = _particulas(capa, Vector2(136, 106), 46, 1.3, Vector2(80, 150), Vector2(0, 130))
	capa.move_child(p, 0)
	p.emission_rect_extents = Vector2(14, 2)
	p.spread = 16.0
	p.scale_amount_max = 4.0
	p.color_ramp = _degradado(Color("#FFF0A0"), Color("#D8401E"))


func _ceniza() -> void:
	var p: CPUParticles2D = _particulas(self, Vector2(140, -4), 26, 5.0, Vector2(16, 34))
	p.preprocess = p.lifetime
	p.emission_rect_extents = Vector2(140, 1)
	p.direction = Vector2(-0.4, 1)
	p.color = Color("#F08848")


func _hojas_al_viento(color: Color) -> void:
	var p: CPUParticles2D = _particulas(self, Vector2(-6, 50), 14, 6.0, Vector2(30, 52), Vector2(0, 2))
	p.preprocess = p.lifetime
	p.emission_rect_extents = Vector2(2, 46)
	p.direction = Vector2.RIGHT
	p.spread = 14.0
	p.scale_amount_max = 2.0
	p.color = color


## Llamas u hojas (`dibujo`, con sus `cuadros`) que salen de la boca durante unos `segundos`.
func _chorro(capa: Sprite2D, boca: Vector2, direccion: Vector2, dibujo: String, cuadros: int, segundos: float) -> void:
	var p: CPUParticles2D = _particulas(capa, boca, 26 if cuadros > 1 else 14, 0.45, Vector2(105, 135))
	p.texture = load(RUTA_EFECTO % dibujo)
	p.direction = direccion
	p.spread = 9.0 if cuadros > 1 else 16.0
	if cuadros > 1:
		var animado: CanvasItemMaterial = CanvasItemMaterial.new()
		animado.particles_animation = true
		animado.particles_anim_h_frames = cuadros
		animado.particles_anim_v_frames = 1
		animado.particles_anim_loop = true
		p.material = animado
		p.anim_speed_min = 3.0
		p.anim_speed_max = 3.0
	else:
		p.angle_max = 360.0
	_en(segundos, func() -> void: p.emitting = false)


## Una roca que cae y revienta: destello en el suelo, esquirlas, polvo y brasas.
func _impacto(capa: Node2D, sitio: Vector2, fuerza: float = 1.0) -> void:
	var luz: Polygon2D = _elipse(sitio, Vector2(14, 5) * fuerza, Color(1.0, 0.75, 0.35, 0.55))
	capa.add_child(luz)
	var apaga: Tween = luz.create_tween()
	apaga.tween_property(luz, "modulate:a", 0.0, 0.7)
	apaga.tween_callback(luz.queue_free)
	var esquirlas: CPUParticles2D = _estallido(capa, sitio - Vector2(0, 2), int(10 * fuerza), 1.0, Vector2(40, 95) * fuerza, Vector2(0, 240))
	esquirlas.spread = 75.0
	_como_piedras(esquirlas, Vector2(0.14, 0.32), true)
	var nube: CPUParticles2D = _estallido(capa, sitio - Vector2(0, 3), 8, 1.1, Vector2(8, 22), Vector2(0, -6))
	nube.spread = 90.0
	nube.scale_amount_min = 3.0
	nube.scale_amount_max = 6.0 * fuerza
	nube.color_ramp = _degradado(Color(0.42, 0.34, 0.32, 0.9), Color(0.3, 0.27, 0.27, 0.0))
	_como_humo(nube)


## Chispas de luz que suben alrededor de quien evoluciona.
func _chispas_de_luz(capa: Node2D, sitio: Vector2, ancho: float, segundos: float) -> void:
	var p: CPUParticles2D = _particulas(capa, sitio, 26, 1.0, Vector2(14, 30), Vector2(0, -10))
	p.emission_rect_extents = Vector2(ancho / 2.0, 3)
	p.spread = 20.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	p.color_ramp = _degradado(Color("#FFFFFF"), Color(0.7, 0.86, 1.0, 0.0))
	_en(segundos, func() -> void: p.emitting = false)
	_en(segundos + 1.2, p.queue_free)


## La evolución, como en el combate: el dino se vuelve una silueta blanca que cambia entre su forma
## y la nueva, cada vez más deprisa; al final, un destello y la nueva forma con sus colores.
func _evolucionar(dino: DinoVivo, id: String) -> void:
	var antes: Texture2D = dino.texture
	var despues: Texture2D = Catalogo.textura_dino(StringName(id))
	var capa: Node2D = dino.get_parent() as Node2D
	var ancho: float = despues.get_width() * absf(dino.scale.x)
	Sonido.suceso(&"nota_grave")
	_chispas_de_luz(capa, dino.position, ancho, 1.6)
	var tween: Tween = dino.create_tween()
	tween.tween_property(dino, "blanco", 1.0, 0.35)
	for pausa: float in [0.3, 0.24, 0.18, 0.14, 0.11, 0.09, 0.07, 0.06]:
		tween.tween_callback(func() -> void: _poner_dibujo(dino, despues if dino.texture == antes else antes))
		tween.tween_interval(pausa)
	tween.tween_callback(func() -> void:
		_poner_dibujo(dino, despues)
		Sonido.suceso(&"destello")
		_destello(Color("#F2F6FF"), 0.75)
		var estalla: CPUParticles2D = _estallido(capa, dino.position - Vector2(0, despues.get_height() * absf(dino.scale.y) / 2.0), 30, 0.8, Vector2(30, 70))
		estalla.spread = 180.0
		estalla.scale_amount_max = 2.0
		estalla.color_ramp = _degradado(Color.WHITE, Color(0.7, 0.86, 1.0, 0.0)))
	tween.tween_property(dino, "blanco", 0.0, 0.6)


func _poner_dibujo(dino: DinoVivo, dibujo: Texture2D) -> void:
	dino.texture = dibujo
	dino.offset = Vector2(-floorf(dibujo.get_width() / 2.0), dino.hundido - dibujo.get_height())


func _degradado(desde: Color, hasta: Color) -> Gradient:
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, desde)
	degradado.set_color(1, hasta)
	return degradado
