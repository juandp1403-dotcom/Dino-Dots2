class_name RedLanzada
extends Node2D
## La red lanzada a un dino salvaje (objetos.md, Redes; GDD 6.3.1).
## 1. Vuela en arco desde el jugador, girando, con el dibujo de su icono.
## 2. Cae sobre el salvaje: el dino desaparece dentro y queda la red cerrada, un bulto oscuro que se
##    mueve (assets/sprites_hd/ui/redes/<id>.png).
## 3. Se sacude una vez por cada sacudida que aguantó.
## 4. Si lo atrapa: destellos y se queda quieta. Si no, el dino la rompe a su manera, según su tipo:
##    el fuego la quema, el agua la empapa y la arrastra, el hielo la congela y la parte en esquirlas,
##    el rayo la chamusca a chispazos, la planta la revienta con hojas, la tierra la sacude en polvo,
##    el viento se la lleva, la lucha la rasga en dos, el hierro la corta en pedazos y el dragón la
##    deshace con energía.
## Uso: var red := RedLanzada.new(id, sprite_rival); padre.add_child(red)
##      await red.lanzar(origen, suelo, sacudidas, atrapado)

const RUTA_ICONO: String = "res://assets/sprites/ui/objetos/%s.png"
const RUTA_CERRADA: String = "res://assets/sprites/ui/redes/%s.png"
const RUTA_PIEZA: String = "res://assets/sprites/ui/golpe_%s.png"
## Tamaño (en píxeles del juego) del icono al salir y al llegar, y de la red cerrada.
const TAMANO_VUELO_INICIO: float = 10.0
const TAMANO_VUELO_FIN: float = 26.0
const TAMANO_CERRADA: float = 38.0
const SEGUNDOS_VUELO: float = 0.45
const SEGUNDOS_SACUDIDA: float = 0.32
const ALTURA_ARCO: float = 40.0
## La clave de las piezas (golpe_<clave>.png) de cada tipo.
const CLAVE_TIPO: Dictionary[String, String] = {
	"Fuego": "fuego", "Agua": "agua", "Planta": "planta", "Tierra": "tierra", "Normal": "normal",
	"Hielo": "hielo", "Eléctrico": "electrico", "Volador": "volador", "Lucha": "lucha",
	"Hierro": "hierro", "Dragón": "dragon",
}

var id: StringName
var tipo: String
var _rival: Control
var _red: Sprite2D
var _escala_rival: Vector2


func _init(p_id: StringName, rival: Control) -> void:
	id = p_id
	_rival = rival
	var especie: DinoEspecie = rival.get(&"especie")
	tipo = especie.tipo if especie != null else "Normal"


## `suelo`: el punto del suelo donde cae (el centro de la plataforma del salvaje).
func lanzar(origen: Vector2, suelo: Vector2, sacudidas: int, atrapado: bool) -> void:
	_red = Sprite2D.new()
	_red.texture = _textura(RUTA_ICONO)
	TexturaHD.filtrar(_red)
	add_child(_red)
	await _volar(origen, suelo + Vector2(0, -22))
	await _envolver(suelo)
	for i: int in sacudidas:
		await _sacudir()
	if atrapado:
		await _atrapar()
	else:
		await _romper()


func _textura(ruta: String) -> Texture2D:
	var textura: Texture2D = TexturaHD.cargar(ruta % id)
	return textura if textura != null else TexturaHD.cargar(ruta % Objetos.RED)


func _escala(tamano: float) -> Vector2:
	return Vector2.ONE * tamano / maxf(_red.texture.get_width(), 1.0)


# ------------------------------------------------------------------ vuelo y caída

func _volar(origen: Vector2, destino: Vector2) -> void:
	_red.position = origen
	_red.scale = _escala(TAMANO_VUELO_INICIO)
	Sonido.efecto(&"red_lanzar")
	var vuelo: Tween = create_tween().set_parallel()
	vuelo.tween_method(func(t: float) -> void:
		_red.position = origen.lerp(destino, t) + Vector2(0, -ALTURA_ARCO * sin(PI * t)), 0.0, 1.0, SEGUNDOS_VUELO)
	vuelo.tween_property(_red, "scale", _escala(TAMANO_VUELO_FIN), SEGUNDOS_VUELO)
	vuelo.tween_property(_red, "rotation", TAU * 1.5, SEGUNDOS_VUELO)
	await vuelo.finished
	_red.rotation = 0.0


## La red se abre sobre el dino, el dino se encoge dentro y la red cae cerrada al suelo.
func _envolver(suelo: Vector2) -> void:
	var abrir: Tween = create_tween().set_parallel()
	abrir.tween_property(_red, "scale", _escala(TAMANO_VUELO_FIN) * 1.5, 0.1)
	abrir.tween_property(_red, "modulate:a", 0.85, 0.1)
	await abrir.finished
	# El dino, encogido hacia la red.
	_escala_rival = _rival.scale
	_rival.pivot_offset = Vector2(_rival.size.x / 2.0, _rival.size.y - 4.0)
	var dentro: Tween = create_tween().set_parallel()
	dentro.tween_property(_rival, "scale", _escala_rival * Vector2(0.3, 0.3), 0.16)
	dentro.tween_property(_rival, "modulate", Color(0.2, 0.2, 0.25, 0.0), 0.16)
	await dentro.finished
	# Cerrada: el bulto cae y se aplasta un poco al tocar el suelo.
	_red.texture = _textura(RUTA_CERRADA)
	_red.modulate.a = 1.0
	var normal: Vector2 = _escala(TAMANO_CERRADA)
	_red.offset = Vector2(0, -_red.texture.get_height() / 2.0)   # se apoya por abajo
	_red.position = suelo + Vector2(0, -12)
	_red.scale = normal * 0.8
	var caer: Tween = create_tween()
	caer.set_parallel()
	caer.tween_property(_red, "position:y", suelo.y + 4.0, 0.14).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	caer.tween_property(_red, "scale", normal, 0.14)
	caer.set_parallel(false)
	caer.tween_property(_red, "scale", normal * Vector2(1.15, 0.85), 0.06)
	caer.tween_property(_red, "scale", normal, 0.1)
	await caer.finished
	_polvo(_red.position, Color(1, 1, 1, 0.8), 6)
	_red.set_meta(&"normal", normal)


## El bulto se ladea y se estira: algo forcejea dentro.
func _sacudir() -> void:
	Sonido.efecto(&"red_sacudida")
	var normal: Vector2 = _red.get_meta(&"normal")
	var sacudida: Tween = create_tween()
	sacudida.tween_property(_red, "rotation", 0.22, SEGUNDOS_SACUDIDA * 0.25)
	sacudida.parallel().tween_property(_red, "scale", normal * Vector2(0.92, 1.1), SEGUNDOS_SACUDIDA * 0.25)
	sacudida.tween_property(_red, "rotation", -0.22, SEGUNDOS_SACUDIDA * 0.5)
	sacudida.parallel().tween_property(_red, "scale", normal * Vector2(1.08, 0.92), SEGUNDOS_SACUDIDA * 0.5)
	sacudida.tween_property(_red, "rotation", 0.0, SEGUNDOS_SACUDIDA * 0.25)
	sacudida.parallel().tween_property(_red, "scale", normal, SEGUNDOS_SACUDIDA * 0.25)
	sacudida.tween_interval(0.25)
	await sacudida.finished


# ------------------------------------------------------------------ atrapado

func _atrapar() -> void:
	Sonido.efecto(&"atrapado")
	var normal: Vector2 = _red.get_meta(&"normal")
	var quieto: Tween = create_tween()
	quieto.tween_property(_red, "scale", normal * Vector2(1.1, 0.88), 0.08)
	quieto.tween_property(_red, "scale", normal, 0.12)
	await quieto.finished
	# Tres estrellas suben desde la red cerrada.
	for i: int in 3:
		var estrella: Sprite2D = Sprite2D.new()
		estrella.texture = _estrella()
		estrella.position = _red.position + Vector2(-12 + i * 12, -30)
		add_child(estrella)
		var sube: Tween = estrella.create_tween().set_parallel()
		sube.tween_property(estrella, "position:y", estrella.position.y - 14.0, 0.5).set_ease(Tween.EASE_OUT)
		sube.tween_property(estrella, "rotation", 1.6, 0.5)
		sube.tween_property(estrella, "modulate:a", 0.0, 0.2).set_delay(0.35)
		sube.chain().tween_callback(estrella.queue_free)
		await get_tree().create_timer(0.08).timeout
	await get_tree().create_timer(0.5).timeout


# ------------------------------------------------------------------ roto, según el tipo

func _romper() -> void:
	Sonido.efecto(&"red_rota")
	match tipo:
		"Fuego":
			await _quemar()
		"Agua":
			await _empapar()
		"Hielo":
			await _congelar()
		"Eléctrico":
			await _chamuscar()
		"Planta":
			await _reventar_hojas()
		"Tierra":
			await _polvo_y_tierra()
		"Volador":
			await _llevarse_al_viento()
		"Lucha":
			await _rasgar()
		"Hierro":
			await _cortar()
		"Dragón":
			await _deshacer()
		_:
			await _desgarrar()
	_red.queue_free()


## El dino sale de la red de un salto (lo que todas comparten).
func _salir(segundos: float = 0.18) -> void:
	var salir: Tween = create_tween().set_parallel()
	salir.tween_property(_rival, "scale", _escala_rival, segundos).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	salir.tween_property(_rival, "modulate", Color.WHITE, segundos)
	await salir.finished


func _quemar() -> void:
	var arde: Tween = create_tween()
	arde.tween_property(_red, "modulate", Color(1.6, 0.8, 0.3), 0.12)
	await arde.finished
	var brasas: CPUParticles2D = _particulas(_textura_pieza("fuego"), 18, _red.position + Vector2(0, -12))
	brasas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	brasas.emission_rect_extents = Vector2(14, 8)
	brasas.direction = Vector2.UP
	brasas.spread = 25.0
	brasas.initial_velocity_min = 20.0
	brasas.initial_velocity_max = 45.0
	brasas.gravity = Vector2(0, -60)
	brasas.lifetime = 0.8
	brasas.explosiveness = 0.3
	brasas.emitting = true
	var ceniza: Tween = create_tween().set_parallel()
	ceniza.tween_property(_red, "modulate", Color(0.15, 0.1, 0.08, 1.0), 0.35)
	ceniza.tween_property(_red, "scale", _red.scale * Vector2(0.85, 0.5), 0.45).set_delay(0.15)
	ceniza.chain().tween_property(_red, "modulate:a", 0.0, 0.15)
	await get_tree().create_timer(0.2).timeout
	await _salir()
	if ceniza.is_running():
		await ceniza.finished


func _empapar() -> void:
	var gotas: CPUParticles2D = _particulas(_textura_pieza("agua"), 16, _red.position + Vector2(0, -16))
	gotas.direction = Vector2.UP
	gotas.spread = 60.0
	gotas.initial_velocity_min = 50.0
	gotas.initial_velocity_max = 90.0
	gotas.gravity = Vector2(0, 220)
	gotas.emitting = true
	var mojada: Tween = create_tween().set_parallel()
	mojada.tween_property(_red, "modulate", Color(0.55, 0.7, 1.1), 0.12)
	mojada.tween_property(_red, "position:y", _red.position.y + 10.0, 0.4).set_delay(0.12).set_ease(Tween.EASE_IN)
	mojada.tween_property(_red, "scale", _red.scale * Vector2(1.25, 0.4), 0.4).set_delay(0.12)
	mojada.tween_property(_red, "modulate:a", 0.0, 0.25).set_delay(0.3)
	await get_tree().create_timer(0.1).timeout
	await _salir()
	if mojada.is_running():
		await mojada.finished


func _congelar() -> void:
	var hielo: Tween = create_tween()
	hielo.tween_property(_red, "modulate", Color(0.75, 1.05, 1.5), 0.15)
	hielo.tween_interval(0.25)
	await hielo.finished
	# Se parte en esquirlas de hielo y trozos de red.
	var esquirlas: CPUParticles2D = _particulas(_textura_pieza("hielo"), 16, _red.position + Vector2(0, -14))
	esquirlas.initial_velocity_min = 50.0
	esquirlas.initial_velocity_max = 90.0
	esquirlas.gravity = Vector2(0, 160)
	esquirlas.angular_velocity_max = 300.0
	esquirlas.emitting = true
	_trozos(4, Color(0.75, 1.05, 1.5), 70.0, 200.0)
	_red.visible = false
	await _salir(0.12)
	await get_tree().create_timer(0.4).timeout


func _chamuscar() -> void:
	var chispas: CPUParticles2D = _particulas(_textura_pieza("electrico"), 20, _red.position + Vector2(0, -14))
	chispas.lifetime = 0.35
	chispas.explosiveness = 0.2
	chispas.initial_velocity_min = 60.0
	chispas.initial_velocity_max = 100.0
	chispas.emitting = true
	for i: int in 6:
		_red.modulate = Color(2.0, 1.9, 0.8) if i % 2 == 0 else Color(0.35, 0.35, 0.4)
		await get_tree().create_timer(0.06).timeout
	var humo: Tween = create_tween().set_parallel()
	humo.tween_property(_red, "modulate", Color(0.12, 0.12, 0.14, 0.0), 0.3)
	humo.tween_property(_red, "scale", _red.scale * 1.15, 0.3)
	await _salir()
	if humo.is_running():
		await humo.finished


func _reventar_hojas() -> void:
	var estirar: Tween = create_tween()
	estirar.tween_property(_red, "scale", _red.scale * Vector2(0.85, 1.3), 0.12)
	await estirar.finished
	var hojas: CPUParticles2D = _particulas(_textura_pieza("planta"), 18, _red.position + Vector2(0, -16))
	hojas.initial_velocity_min = 40.0
	hojas.initial_velocity_max = 75.0
	hojas.gravity = Vector2(0, 45)
	hojas.angular_velocity_min = -400.0
	hojas.angular_velocity_max = 400.0
	hojas.lifetime = 0.9
	hojas.emitting = true
	_trozos(4, Color(0.9, 1.05, 0.8), 60.0, 120.0)
	_red.visible = false
	await _salir()
	await get_tree().create_timer(0.45).timeout


func _polvo_y_tierra() -> void:
	for i: int in 3:
		var temblor: Tween = create_tween()
		temblor.tween_property(_red, "position:x", _red.position.x + 3.0, 0.03)
		temblor.tween_property(_red, "position:x", _red.position.x - 3.0, 0.06)
		temblor.tween_property(_red, "position:x", _red.position.x, 0.03)
		await temblor.finished
	var rocas: CPUParticles2D = _particulas(_textura_pieza("tierra"), 14, _red.position + Vector2(0, -12))
	rocas.direction = Vector2.UP
	rocas.spread = 75.0
	rocas.initial_velocity_min = 60.0
	rocas.initial_velocity_max = 95.0
	rocas.gravity = Vector2(0, 260)
	rocas.angular_velocity_max = 250.0
	rocas.emitting = true
	_polvo(_red.position, Color(0.78, 0.66, 0.5, 0.9), 12)
	_trozos(4, Color(0.85, 0.75, 0.6), 55.0, 260.0)
	_red.visible = false
	await _salir()
	await get_tree().create_timer(0.45).timeout


func _llevarse_al_viento() -> void:
	var plumas: CPUParticles2D = _particulas(_textura_pieza("volador"), 12, _red.position + Vector2(0, -14))
	plumas.direction = Vector2(1, -1)
	plumas.spread = 40.0
	plumas.initial_velocity_min = 50.0
	plumas.initial_velocity_max = 80.0
	plumas.gravity = Vector2(0, 30)
	plumas.angular_velocity_max = 300.0
	plumas.lifetime = 0.9
	plumas.emitting = true
	var viento: Tween = create_tween().set_parallel()
	viento.tween_property(_red, "position", _red.position + Vector2(60, -50), 0.5).set_ease(Tween.EASE_IN)
	viento.tween_property(_red, "rotation", 2.5, 0.5)
	viento.tween_property(_red, "scale", _red.scale * 0.6, 0.5)
	viento.tween_property(_red, "modulate:a", 0.0, 0.3).set_delay(0.2)
	await _salir()
	if viento.is_running():
		await viento.finished


## Lucha: la rasga en dos mitades que salen volando.
func _rasgar() -> void:
	var tirar: Tween = create_tween()
	tirar.tween_property(_red, "scale", _red.scale * Vector2(1.3, 0.95), 0.12)
	await tirar.finished
	var golpe: CPUParticles2D = _particulas(_textura_pieza("lucha"), 6, _red.position + Vector2(0, -14))
	golpe.initial_velocity_min = 40.0
	golpe.initial_velocity_max = 60.0
	golpe.emitting = true
	var ancho: float = _red.texture.get_width()
	var alto: float = _red.texture.get_height()
	for lado: int in [-1, 1]:
		var mitad: Sprite2D = _pedazo(Rect2(0.0 if lado < 0 else ancho / 2.0, 0, ancho / 2.0, alto))
		mitad.offset = Vector2(lado * ancho / 4.0, -alto / 2.0)
		var vuela: Tween = mitad.create_tween().set_parallel()
		vuela.tween_property(mitad, "position", mitad.position + Vector2(lado * 40.0, -18.0), 0.4).set_ease(Tween.EASE_OUT)
		vuela.tween_property(mitad, "rotation", lado * 0.9, 0.4)
		vuela.tween_property(mitad, "modulate:a", 0.0, 0.2).set_delay(0.25)
		vuela.chain().tween_callback(mitad.queue_free)
	_red.visible = false
	await _salir(0.14)
	await get_tree().create_timer(0.4).timeout


func _cortar() -> void:
	var chispas: CPUParticles2D = _particulas(_textura_pieza("hierro"), 14, _red.position + Vector2(0, -14))
	chispas.initial_velocity_min = 70.0
	chispas.initial_velocity_max = 110.0
	chispas.gravity = Vector2(0, 240)
	chispas.color = Color(1.4, 1.2, 0.8)
	chispas.emitting = true
	_trozos(6, Color(0.85, 0.85, 0.95), 75.0, 280.0)
	_red.visible = false
	await _salir(0.12)
	await get_tree().create_timer(0.45).timeout


func _deshacer() -> void:
	var onda: Node2D = _onda(_red.position + Vector2(0, -14), CartaDino.color_de_tipo("Dragón").lightened(0.3))
	var energia: CPUParticles2D = _particulas(_textura_pieza("dragon"), 16, _red.position + Vector2(0, -14))
	energia.direction = Vector2.UP
	energia.gravity = Vector2(0, -80)
	energia.initial_velocity_min = 30.0
	energia.initial_velocity_max = 60.0
	energia.emitting = true
	var deshacer: Tween = create_tween().set_parallel()
	deshacer.tween_property(_red, "modulate", Color(1.2, 0.8, 1.8, 0.0), 0.35)
	deshacer.tween_property(_red, "scale", _red.scale * 1.4, 0.35)
	await _salir()
	if deshacer.is_running():
		await deshacer.finished
	onda.queue_free()


func _desgarrar() -> void:
	var piezas: CPUParticles2D = _particulas(_textura_pieza("normal"), 10, _red.position + Vector2(0, -14))
	piezas.emitting = true
	_trozos(4, Color.WHITE, 60.0, 180.0)
	_red.visible = false
	await _salir()
	await get_tree().create_timer(0.4).timeout


# ------------------------------------------------------------------ piezas

static var _textura_estrella: Texture2D


## Una estrella de cuatro puntas, amarilla con el centro blanco (7×7).
static func _estrella() -> Texture2D:
	if _textura_estrella == null:
		var imagen: Image = Image.create(7, 7, false, Image.FORMAT_RGBA8)
		var amarillo: Color = Color("#F8D848")
		var borde: Color = Color("#8A5A10")
		for k: int in 7:
			imagen.set_pixel(3, k, amarillo)
			imagen.set_pixel(k, 3, amarillo)
		for p: Vector2i in [Vector2i(3, 0), Vector2i(3, 6), Vector2i(0, 3), Vector2i(6, 3)]:
			imagen.set_pixelv(p, borde)
		for p: Vector2i in [Vector2i(2, 2), Vector2i(4, 2), Vector2i(2, 4), Vector2i(4, 4)]:
			imagen.set_pixelv(p, amarillo.darkened(0.2))
		imagen.set_pixel(3, 3, Color.WHITE)
		_textura_estrella = ImageTexture.create_from_image(imagen)
	return _textura_estrella


func _textura_pieza(clave: String) -> Texture2D:
	var ruta: String = RUTA_PIEZA % clave
	return load(ruta) if ResourceLoader.exists(ruta) else load(RUTA_PIEZA % "normal")


func _particulas(textura: Texture2D, cuantas: int, posicion: Vector2) -> CPUParticles2D:
	var piezas: CPUParticles2D = CPUParticles2D.new()
	piezas.texture = textura
	piezas.one_shot = true
	piezas.emitting = false
	piezas.explosiveness = 0.85
	piezas.amount = cuantas
	piezas.lifetime = 0.6
	piezas.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	piezas.emission_sphere_radius = 10.0
	piezas.direction = Vector2.UP
	piezas.spread = 180.0
	piezas.initial_velocity_min = 40.0
	piezas.initial_velocity_max = 70.0
	piezas.position = posicion
	add_child(piezas)
	piezas.finished.connect(piezas.queue_free)
	return piezas


## Un pedazo de la red cerrada (región en píxeles del juego), en el mismo sitio y tamaño.
func _pedazo(region: Rect2) -> Sprite2D:
	var pedazo: Sprite2D = Sprite2D.new()
	pedazo.texture = _red.texture
	TexturaHD.filtrar(pedazo)
	pedazo.region_enabled = true
	pedazo.region_rect = region
	pedazo.position = _red.position
	pedazo.scale = _red.scale
	pedazo.modulate = _red.modulate
	add_child(pedazo)
	return pedazo


## La red en `cuantos` trozos que saltan y caen.
func _trozos(cuantos: int, color: Color, velocidad: float, gravedad: float) -> void:
	var ancho: float = _red.texture.get_width()
	var alto: float = _red.texture.get_height()
	var columnas: int = 2 if cuantos <= 4 else 3
	var filas: int = ceili(float(cuantos) / columnas)
	var tam: Vector2 = Vector2(ancho / columnas, alto / filas)
	for i: int in cuantos:
		var celda: Vector2 = Vector2(i % columnas, i / columnas)
		var trozo: Sprite2D = _pedazo(Rect2(celda * tam, tam))
		trozo.modulate = color
		# Centro del trozo, relativo al pie de la red.
		var centro: Vector2 = (celda + Vector2(0.5, 0.5)) * tam - Vector2(ancho / 2.0, alto)
		trozo.offset = centro
		var direccion: Vector2 = Vector2(centro.x, centro.y + alto / 2.0).normalized()
		var salto: Vector2 = direccion * velocidad + Vector2(randf_range(-10, 10), -velocidad * 0.6)
		var giro: float = randf_range(-6.0, 6.0)
		var inicio: Vector2 = trozo.position
		var vuela: Tween = trozo.create_tween().set_parallel()
		vuela.tween_method(func(t: float) -> void:
			trozo.position = inicio + salto * t + Vector2(0, 0.5 * gravedad * t * t)
			trozo.rotation = giro * t, 0.0, 0.55, 0.55)
		vuela.tween_property(trozo, "modulate:a", 0.0, 0.25).set_delay(0.3)
		vuela.chain().tween_callback(trozo.queue_free)


## Una nube de polvo a ras de suelo.
func _polvo(posicion: Vector2, color: Color, cuantas: int) -> void:
	var polvo: CPUParticles2D = CPUParticles2D.new()
	polvo.one_shot = true
	polvo.explosiveness = 0.9
	polvo.amount = cuantas
	polvo.lifetime = 0.45
	polvo.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	polvo.emission_rect_extents = Vector2(16, 1)
	polvo.direction = Vector2.UP
	polvo.spread = 80.0
	polvo.initial_velocity_min = 12.0
	polvo.initial_velocity_max = 28.0
	polvo.gravity = Vector2(0, 20)
	polvo.scale_amount_min = 2.0
	polvo.scale_amount_max = 3.5
	var rampa: Gradient = Gradient.new()
	rampa.set_color(0, color)
	rampa.set_color(1, Color(color, 0.0))
	polvo.color_ramp = rampa
	polvo.position = posicion
	add_child(polvo)
	polvo.emitting = true
	polvo.finished.connect(polvo.queue_free)


## Un anillo de energía que se expande.
func _onda(posicion: Vector2, color: Color) -> Node2D:
	var onda: Node2D = Node2D.new()
	onda.position = posicion
	add_child(onda)
	var radio: Array[float] = [4.0]
	onda.draw.connect(func() -> void:
		onda.draw_arc(Vector2.ZERO, radio[0], 0.0, TAU, 32, Color(color, clampf(1.0 - radio[0] / 34.0, 0.0, 1.0)), 2.0))
	var crece: Tween = onda.create_tween()
	crece.tween_method(func(r: float) -> void:
		radio[0] = r
		onda.queue_redraw(), 4.0, 34.0, 0.35)
	return onda
