class_name EscenaIntro
extends EscenaViva
## El guion de las 6 escenas de la cinemática inicial de Dino-dots 2 (`cinematica.md`): qué hace cada dino y cada
## persona, y cuándo. Cada capa del paisaje se mueve con la cámara según su distancia (paralaje); la cámara la mueve
## cada escena a su manera: sube en la caída y en Tova, se desliza en los refugios, se acerca en el choque.

const PANTALLA: Vector2 = Vector2(240, 160)
## [nombre de la capa, cuánto la mueve la cámara]. Los fondos salen de las imágenes del autor (`fondos_intro.py`).
const CAPAS_DD2: Array[Array] = [
	[["fondo", 1.0]],
	[["fondo", 1.0]],
	[["fondo", 1.0]],
	[["fondo", 1.0]],
	[["fondo", 0.0]],
	[],
]
## Dónde pisan los personajes en el fondo de cada escena (y en píxeles de la imagen).
const PISO: Array[float] = [148.0, 118.0, 120.0, 384.0, 122.0, 0.0]
const OSCURO: Color = Color(0.16, 0.12, 0.14)
const OJOS_ROJOS: Color = Color("#ff3a2a")
const CENIZA_GRIS: Color = Color("#9a9496")
const BRASA: Color = Color("#ff8a3a")
const JUNTO_AL_FUEGO: Color = Color(1.0, 0.82, 0.66)
const CRATERES_1: Array[Vector2] = [Vector2(70, 58), Vector2(152, 80), Vector2(205, 90)]
const CRATER_TOVA: Vector2 = Vector2(124, 70)
## Ojos (en píxeles de su sprite) de las bestias, para que brillen rojos.
const OJOS: Dictionary = {"mamuthus": [Vector2(24, 15)], "saberbeast": [Vector2(21, 8)], "arctodus": [Vector2(15, 11), Vector2(22, 11)]}
## Escala de los dinos cercanos en cada escena, la misma para todos: conservan los tamaños de combate entre
## especies (un evolucionado es más grande que su base) y quedan grandes al lado de la gente chibi.
## Los lejanos (el vigía, los que pastan en el valle) van más pequeños por la distancia.
const ESCALA: Array[float] = [0.78, 0.7, 0.8, 0.66, 0.6, 0.6]
## Píxeles de abajo que se ocultan del chibi: arrodillado o montado, sin piernas a la vista.
const RECORTE_RODILLAS: float = 8.0
const RECORTE_JINETE: float = 11.0

var indice: int
var camara: Vector2 = Vector2.ZERO:
	set(valor):
		camara = valor
		_colocar()
var _factores: Array[float] = []
var _anclas: Array[Vector2] = []
var _sacudida: float = 0.0
## Escena 6: la pantalla de título, que aparece al salir de la cueva.
var titulo: EscenaTitulo
var _cueva: Array[Sprite2D] = []
var _oscuridad: ColorRect
## Lo que la escena tiene programado: se cancela si se salta al final.
var _programado: Array[Tween] = []


func _init(p_indice: int) -> void:
	indice = p_indice
	super([])
	for capa: Array in CAPAS_DD2[indice]:
		_capa("dd2_%d_%s" % [indice + 1, capa[0]])
		_factores.append(capa[1])
		var tamano: Vector2 = capas[-1].texture.get_size()
		_anclas.append(Vector2(-roundf((tamano.x - PANTALLA.x) / 2.0), -(tamano.y - PANTALLA.y)))
	_colocar()


func _en(segundos: float, hacer: Callable) -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(segundos)
	tween.tween_callback(hacer)
	_programado.append(tween)


## La cámara no depende del tiempo de los subtítulos: cada escena la mueve con sus propios tweens.
func mover(_t: float) -> void:
	pass


func _ready() -> void:
	call(["_caida", "_refugios", "_choque", "_tova", "_invierno", "_mundo_nuevo"][indice])


## Cuántos dinos vivos (que respiran) hay en la escena, para las pruebas.
func vivos() -> int:
	return _contar(self)


func _contar(nodo: Node) -> int:
	var total: int = 1 if nodo is DinoVivo else 0
	for hijo: Node in nodo.get_children():
		total += _contar(hijo)
	return total


func _colocar() -> void:
	for i: int in capas.size():
		var sitio: Vector2 = _anclas[i] - camara * _factores[i]
		var temblor: float = _sacudida if _factores[i] > 0.0 else 0.0
		if sitio.y + temblor > 0.0:   # que no se vea el borde de arriba: entonces tiembla hacia arriba
			temblor = -temblor
		capas[i].position = (sitio + Vector2(0, temblor)).round()


## Tiembla el fondo (sin enseñar su borde de arriba).
func _temblar(segundos: float, fuerza: float) -> void:
	var tween: Tween = create_tween()
	for i: int in int(segundos / 0.1):
		for alto: float in [fuerza, 0.0]:
			tween.tween_callback(func() -> void:
				_sacudida = alto
				_colocar())
			tween.tween_interval(0.05)


func _mover_camara(hasta: Vector2, segundos: float, transicion: Tween.TransitionType = Tween.TRANS_SINE) -> Tween:
	var tween: Tween = create_tween()
	tween.tween_property(self, "camara", hasta, segundos).set_trans(transicion).set_ease(Tween.EASE_IN_OUT)
	return tween


# ------------------------------------------------------------------ piezas

## La altura del suelo de la escena (donde pisan los personajes), igual en todo el ancho del fondo.
func _suelo(_capa: Sprite2D, _x: float, _desde: int = 0) -> float:
	return PISO[indice]


## Un velo de color sobre el fondo (debajo de los personajes), para teñir el cielo y la luz poco a poco.
func _velo(capa: Sprite2D, color: Color) -> ColorRect:
	var velo: ColorRect = ColorRect.new()
	velo.color = Color(color, 0.0)
	velo.size = capa.texture.get_size()
	capa.add_child(velo)
	capa.move_child(velo, 0)
	return velo


## Un dino a otra escala (los de combate miden 50–110 px: aquí van más pequeños).
func _dino_a(capa: Sprite2D, id: String, pies: Vector2, escala: float, a_la_derecha: bool = false) -> DinoVivo:
	var dino: DinoVivo = _dino(capa, id, pies, a_la_derecha)
	dino.scale = Vector2(signf(dino.scale.x) * escala, escala)
	return dino


## Oscuro y con los ojos rojos, como las bestias del final malo de Dino-dots 1.
func _oscurecer(dino: DinoVivo, id: String) -> void:
	dino.modulate = OSCURO
	for ojo: Vector2 in OJOS.get(id, []):
		var brillo: ColorRect = ColorRect.new()
		brillo.color = OJOS_ROJOS
		brillo.size = Vector2(2, 1)
		brillo.position = ojo + dino.offset
		brillo.use_parent_material = false
		brillo.top_level = false
		dino.add_child(brillo)
		brillo.modulate = Color(1.0 / OSCURO.r, 1.0 / OSCURO.g, 1.0 / OSCURO.b)   # que el tinte no lo apague


## Los dinos cercanos de esta escena (ver ESCALA).
func _cerca(capa: Sprite2D, id: String, pies: Vector2, a_la_derecha: bool = false) -> DinoVivo:
	return _dino_a(capa, id, pies, ESCALA[indice], a_la_derecha)


## Una persona chibi, la misma del mapa (su hoja de caminar: 3 cuadros × 4 direcciones), con los pies en `pies`.
## En alta resolución si tiene hoja HD. `recorte`: píxeles de abajo que no se ven (de rodillas, montado).
func _chibi(capa: Node2D, nombre: String, pies: Vector2, fila: int, columna: int = 0, recorte: float = 0.0) -> Sprite2D:
	var persona: Sprite2D = Sprite2D.new()
	persona.centered = false
	persona.position = pies
	_hoja_chibi(persona, nombre, recorte)
	_cuadro(persona, fila, columna)
	capa.add_child(persona)
	return persona


func _hoja_chibi(persona: Sprite2D, nombre: String, recorte: float = 0.0) -> void:
	persona.texture = TexturaHD.cargar(RUTA_PERSONA % nombre)
	TexturaHD.filtrar(persona)
	persona.set_meta(&"celda", persona.texture.get_size() / Vector2(3, 4))
	persona.set_meta(&"recorte", recorte)


## Un cuadro de la hoja: `fila` es la dirección (ABAJO, ESPALDA, IZQUIERDA, DERECHA) y `columna`, 0 quieto o 1-2 los pasos.
func _cuadro(persona: Sprite2D, fila: int, columna: int = 0) -> void:
	var celda: Vector2 = persona.get_meta(&"celda")
	var recorte: float = persona.get_meta(&"recorte")
	persona.region_enabled = true
	persona.region_rect = Rect2(Vector2(columna, fila) * celda, celda - Vector2(0, recorte))
	persona.offset = Vector2(-floorf(celda.x / 2.0), -(celda.y - recorte))
	persona.set_meta(&"fila", fila)


## Una persona montada en un dino: va con él (hija suya), no se encoge con su escala y mira hacia donde él.
func _jinete(dino: DinoVivo, nombre: String, lomo: Vector2) -> Sprite2D:
	var fila: int = DERECHA if dino.scale.x < 0.0 else IZQUIERDA
	var persona: Sprite2D = _chibi(dino, nombre, lomo + dino.offset, fila, 0, RECORTE_JINETE)
	persona.offset.y += 3.0   # se sienta en el lomo
	persona.scale = Vector2(1.0 / dino.scale.x, 1.0 / dino.scale.y)
	persona.show_behind_parent = false
	if dino.modulate == OSCURO:
		# Sobre una bestia oscurecida: en penumbra, pero que se vea quién la monta.
		persona.modulate = Color(0.62 / OSCURO.r, 0.56 / OSCURO.g, 0.6 / OSCURO.b)
	return persona


## Camina hasta `hasta` con su animación de pasos y al llegar se queda quieto, mirando hacia donde iba.
func _paso_a_paso(persona: Sprite2D, hasta: Vector2, segundos: float) -> Tween:
	var desde: Vector2 = persona.position
	var fila: int = DERECHA if hasta.x > desde.x else IZQUIERDA
	var tween: Tween = persona.create_tween()
	tween.tween_method(func(t: float) -> void:
		persona.position = desde.lerp(hasta, t / segundos)
		_cuadro(persona, fila, 1 + int(t / SEGUNDOS_CUADRO) % 2), 0.0, segundos, segundos)
	tween.tween_callback(func() -> void:
		persona.position = hasta
		_cuadro(persona, fila))
	return tween


## La hoguera del autor: apagada (cuadro 0) o con sus tres cuadros de llamas. `set_meta("encendida", …)` la enciende o la apaga.
func _hoguera(capa: Node2D, sitio: Vector2, encendida: bool) -> Sprite2D:
	var hoguera: Sprite2D = Sprite2D.new()
	hoguera.centered = false
	hoguera.position = sitio
	hoguera.set_meta("encendida", encendida)
	capa.add_child(hoguera)
	var cuadros: Array[Texture2D] = []
	for i: int in 4:
		cuadros.append(load(RUTA % ("dd2_hoguera_%d" % i)))
	var mostrar: Callable = func(i: int) -> void:
		var cuadro: Texture2D = cuadros[1 + i % 3] if hoguera.get_meta("encendida") else cuadros[0]
		hoguera.texture = cuadro
		hoguera.offset = Vector2(-floorf(cuadro.get_width() / 2.0), -cuadro.get_height())
	mostrar.call(0)
	var llamas: Tween = hoguera.create_tween().set_loops()
	for i: int in 3:
		llamas.tween_interval(0.13)
		llamas.tween_callback(mostrar.bind(i))
	return hoguera


func _pieza(capa: Node2D, nombre: String, sitio: Vector2) -> Sprite2D:
	var pieza: Sprite2D = Sprite2D.new()
	pieza.texture = load(RUTA % ("dd2_" + nombre))
	pieza.centered = false
	pieza.position = sitio
	capa.add_child(pieza)
	return pieza


## Columna de humo negro que sube, se abre y tapa el cielo; abajo la alumbra la lava.
func _humo_negro(capa: Node2D, sitio: Vector2, fuerza: float = 1.0) -> CPUParticles2D:
	var p: CPUParticles2D = _particulas(capa, sitio, int(46 * fuerza), 4.0, Vector2(10, 22) * fuerza, Vector2(4, -3))
	p.emission_rect_extents = Vector2(3, 1) * fuerza
	p.spread = 22.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 5.0 * fuerza
	var crece: Curve = Curve.new()
	crece.add_point(Vector2(0.0, 0.45))
	crece.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = crece
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color(0.55, 0.3, 0.2, 0.95))
	degradado.set_color(1, Color(0.34, 0.3, 0.3, 0.0))
	degradado.add_point(0.25, Color(0.2, 0.17, 0.17, 0.92))
	p.color_ramp = degradado
	return _como_humo(p)


## Lava que salta del cráter en una columna.
func _columna_de_lava(capa: Node2D, sitio: Vector2, fuerza: float = 1.0) -> CPUParticles2D:
	var p: CPUParticles2D = _particulas(capa, sitio, int(50 * fuerza), 1.4, Vector2(50, 95) * fuerza, Vector2(0, 90))
	p.emission_rect_extents = Vector2(3, 1)
	p.spread = 12.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 3.0
	p.color_ramp = _degradado(Color("#fff2b0"), Color("#c23a22"))
	return p


func _erupcion(capa: Node2D, crater: Vector2, fuerza: float = 1.0) -> void:
	Sonido.suceso(&"erupcion")
	_temblar(0.8, 2.0 * fuerza)
	_columna_de_lava(capa, crater, fuerza)
	_humo_negro(capa, crater - Vector2(0, 4), fuerza)
	_rocas_volcanicas(capa, crater, fuerza)
	if capa is Sprite2D:
		_brasas(capa, crater)


## Piedras al rojo que el volcán escupe y caen rodando, enfriándose.
func _rocas_volcanicas(capa: Node2D, crater: Vector2, fuerza: float = 1.0) -> void:
	var rocas: CPUParticles2D = _particulas(capa, crater, int(14 * fuerza), 2.2, Vector2(40, 85) * fuerza, Vector2(0, 75))
	rocas.emission_rect_extents = Vector2(3, 1)
	rocas.spread = 38.0
	_como_piedras(rocas, Vector2(0.16, 0.42) * clampf(fuerza, 0.7, 1.4), true)
	_en(3.5, func() -> void: rocas.emitting = false)


## Lluvia de partículas en toda la pantalla (ceniza, brasas o nieve).
func _lluvia(color: Color, cuantas: int, velocidad: Vector2, direccion: Vector2 = Vector2(-0.4, 1), tamano: float = 1.0) -> CPUParticles2D:
	var p: CPUParticles2D = _particulas(self, Vector2(150, -4), cuantas, 6.0, velocidad)
	p.preprocess = p.lifetime
	p.emission_rect_extents = Vector2(170, 1)
	p.direction = direccion
	p.spread = 6.0
	p.scale_amount_min = tamano
	p.scale_amount_max = tamano + 1.0
	p.color = color
	return p


# ------------------------------------------------------------------ 1. la caída

func _caida() -> void:
	var cima: Sprite2D = capas[0]
	var lejos: Sprite2D = cima
	var ceniza: ColorRect = _velo(cima, Color("#3a3436"))
	var suelo_cima: Callable = func(x: float) -> Vector2: return Vector2(x, _suelo(cima, x) + 2.0)
	# En la cima: Sekita sobre Mamuthus, SaberBeast al lado y, de espaldas y de rodillas, el protagonista de Dino-dots 1.
	var mamut: DinoVivo = _cerca(cima, "mamuthus", suelo_cima.call(134.0))
	_oscurecer(mamut, "mamuthus")
	var sekita: Sprite2D = _jinete(mamut, "sekita", Vector2(36, 9))
	var sable: DinoVivo = _cerca(cima, "saberbeast", suelo_cima.call(176.0))
	_oscurecer(sable, "saberbeast")
	_chibi(cima, "hombre", suelo_cima.call(84.0) + Vector2(0, 1), ESPALDA, 0, RECORTE_RODILLAS)
	for bestia: DinoVivo in [mamut, sable]:
		bestia.respira = 2.0
	_mover_camara(Vector2(0, -4), 12.5)
	_en(3.0, func() -> void:
		_saltar(sekita, sekita.position, 4.0, 0.3)
		Sonido.grito(&"mamuthus")
		Sonido.grito(&"saberbeast")
		for bestia: DinoVivo in [mamut, sable]:
			_cambiar(bestia, "agacha", -3.0, 0.3)
			bestia.respira = 4.0
		_rugido(cima, mamut.punto(18, 18), "aro")
		_rugido(cima, sable.punto(16, 14), "aro")
		_temblar(1.2, 2.0))
	_en(4.2, func() -> void:
		for bestia: DinoVivo in [mamut, sable]:
			_cambiar(bestia, "agacha", 0.0, 0.5))
	# Los tres volcanes, uno tras otro.
	for i: int in 3:
		_en(5.0 + i * 1.3, _erupcion.bind(lejos, CRATERES_1[i], 0.7 + i * 0.15))
	# El cielo pasa de rojo a gris ceniza y llueven brasas.
	_en(9.0, func() -> void:
		_cambiar(ceniza, "color:a", 0.45, 2.5)
		_lluvia(BRASA, 30, Vector2(20, 40), Vector2(-0.3, 1)))
	_en(11.0, func() -> void: _lluvia(CENIZA_GRIS, 60, Vector2(14, 26), Vector2(-0.2, 1)))


# ------------------------------------------------------------------ 2. los refugios

func _refugios() -> void:
	var ladera: Sprite2D = capas[0]
	camara = Vector2(-48, 0)
	_mover_camara(Vector2(48, 0), 16.0, Tween.TRANS_LINEAR)
	_lluvia(Color(CENIZA_GRIS, 0.7), 22, Vector2(8, 16), Vector2(-0.2, 1))
	_lluvia(Color(BRASA, 0.8), 8, Vector2(6, 12), Vector2(0.3, -1)).position.y = 170.0
	# Al fondo, Arctodus vigila de pie, a lo lejos: el primer vistazo al héroe.
	var vigia: DinoVivo = _dino_a(ladera, "arctodus", Vector2(214, 96), 0.26)
	vigia.modulate = Color(0.55, 0.5, 0.5)
	vigia.cuello = 0.5
	# Un Brontopress arrastra troncos atados con cuerda; dos neandertales empujan detrás.
	var bronto: DinoVivo = _cerca(ladera, "brontopress", Vector2(10, _suelo(ladera, 10) + 2.0), true)
	var troncos: Sprite2D = _pieza(ladera, "troncos", Vector2(-38, bronto.position.y - 30))
	var cuerda: Line2D = Line2D.new()
	cuerda.width = 1.0
	cuerda.default_color = Color("#c9a96b")
	ladera.add_child(cuerda)
	var empujan: Array[Sprite2D] = [_chibi(ladera, "arthur", Vector2(-44, _suelo(ladera, 0) + 2), DERECHA),
			_chibi(ladera, "rosendo", Vector2(-56, _suelo(ladera, 0) + 3), DERECHA)]
	var arrastre: Callable = func(t: float) -> void:
		var x: float = lerpf(10.0, 118.0, t)
		bronto.position.x = x
		troncos.position.x = x - 56.0
		cuerda.points = [troncos.position + Vector2(38, 10), bronto.punto(8, 30)]
		empujan[0].position.x = x - 60.0
		empujan[1].position.x = x - 74.0
		for i: int in empujan.size():
			_cuadro(empujan[i], DERECHA, 1 + (int(t * 40.0) + i) % 2)
	bronto.pasos = 2.0
	var tween: Tween = bronto.create_tween()
	tween.tween_method(arrastre, 0.0, 1.0, 11.0)
	tween.tween_callback(func() -> void:
		bronto.pasos = 0.0
		for persona: Sprite2D in empujan:
			_cuadro(persona, DERECHA))
	# El refugio crece fila a fila: un Mamuthus levanta cada piedra con la trompa y la coloca.
	var base_refugio: float = _suelo(ladera, 180) + 2.0
	var refugio: Sprite2D = _pieza(ladera, "refugio_1", Vector2.ZERO)
	var filas: Callable = func(etapa: int) -> void:   # las 5 etapas del refugio del autor, de la base al techo de pieles
		refugio.texture = load(RUTA % ("dd2_refugio_%d" % etapa))
		refugio.position = Vector2(180.0 - floorf(refugio.texture.get_width() / 2.0), base_refugio - refugio.texture.get_height())
	filas.call(1)
	var mamut: DinoVivo = _cerca(ladera, "mamuthus", Vector2(240, _suelo(ladera, 240) + 2.0))
	for i: int in 4:
		_en(1.5 + i * 2.6, _colocar_piedra.bind(ladera, mamut, refugio, base_refugio - 10.0 - i * 9.0, filas, i + 2))
	# Un T-Rey enciende la hoguera de un soplido; los niños se acercan a calentarse.
	var fogata: Vector2 = Vector2(276, _suelo(ladera, 276) + 3.0)
	var hoguera: Sprite2D = _hoguera(ladera, fogata, false)
	var t_rey: DinoVivo = _cerca(ladera, "t_rey", Vector2(318, _suelo(ladera, 316) + 2.0))
	_en(4.5, func() -> void:
		Sonido.suceso(&"soplido")
		_cambiar(t_rey, "agacha", 4.0, 0.2)
		_chorro(ladera, t_rey.punto(6, 22), Vector2(-1, 0.3), "fuego", 2, 0.5))
	_en(5.1, func() -> void:
		_cambiar(t_rey, "agacha", 0.0, 0.4)
		hoguera.set_meta("encendida", true)
		_resplandor(ladera, fogata))
	for i: int in 2:
		var nino: Sprite2D = _chibi(ladera, ["alfi", "lucia"][i], Vector2(232.0 + i * 10.0, _suelo(ladera, 0) + 1.0), DERECHA)
		_en(5.8 + i * 0.4, _paso_a_paso.bind(nino, Vector2(254.0 + i * 8.0, nino.position.y), 1.2))
	# Un Mozza saca peces del río humeante y se los da a una mujer.
	var mozza: DinoVivo = _cerca(ladera, "mozza", Vector2(338, _suelo(ladera, 330) + 4.0))
	var mujer: Sprite2D = _chibi(ladera, "josefina", Vector2(300.0, _suelo(ladera, 0) + 1.0), DERECHA)
	var vapor: CPUParticles2D = _particulas(ladera, Vector2(334, _suelo(ladera, 334) + 2.0), 10, 2.0, Vector2(6, 12))
	vapor.emission_rect_extents = Vector2(10, 1)
	vapor.scale_amount_max = 4.0
	vapor.color_ramp = _degradado(Color(0.85, 0.85, 0.85, 0.5), Color(0.8, 0.8, 0.8, 0.0))
	for i: int in 3:
		_en(3.0 + i * 3.0, _pescar.bind(ladera, mozza, mujer))
	# El refugio terminado: humanos y dinos entran juntos y la hoguera ilumina la entrada.
	_en(12.8, func() -> void:
		Sonido.efecto(&"se_une")
		for persona: Sprite2D in empujan:
			_paso_a_paso(persona, Vector2(180, persona.position.y), 2.0)
			_cambiar(persona, "modulate:a", 0.0, 2.4))


func _colocar_piedra(capa: Sprite2D, mamut: DinoVivo, refugio: Sprite2D, alto_fila: float, filas: Callable, etapa: int) -> void:
	var piedra: Sprite2D = _pieza(capa, "piedra", mamut.punto(6, 34) - Vector2(8, 10))
	_cambiar(mamut, "agacha", -4.0, 0.3)
	var hasta: Vector2 = Vector2(180.0 + randf_range(-16, 16), alto_fila)
	_saltar(piedra, hasta, 14.0, 0.7).tween_callback(func() -> void:
		Sonido.suceso(&"golpe_piedra")
		piedra.queue_free()
		filas.call(etapa)
		_polvo(capa, hasta + Vector2(8, 10))
		_cambiar(mamut, "agacha", 0.0, 0.4))


func _pescar(capa: Sprite2D, mozza: DinoVivo, mujer: Sprite2D) -> void:
	_salpicar(capa, mozza.punto(10, 30))
	Sonido.suceso(&"salpicar", 0.6)
	_cambiar(mozza, "agacha", 5.0, 0.2)
	var pez: Sprite2D = _pieza(capa, "pez", mozza.punto(4, 26))
	_saltar(pez, mujer.position - Vector2(-2, 16), 18.0, 0.7).tween_callback(func() -> void:
		pez.queue_free()
		_saltar(mujer, mujer.position, 4.0, 0.25)
		_cambiar(mozza, "agacha", 0.0, 0.3))


# ------------------------------------------------------------------ 3. Arctodus contra Sekita

func _choque() -> void:
	var cielo: Sprite2D = capas[0]
	var llanura: Sprite2D = cielo
	_lluvia(Color(CENIZA_GRIS, 0.8), 50, Vector2(20, 34), Vector2(-0.25, 1))
	var y_suelo: float = PISO[2]
	var oso: DinoVivo = _cerca(llanura, "arctodus", Vector2(58, y_suelo), true)
	var mamut: DinoVivo = _cerca(llanura, "mamuthus", Vector2(184, y_suelo + 2))
	_oscurecer(mamut, "mamuthus")
	_jinete(mamut, "sekita", Vector2(36, 9))
	var sable: DinoVivo = _cerca(llanura, "saberbeast", Vector2(216, y_suelo + 6))
	_oscurecer(sable, "saberbeast")
	for dino: DinoVivo in [oso, mamut, sable]:
		dino.respira = 1.5
	_en(2.0, func() -> void:
		Sonido.suceso(&"trueno")
		_rayo(cielo, 150.0))
	_en(4.0, func() -> void:
		Sonido.grito(&"arctodus")
		_cambiar(oso, "agacha", -4.0, 0.25)
		_rugido(llanura, oso.punto(18, 12), "aro_blanco")
		var aparta: CPUParticles2D = _estallido(llanura, oso.punto(18, 12), 40, 0.9, Vector2(60, 90))
		aparta.spread = 180.0
		aparta.color = CENIZA_GRIS
		_temblar(0.5, 1.0))
	_en(5.0, func() -> void: _cambiar(oso, "agacha", 0.0, 0.5))
	_en(6.0, func() -> void:
		Sonido.grito(&"saberbeast")
		_cambiar(sable, "agacha", 6.0, 0.4)
		_cambiar(mamut, "agacha", 4.0, 0.4))
	_en(6.8, func() -> void:
		Sonido.suceso(&"trueno")
		_rayo(cielo, 60.0))
	# Los tres cargan; la cámara se acerca deprisa al centro.
	_en(8.0, func() -> void:
		Sonido.suceso(&"carga")
		for par: Array in [[oso, 108.0], [mamut, 140.0], [sable, 150.0]]:
			var dino: DinoVivo = par[0]
			dino.pasos = 4.0
			dino.create_tween().tween_property(dino, "position:x", par[1], 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_polvo_al_correr(llanura, dino, 1.5, 0.0)
		var zoom: Tween = create_tween()
		zoom.tween_interval(1.0)
		zoom.tween_callback(func() -> void:
			scale = Vector2(2, 2)
			position = -Vector2(120, 104)))
	# El choque: destello blanco, temblor fuerte y una onda que levanta polvo y lava. Medio segundo de silencio.
	_en(9.7, func() -> void:
		Sonido.callar_gritos()
		_destello(Color.WHITE, 1.0)
		_temblar(1.0, 3.0)
		_onda(llanura, Vector2(126, y_suelo - 14))
		var lava: CPUParticles2D = _estallido(llanura, Vector2(126, y_suelo - 6), 60, 1.2, Vector2(60, 140), Vector2(0, 120))
		lava.spread = 80.0
		lava.color_ramp = _degradado(Color("#fff2b0"), Color("#c23a22"))
		for dino: DinoVivo in [oso, mamut, sable]:
			dino.pasos = 0.0)
	_en(10.2, func() -> void: Sonido.suceso(&"estruendo"))


## Un anillo que se abre desde el centro del choque.
func _onda(capa: Sprite2D, centro: Vector2) -> void:
	var anillo: Line2D = Line2D.new()
	anillo.width = 2.0
	anillo.default_color = Color("#fff2b0")
	var puntos: PackedVector2Array = []
	for i: int in 33:
		puntos.append(Vector2.from_angle(i * TAU / 32.0) * Vector2(1.0, 0.35))
	anillo.points = puntos
	anillo.position = centro
	capa.add_child(anillo)
	var tween: Tween = anillo.create_tween()
	tween.tween_property(anillo, "scale", Vector2(160, 160), 0.9).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(anillo, "modulate:a", 0.0, 0.9)
	tween.tween_callback(anillo.queue_free)


# ------------------------------------------------------------------ 4. Tova

func _tova() -> void:
	var tova: Sprite2D = capas[0]
	var valle: Sprite2D = tova
	var rojo: ColorRect = _velo(tova, Color("#ff4a22"))
	var humo: CPUParticles2D = _humo_negro(tova, CRATER_TOVA, 0.4)
	humo.preprocess = humo.lifetime
	# Abajo, en el valle tranquilo, pastan dos Brontopress; con la erupción salen corriendo.
	var pastan: Array[DinoVivo] = []
	for x: float in [70.0, 176.0]:
		var bronto: DinoVivo = _dino_a(valle, "brontopress", Vector2(x, PISO[3] - 16.0 + (x - 70.0) * 0.05), 0.4, x > 100.0)
		bronto.agacha = 5.0
		bronto.cuello = 2.0
		pastan.append(bronto)
	_en(2.0, func() -> void:
		for bronto: DinoVivo in pastan:
			_cambiar(bronto, "agacha", 0.0, 0.3))
	_en(5.2, func() -> void:
		for bronto: DinoVivo in pastan:
			bronto.pasos = 4.0
			bronto.scale.x = absf(bronto.scale.x)
			bronto.create_tween().tween_property(bronto, "position:x", -40.0, 3.0))
	# La cámara sube por la ladera hasta el cráter.
	var subida: Tween = _mover_camara(Vector2(0, -230), 5.0)
	_en(2.0, func() -> void:
		Sonido.suceso(&"retumbar", 3.0)
		_temblar(2.6, 1.0)
		for i: int in 5:
			_grieta(tova, Vector2(96.0 + i * 15.0, 96.0 + (i % 3) * 22.0)))
	# Erupción: una columna de fuego y humo que sube fuera de la pantalla; el cielo se vuelve rojo.
	_en(5.0, func() -> void:
		var brillo: Sprite2D = _pieza(tova, "brillo_tova", CRATER_TOVA - Vector2(30, 8))
		brillo.modulate.a = 0.0
		_cambiar(brillo, "modulate:a", 1.0, 0.3)
		_erupcion(tova, CRATER_TOVA, 1.6)
		_humo_negro(tova, CRATER_TOVA, 2.0)
		_destello(Color("#ffcf5a"), 0.6)
		_cambiar(rojo, "color:a", 0.28, 1.5))
	# Bombas de lava que caen como meteoritos.
	for i: int in 9:
		_en(6.8 + i * 0.6, _bomba.bind(i))
	# La cámara baja otra vez al valle: la gente y los dinos huyen.
	_en(8.4, func() -> void:
		subida.kill()
		_mover_camara(Vector2.ZERO, 1.1, Tween.TRANS_QUAD))
	_en(9.0, _huida.bind(valle))
	# Una nube ardiente baja por la ladera y lo tapa todo.
	_en(11.8, _nube_ardiente)


func _grieta(capa: Sprite2D, desde: Vector2) -> void:
	var grieta: Line2D = Line2D.new()
	grieta.width = 1.0
	grieta.default_color = Color("#ff8a3a")
	var puntos: PackedVector2Array = [desde]
	for i: int in 6:
		puntos.append(puntos[-1] + Vector2(randf_range(-3, 3), 4))
	grieta.points = puntos
	grieta.modulate.a = 0.0
	capa.add_child(grieta)
	_cambiar(grieta, "modulate:a", 1.0, 0.6)


## Una roca al rojo que cae del cielo girando, con su estela de humo y chispas, y revienta en el valle.
func _bomba(i: int) -> void:
	var capa: Sprite2D = capas[0]
	var x: float = 30.0 + fmod(i * 67.0, 210.0)
	var cae: Vector2 = Vector2(x, PISO[3] - 8.0 + (i % 3) * 6.0)
	var bola: Node2D = Node2D.new()
	bola.position = cae + Vector2(-60, -230)
	capa.add_child(bola)
	var humo: CPUParticles2D = _particulas(bola, Vector2.ZERO, 22, 0.9, Vector2(2, 6), Vector2(0, -8))
	humo.local_coords = false
	humo.scale_amount_min = 2.0
	humo.scale_amount_max = 3.5
	humo.color_ramp = _degradado(Color(0.6, 0.35, 0.22, 0.85), Color(0.25, 0.22, 0.22, 0.0))
	_como_humo(humo, 1.4)
	var chispas: CPUParticles2D = _particulas(bola, Vector2.ZERO, 12, 0.45, Vector2(6, 18))
	chispas.local_coords = false
	chispas.spread = 180.0
	chispas.color_ramp = _degradado(Color("#FFF2B0"), Color(0.85, 0.25, 0.1, 0.0))
	var roca: Sprite2D = Sprite2D.new()
	roca.texture = load(RUTA % "dd2_piedra")
	roca.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	roca.scale = Vector2.ONE * (0.5 + (i % 3) * 0.12)
	roca.modulate = Color(1.8, 0.95, 0.5)   # al rojo vivo
	bola.add_child(roca)
	var tween: Tween = bola.create_tween()
	tween.tween_property(bola, "position", cae, 1.1).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(roca, "rotation", TAU * (2.0 if i % 2 else -2.0), 1.1)
	tween.tween_callback(func() -> void:
		Sonido.efecto(&"golpe_fuerte")
		_impacto(capa, cae, 0.9 + (i % 3) * 0.15)
		_brasas(capa, cae)
		_fuego(capa, cae)
		_resplandor(capa, cae)
		roca.queue_free()
		humo.emitting = false
		chispas.emitting = false)
	tween.tween_interval(1.0)
	tween.tween_callback(bola.queue_free)


func _huida(capa: Sprite2D) -> void:
	Sonido.callar_gritos()
	var y: float = PISO[3]
	# Un Veloraz con un niño encima, un Brontopress con tres personas y una mujer que tira de un Trice.
	var veloraz: DinoVivo = _cerca(capa, "veloraz", Vector2(250, y))
	_jinete(veloraz, "alfi", Vector2(30, 20))
	var bronto: DinoVivo = _cerca(capa, "brontopress", Vector2(306, y + 8))
	for i: int in 3:
		_jinete(bronto, ["arthur", "lucia", "steller"][i], Vector2(22 + i * 11, 20))
	var trice: DinoVivo = _cerca(capa, "trice", Vector2(370, y + 4))
	var mujer: Sprite2D = _chibi(capa, "mujer", Vector2(340, y + 4), IZQUIERDA)
	Sonido.grito(&"veloraz")
	Sonido.grito(&"brontopress")
	for par: Array in [[veloraz, -60.0, 2.4], [bronto, -40.0, 3.0], [trice, -10.0, 3.0]]:
		var dino: DinoVivo = par[0]
		dino.pasos = 4.0
		dino.create_tween().tween_property(dino, "position:x", par[1], par[2])
		_polvo_al_correr(capa, dino, par[2], 10.0)
	_paso_a_paso(mujer, Vector2(-34, y + 4), 3.0)


## La nube ardiente baja por la ladera y lo tapa todo: un frente de bocanadas que se revuelven,
## encendidas por debajo, con brasas que caen delante.
func _nube_ardiente() -> void:
	Sonido.suceso(&"estruendo")
	var nube: Polygon2D = Polygon2D.new()
	var puntos: PackedVector2Array = []
	for i: int in 61:
		var x: float = i * 5.0 - 20.0
		puntos.append(Vector2(x, 150.0 + sin(x * 0.075) * 7.0 + sin(x * 0.19 + 1.3) * 4.0))
	puntos.append(Vector2(290, -10))
	puntos.append(Vector2(-20, -10))
	nube.polygon = puntos
	nube.color = Color("#3e302c")
	nube.position.y = -190.0
	add_child(nube)
	var frente: CPUParticles2D = _particulas(nube, Vector2(120, 150), 90, 1.3, Vector2(2, 9))
	frente.emission_rect_extents = Vector2(138, 6)
	frente.spread = 180.0
	frente.scale_amount_min = 14.0
	frente.scale_amount_max = 24.0
	frente.preprocess = frente.lifetime
	frente.local_coords = true   # van con la nube, no se quedan atrás
	var encendida: Gradient = Gradient.new()
	encendida.set_color(0, Color(0.36, 0.26, 0.23, 0.0))
	encendida.set_color(1, Color(0.3, 0.23, 0.21, 0.0))
	encendida.add_point(0.2, Color(0.86, 0.46, 0.24, 1.0))
	encendida.add_point(0.6, Color(0.4, 0.28, 0.24, 1.0))
	frente.color_ramp = encendida
	_como_humo(frente, 1.0)
	var dentro: CPUParticles2D = _particulas(nube, Vector2(120, 100), 26, 3.0, Vector2(1, 4))
	dentro.emission_rect_extents = Vector2(138, 50)
	dentro.spread = 180.0
	dentro.scale_amount_min = 26.0
	dentro.scale_amount_max = 40.0
	dentro.preprocess = dentro.lifetime
	dentro.local_coords = true
	dentro.color_ramp = _degradado(Color(0.3, 0.23, 0.21, 0.0), Color(0.3, 0.23, 0.21, 0.0))
	dentro.color_ramp.add_point(0.5, Color(0.31, 0.24, 0.22, 0.55))
	_como_humo(dentro, 1.0)
	var brasas: CPUParticles2D = _particulas(nube, Vector2(120, 158), 30, 1.0, Vector2(20, 50), Vector2(0, 60))
	brasas.emission_rect_extents = Vector2(134, 2)
	brasas.direction = Vector2.DOWN
	brasas.local_coords = true
	brasas.color_ramp = _degradado(Color("#FFE07A"), Color(0.8, 0.25, 0.1, 0.0))
	_cambiar(nube, "position:y", 30.0, 2.0)


# ------------------------------------------------------------------ 5. el invierno volcánico

func _invierno() -> void:
	var cueva: Sprite2D = capas[0]
	var noche: ColorRect = _velo(cueva, Color("#0a0c18"))
	var nevada: CPUParticles2D = _lluvia(Color("#c6c8c8"), 70, Vector2(10, 22), Vector2(-0.3, 1))
	var suelo: float = PISO[4]
	var fogata: Vector2 = Vector2(120, suelo)
	var hoguera: Sprite2D = _hoguera(cueva, fogata + Vector2(0, 2), true)
	_resplandor(cueva, fogata)
	# Los dinos de Dino-dots 1 rodean a la gente con el cuerpo, para darles calor.
	var dinos: Array[DinoVivo] = [
		_cerca(cueva, "t_rey", Vector2(64, suelo + 2), true),
		_cerca(cueva, "mamuthus", Vector2(178, suelo + 2)),
		_cerca(cueva, "veloraz", Vector2(212, suelo + 4)),
	]
	var gente: Array[Sprite2D] = []
	for par: Array in [["hombre", 92.0], ["mujer", 148.0], ["steller", 105.0], ["josefina", 135.0]]:
		var persona: Sprite2D = _chibi(cueva, par[0], Vector2(par[1], suelo + 1), ABAJO)
		persona.modulate = JUNTO_AL_FUEGO
		gente.append(persona)
	for dino: DinoVivo in dinos:
		dino.modulate = JUNTO_AL_FUEGO
		dino.respira = 1.0
		dino.cuello = 0.5
	# El contador tallado en la piedra: rayas que se multiplican con el paso del tiempo.
	var contador: Node2D = Node2D.new()
	contador.position = Vector2(10, 18)
	cueva.add_child(contador)
	var rayas: Array[int] = [0]
	contador.draw.connect(func() -> void:
		for i: int in rayas[0]:
			var grupo: int = i / 5
			var x: float = (grupo % 4) * 9.0
			var y: float = (grupo / 4) * 8.0
			if i % 5 == 4:
				contador.draw_line(Vector2(x - 1, y + 5), Vector2(x + 5, y + 1), Color("#8a8284"), 1.0)
			else:
				contador.draw_rect(Rect2(x + (i % 5) * 1.5, y, 1, 6), Color("#8a8284")))
	var tallar: Tween = contador.create_tween().set_loops(60)
	tallar.tween_interval(0.22)
	tallar.tween_callback(func() -> void:
		rayas[0] = mini(rayas[0] + 1, 60)
		contador.queue_redraw())
	# El paso del tiempo: la nieve se amontona y el fuego se apaga y se enciende; el cielo se oscurece y vuelve.
	var cielo_tiempo: Tween = noche.create_tween()
	cielo_tiempo.tween_interval(4.0)
	cielo_tiempo.tween_property(noche, "color:a", 0.5, 3.0)
	cielo_tiempo.tween_property(noche, "color:a", 0.0, 3.0)
	for i: int in 4:
		_en(4.0 + i * 0.9, func() -> void: hoguera.set_meta("encendida", false))
		_en(4.45 + i * 0.9, func() -> void: hoguera.set_meta("encendida", true))
	# La evolución: los dinos, como en el combate; la gente, una generación nueva.
	_en(7.0, func() -> void:
		_evolucionar(dinos[0], "t_doom")
		_cambiar_persona(gente[0], "jugador"))
	_en(9.5, func() -> void:
		_evolucionar(dinos[1], "tundruthus")
		_evolucionar(dinos[2], "uthabite")
		_cambiar_persona(gente[1], "jugadora")
		_cambiar_persona(gente[2], "pastor_de_mamuts"))
	_en(12.0, func() -> void:
		_cambiar_persona(gente[3], "cazadora_de_paso")
		var crio: DinoVivo = _cerca(cueva, "criolophus", Vector2(30, suelo + 6), true)
		crio.modulate = Color(JUNTO_AL_FUEGO, 0.0)
		_cambiar(crio, "modulate:a", 1.0, 0.6))
	# La nevada se aclara y entra el primer rayo de sol.
	_en(14.5, func() -> void:
		nevada.amount = 20
		var rayo: Polygon2D = Polygon2D.new()
		rayo.polygon = [Vector2(150, 40), Vector2(176, 40), Vector2(150, 132), Vector2(96, 132)]
		rayo.color = Color(1.0, 0.86, 0.6, 0.0)
		cueva.add_child(rayo)
		cueva.move_child(rayo, 1)
		_cambiar(rayo, "color:a", 0.22, 2.0)
		_cambiar(cueva, "modulate", Color(1.12, 1.05, 0.96), 2.5))


## La gente de Dino-dots 2 releva a la de Dino-dots 1: se desvanece entre chispas y aparece la nueva, de frente.
func _cambiar_persona(persona: Sprite2D, nombre: String) -> void:
	if not ResourceLoader.exists(RUTA_PERSONA % nombre):
		return
	var capa: Node2D = persona.get_parent() as Node2D
	_chispas_de_luz(capa, persona.position, 14.0, 0.8)
	var tween: Tween = persona.create_tween()
	tween.tween_property(persona, "modulate:a", 0.0, 0.45)
	tween.tween_callback(func() -> void:
		_hoja_chibi(persona, nombre)
		_cuadro(persona, ABAJO))
	tween.tween_property(persona, "modulate:a", 1.0, 0.5)


# ------------------------------------------------------------------ 6. el mundo nuevo → pantalla de título

func _mundo_nuevo() -> void:
	titulo = EscenaTitulo.new()
	titulo.color = 0.0
	titulo.luz = 0.3
	titulo.rayos = 0.0
	titulo.con_logo = false
	titulo.con_pulsa = false
	titulo.voladores_solos = false
	titulo.esconder_voltardilla()
	add_child(titulo)
	# Desde dentro de la cueva: la boca se abre alrededor mientras la cámara sale al risco.
	_oscuridad = ColorRect.new()
	_oscuridad.color = Color(0.03, 0.02, 0.04, 0.55)
	_oscuridad.size = PANTALLA
	add_child(_oscuridad)
	var roca: Sprite2D = _pieza(self, "5_cueva", Vector2(120, 92))
	roca.offset = -Vector2(120, 92)
	_cueva.append(roca)
	var salir: Tween = roca.create_tween()
	salir.tween_interval(0.6)
	salir.tween_property(roca, "scale", Vector2(3.2, 3.2), 2.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	salir.parallel().tween_property(roca, "modulate:a", 0.0, 0.8).set_delay(2.0)
	_cambiar(_oscuridad, "color:a", 0.0, 3.0)
	_cambiar(titulo, "luz", 1.0, 3.2)
	# El sol sale entre las montañas y los rayos se abren en abanico.
	_en(3.0, func() -> void:
		var abanico: Tween = titulo.create_tween()
		abanico.tween_property(titulo, "rayos", 1.8, 1.5)
		abanico.tween_property(titulo, "rayos", 1.0, 1.5))
	# El valle se llena de color, del gris al verde.
	_en(5.0, func() -> void: _cambiar(titulo, "color", 1.0, 3.0))
	_en(8.0, func() -> void: titulo.lanzar_volador(0))
	_en(10.0, titulo.subir_voltardilla)


## Salta directamente al final de la escena 6 (si se salta la cinemática).
func terminar_ya() -> void:
	for tween: Tween in _programado:
		tween.kill()
	for nodo: Node in _cueva + [_oscuridad, titulo]:
		nodo.queue_free()
	_cueva.clear()
	titulo = EscenaTitulo.new()
	titulo.con_logo = false
	titulo.con_pulsa = false
	add_child(titulo)


## Cae la tabla del logo, aparece "PULSA ACEPTAR" y los voladores siguen pasando solos: ya es la pantalla de título.
func al_titulo() -> void:
	titulo.caer_logo()
	titulo.con_pulsa = true
	titulo.voladores_solos = true
