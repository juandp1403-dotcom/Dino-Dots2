class_name AnimacionAtaque
extends Node2D
## Anima lo que dice el nombre de cada ataque: un mordisco muerde, un coletazo barre y un tsunami
## cruza la pantalla. Hay un método por ataque (su id con "_" delante) y todos se arman con las
## mismas piezas (pintar_ataques.py). Cada uno tiene su sonido: efectos/ataque_<id>.wav.
## Uso:  await animacion.animar(&"tsunami", sprite_usuario, sprite_objetivo)

const RUTA: String = "res://assets/sprites/ui/ataques/%s.png"
const CUADROS: Dictionary[String, int] = {
	"tajo": 3, "tajo_lava": 3, "tajo_tierra": 3, "barrido": 3, "barrido_agua": 3, "barrido_hoja": 3,
	"fuego": 2, "bola": 2, "alma": 2, "explosion": 5, "explosion_alma": 5, "explosion_agua": 5,
	"explosion_polvo": 5, "explosion_tinta": 5, "mancha": 3, "aro": 4, "aro_tierra": 4, "aro_blanco": 4, "columna": 4, "columna_lava": 4,
	"ola": 3, "tentaculo": 3, "polvo": 3, "brillo": 2, "aurora": 3,
	# Dino-dots 2
	"tajo_hielo": 3, "tajo_rayo": 3, "tajo_hierro": 3, "tajo_oro": 3, "tajo_dragon": 3,
	"barrido_hierro": 3, "barrido_viento": 3, "barrido_hielo": 3, "barrido_rayo": 3,
	"explosion_hielo": 5, "explosion_rayo": 5, "explosion_dragon": 5, "explosion_veneno": 5, "explosion_lodo": 5, "explosion_hierro": 5,
	"aro_hielo": 4, "aro_dragon": 4, "aro_rayo": 4, "aro_viento": 4, "columna_hielo": 4, "columna_lodo": 4,
	"fuego_dragon": 2, "bola_dragon": 2, "copo": 2, "relampago": 2, "chispa": 2, "corriente": 2,
	"remolino": 3, "remolino_dragon": 3, "nota": 3, "ola_lodo": 3, "ola_hielo": 3,
}
## Se animan en cada golpe, no una sola vez.
const POR_GOLPE: Array[StringName] = [&"corte_volcanico", &"cola_latigo", &"desgarro_electrico", &"azote_osuno", &"ataque_en_manada"]
const ESCENARIO: Vector2 = Vector2(240, 160)
const Y_SUELO: float = 4.0
const FUEGO: Color = Color(1.6, 0.8, 0.45)
const HIELO: Color = Color(0.75, 1.15, 1.6)
const AMARILLO: Color = Color(1.6, 1.5, 0.6)
const VERDE: Color = Color(0.9, 1.5, 0.8)
const VENENO: Color = Color(1.25, 0.7, 1.45)
const HIERRO: Color = Color(1.2, 1.25, 1.45)
const DRAGON: Color = Color(1.15, 0.7, 1.6)
const ROJO: Color = Color(1.6, 0.9, 0.8)
## El fuego azul celeste de la nariz de Jabalodon y Entherror.
const CELESTE: Color = Color(0.7, 1.3, 1.7)
## Garras y dientes de mineral plata y morado (Wakaleo, Thylacoleo).
const MINERAL: Color = Color(1.2, 1.1, 1.55)
## El tono ámbar de lo "ancestral".
const ANCESTRAL: Color = Color(1.5, 1.2, 0.7)
const TINTE_BAJA: Color = Color(0.55, 0.55, 0.85)
## Emboscada de magma: la bisagra de la media fauce (fauce_lava.png, la de la izquierda) y cuánto se abre.
const BISAGRA_FAUCE: Vector2 = Vector2(24.5, 79)
const ABIERTA_FAUCE: float = 0.55
## Una estadística que sube o baja tiñe al dino de su color (el Ataque, de rojo, como siempre).
const COLORES_ETAPA: Dictionary[String, Color] = {
	"atq": ROJO, "def": HIERRO, "vel": VERDE, "atqe": DRAGON, "defe": HIELO, "prec": AMARILLO,
}
## Si un ataque no tuviera animación propia (uno que se añada más adelante), usa una según su categoría.
const PROVISIONAL: Dictionary[String, StringName] = {
	Movimiento.CATEGORIA_DANO: &"embestida", Movimiento.CATEGORIA_ESTADO: &"salto_agil",
	Movimiento.CATEGORIA_CURACION: &"fotosintesis",
}

var _usuario: SpriteDino
var _objetivo: SpriteDino
## Centro de cada dino y hacia dónde ataca el usuario (1 = derecha).
var _yo: Vector2
var _rival: Vector2
var _dir: float = 1.0
var _sitios: Dictionary[SpriteDino, Vector2] = {}
var _tweens: Array[Tween] = []
var _detras: Array[CanvasItem] = []
## Para las pruebas y capturas: anima una estadística que sube o baja.
var en_etapa: bool = false


func animar(id: StringName, usuario: SpriteDino, objetivo: SpriteDino) -> void:
	_usuario = usuario
	_objetivo = objetivo
	_yo = _centro(usuario)
	_rival = _centro(objetivo)
	_dir = signf(_rival.x - _yo.x)
	_sitios = {usuario: usuario.position, objetivo: objetivo.position}
	if not has_method("_" + id):
		id = PROVISIONAL.get(Catalogo.obtener_movimiento(id).categoria if Catalogo.existe_movimiento(id) else "", &"embestida")
	Sonido.efecto("ataque_" + id)
	await call("_" + id)
	_limpiar()


## Una estadística sube o baja (el evento "etapa" del combate, después del ataque y antes del
## mensaje): así se ven todas, no solo las de los ataques que lo dibujaban. `cambio` ±2 o más: más fuerte.
func etapa(sprite: SpriteDino, stat: String, cambio: float) -> void:
	en_etapa = true
	_sitios = {sprite: sprite.position}
	var color: Color = COLORES_ETAPA.get(stat, AMARILLO)
	var mucho: bool = absf(cambio) >= 2.0
	Sonido.efecto(&"etapa_sube" if cambio > 0.0 else &"etapa_baja")
	if cambio > 0.0:
		await _sube(sprite, color, 14 if mucho else 8)
	else:
		await _baja(sprite, color, 10 if mucho else 6)
	_limpiar()
	en_etapa = false


func _limpiar() -> void:
	for tween: Tween in _tweens:
		tween.kill()
	_tweens.clear()
	_fondo().position.y = 0.0
	for sprite: SpriteDino in _sitios:
		sprite.position = _sitios[sprite]
		sprite.modulate = Color.WHITE
	for pieza: Node in get_children() + _detras:
		pieza.queue_free()
	_detras.clear()


# ------------------------------------------------------------------ garras, colas y mordiscos

func _aranazo() -> void:
	_embestir(0.2, 0.1, 0.2)
	await _espera(0.08)
	await _tajos("tajo", 3, 12.0)


func _garrazo() -> void:
	_embestir(0.3, 0.12, 0.25)
	await _espera(0.1)
	_sacudir(_objetivo, 0.4)
	await _tajos("tajo", 4, 12.0, 0.05)


func _corte_volcanico() -> void:
	_embestir(0.15, 0.06, 0.1)
	var corte: Sprite2D = _pieza("tajo_lava", _rival + Vector2(randf_range(-12, 12), randf_range(-10, 10)))
	corte.flip_h = randf() < 0.5
	_saltan("lava", _rival, 4, 26.0)
	await _pasar_cuadros(corte, 0.16)


func _sables_de_historia() -> void:
	# Dos sables enormes caen en cruz.
	_embestir(0.25, 0.2, 0.3)
	for lado: float in [-1.0, 1.0]:
		var sable: Sprite2D = _pieza("sable", _rival + Vector2(lado * 26, -44))
		sable.flip_h = lado > 0.0
		_volar(sable, _rival + Vector2(-lado * 8, 6), 0.26)
	await _espera(0.26)
	_sacudir(_objetivo, 0.3)
	for lado: float in [-1.0, 1.0]:
		var corte: Sprite2D = _pieza("tajo_tierra", _rival)
		corte.flip_h = lado > 0.0
		_pasar_cuadros(corte, 0.22)
	await _espera(0.28)
	await _absorber()


func _guillotina() -> void:
	# La cuchilla sube, se detiene y cae sobre el rival.
	var arriba: float = maxf(16.0, _rival.y - 50.0)
	var hoja: Sprite2D = _pieza("cuchilla", Vector2(_rival.x, arriba - 34))
	_embestir(0.15, 0.3, 0.3)
	await _volar(hoja, Vector2(_rival.x, arriba), 0.35)
	_saltan("burbuja", _rival + Vector2(0, -30), 6, 20.0)
	await _espera(0.1)
	await _volar(hoja, _rival + Vector2(0, 12), 0.09)
	_terremoto(0.3)
	_estallar("explosion_agua", _rival + Vector2(0, 12))
	await _espera(0.35)


func _mordisco() -> void:
	await _morder("mandibula")


func _mordisco_pirico() -> void:
	_tenir(_usuario, FUEGO, 0.5)
	await _morder("mandibula_fuego")
	_saltan("fuego", _rival, 8, 36.0, -60.0)
	await _espera(0.3)


func _mordida_certera() -> void:
	# Primero apunta y luego no falla.
	var mira: Sprite2D = _pieza("mira", _rival + Vector2(-_dir * 34, -16))
	await _volar(mira, _rival + Vector2(_dir * 10, 8), 0.2)
	await _volar(mira, _rival, 0.14)
	await _parpadeo(mira, 2)
	await _morder("mandibula_tierra")
	await _absorber()


func _rompehuesos() -> void:
	# El oso se abalanza, muerde, aprieta y el hueso se parte entre sus colmillos.
	await _ir(_usuario, (_rival - _yo) * 0.42, 0.2)
	var dientes: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mandibula: Sprite2D = _pieza("mandibula_oso", _rival + Vector2(0, lado * 50))
		mandibula.flip_v = lado > 0.0
		dientes.append(mandibula)
	var femur: Sprite2D = _pieza("femur", _rival)
	await _espera(0.12)
	for apreton: int in 3:
		_cerrar_boca(dientes, 18.0 - apreton * 2.0, 0.07)
		await _espera(0.07)
		_terremoto(0.1)
		_sacudir(_objetivo, 0.12)
		await _espera(0.14)
		if apreton < 2:
			_cerrar_boca(dientes, 30.0 - apreton * 3.0, 0.07)
			await _espera(0.07)
	# ¡Crac!
	femur.visible = false
	_cerrar_boca(dientes, 11.0, 0.05)
	for lado: float in [-1.0, 1.0]:
		var mitad: Sprite2D = _pieza("femur_roto", _rival)
		mitad.flip_h = lado > 0.0
		mitad.create_tween().tween_property(mitad, "rotation", lado * 2.4, 0.4)
		_volar(mitad, _rival + Vector2(lado * 52, 26), 0.4, 30.0, true)
	_saltan("hueso", _rival, 9, 85.0, 200.0, 500.0)
	_terremoto(0.35)
	await _espera(0.4)
	for mandibula: Sprite2D in dientes:
		mandibula.visible = false
	_volver(0.25)
	await _absorber()


func _cerrar_boca(dientes: Array[Sprite2D], abertura: float, segundos: float) -> void:
	for i: int in dientes.size():
		_volar(dientes[i], _rival + Vector2(0, abertura * (i * 2 - 1)), segundos)


func _coletazo() -> void:
	await _barrer("barrido")


func _coletazo_marino() -> void:
	await _barrer("barrido_agua")
	_estallar("explosion_agua", _rival)
	_saltan("burbuja", _rival, 12, 70.0, 180.0)
	await _espera(0.35)


func _cuello_hoja() -> void:
	# Levanta el cuello y lo baja como una hoja afilada.
	await _ir(_usuario, Vector2(-_dir * 6, -10), 0.2)
	_embestir(0.35, 0.1, 0.3)
	await _espera(0.08)
	for i: int in 2:
		_pasar_cuadros(_pieza("barrido_hoja", _rival + Vector2(-_dir * (4 + i * 10), 0)), 0.18)
		await _espera(0.07)
	_sacudir(_objetivo, 0.3)
	_saltan("hoja", _rival, 9, 60.0, 60.0, 400.0)
	await _espera(0.35)


func _trompada() -> void:
	_embestir(0.4, 0.22, 0.25)
	# La trompa sale de la cabeza del mamut, se levanta y cae sobre el rival.
	var trompa: Sprite2D = _pieza("trompa", _yo)
	trompa.offset.x = _dir * 20
	trompa.rotation = _dir * 0.9
	var girar: Tween = _tween()
	girar.tween_property(trompa, "rotation", -_dir * 0.9, 0.16)
	girar.tween_property(trompa, "rotation", _dir * 0.35, 0.08)
	var seguir: Callable = func(_t: float) -> void:
		trompa.position = (_centro(_usuario) + Vector2(_dir * 26, -6)).round()
	_tween().tween_method(seguir, 0.0, 1.0, 0.5)
	await _espera(0.23)
	_golpe_seco()
	await _espera(0.25)


# ------------------------------------------------------------------ con el cuerpo

func _embestida() -> void:
	await _ir(_usuario, Vector2(-_dir * 10, 0), 0.16)
	_polvareda(_usuario)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.14)
	_golpe_seco()
	await _volver(0.25)


func _embestida_de_calor() -> void:
	_usuario.modulate = FUEGO
	await _subir("fuego", _usuario, 8, 0.3)
	for i: int in 5:
		var llama: Sprite2D = _pieza("fuego", _yo + (_rival - _yo) * 0.12 * i + Vector2(0, 14))
		_apagar(llama, 0.5)
	await _ir(_usuario, (_rival - _yo) * 0.62, 0.15)
	_estallar("explosion", _rival)
	_sacudir(_objetivo, 0.35)
	await _volver(0.3)


func _carga_pesada() -> void:
	# El mamut escarba el suelo, carga con los colmillos por delante y levanta al rival con ellos.
	var colmillos: Sprite2D = _pieza("colmillos", _yo)
	colmillos.visible = false   # solo se ven al embestir
	var cabeceo: Array[Vector2] = [Vector2.ZERO]   # lo cambian los tweens: por eso va en una lista
	var seguir: Callable = func(_t: float) -> void:
		colmillos.position = (_centro(_usuario) + Vector2(_dir * 46, 6) + cabeceo[0]).round()
	seguir.call(0.0)
	_tween().tween_method(seguir, 0.0, 1.0, 3.0)
	for i: int in 2:
		await _ir(_usuario, Vector2(-_dir * 8, 0), 0.12)
		_polvareda(_usuario)
		_terremoto(0.1)
		await _ir(_usuario, Vector2(-_dir * 3, 0), 0.08)
	await _ir(_usuario, Vector2(-_dir * 12, 2), 0.16)
	_polvareda(_usuario)
	colmillos.visible = true
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.17)
	# Clava los colmillos y los alza.
	_terremoto(0.5)
	_estallar("explosion_polvo", _rival + Vector2(0, 10))
	colmillos.create_tween().tween_property(colmillos, "rotation", -_dir * 0.6, 0.12)
	create_tween().tween_method(func(y: float) -> void: cabeceo[0] = Vector2(0, y), 0.0, -14.0, 0.12)
	await _ir(_objetivo, Vector2(_dir * 8, -26), 0.14)
	_saltan("polvo", _rival + Vector2(0, 20), 8, 70.0, 60.0)
	await _espera(0.1)
	await _ir(_objetivo, Vector2.ZERO, 0.14)
	_terremoto(0.25)
	_polvareda(_objetivo)
	_apagar(colmillos, 0.12)
	await _espera(0.12)
	await _volver(0.3)


func _plancha_terrestre() -> void:
	# Salta y cae con todo su peso.
	await _ir(_usuario, (_rival - _yo) * 0.45 + Vector2(0, -60), 0.28)
	await _ir(_usuario, (_rival - _yo) * 0.72, 0.1)
	_terremoto(0.45)
	for lado: float in [-1.0, 1.0]:
		_volar(_pieza("polvo", _pies(_objetivo)), _pies(_objetivo) + Vector2(lado * 44, 0), 0.35)
	_saltan("polvo", _pies(_objetivo), 8, 70.0, 150.0)
	await _espera(0.25)
	await _volver(0.3)


func _forcejeo() -> void:
	for i: int in 3:
		await _ir(_usuario, (_rival - _yo) * (0.15 + i * 0.08), 0.07)
		await _ir(_usuario, (_rival - _yo) * 0.05, 0.07)
	_golpe_seco()
	await _volver(0.15)


func _abrazo_de_oso() -> void:
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.2)
	var brazos: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var brazo: Sprite2D = _pieza("zarpa", _rival + Vector2(lado * 66, 4))
		brazo.flip_h = lado > 0.0
		_volar(brazo, _rival + Vector2(lado * 38, 4), 0.2)
		brazos.append(brazo)
	await _espera(0.2)
	for apreton: int in 3:
		for brazo: Sprite2D in brazos:
			brazo.position.x += signf(_rival.x - brazo.position.x) * 4.0
		_sacudir(_objetivo, 0.1)
		await _espera(0.13)
	await _volver(0.2)


func _atadura() -> void:
	# Sus anillos (cuerpo o tentáculos) lo rodean de abajo arriba y aprietan.
	var lazos: Array[Sprite2D] = []
	for i: int in 3:
		var lazo: Sprite2D = _pieza("lazo", _rival + Vector2(_dir * -40, 18 - i * 15))
		_volar(lazo, _rival + Vector2(0, 18 - i * 15), 0.12)
		lazos.append(lazo)
		await _espera(0.13)
	for apreton: int in 2:
		for lazo: Sprite2D in lazos:
			lazo.scale.x = 0.82
		_sacudir(_objetivo, 0.1)
		await _espera(0.12)
		for lazo: Sprite2D in lazos:
			lazo.scale.x = 1.0
		await _espera(0.08)


func _octocontrol() -> void:
	# Ocho tentáculos se alzan a su alrededor.
	var brazos: Array[Sprite2D] = []
	for i: int in 8:
		var x: float = (i - 3.5) * 11.0
		var brazo: Sprite2D = _pieza("tentaculo", Vector2(_yo.x + x, _pies(_usuario).y + 24))
		brazo.flip_h = x > 0.0
		_volar(brazo, brazo.position - Vector2(0, 46 - absf(x) * 0.35), 0.2)
		brazos.append(brazo)
		await _espera(0.03)
	for paso: int in 8:
		for i: int in brazos.size():
			brazos[i].frame = (paso + i) % CUADROS["tentaculo"]
		await _espera(0.08)


func _meneo() -> void:
	for i: int in 4:
		var lado: float = 1.0 if i % 2 == 0 else -1.0
		var raya: Sprite2D = _pieza("meneo", _yo + Vector2(lado * 42, 0))
		raya.flip_h = lado < 0.0
		_apagar(raya, 0.25)
		await _ir(_usuario, Vector2(lado * 8, 0), 0.1)
	await _volver(0.08)


func _salto_agil() -> void:
	for i: int in 2:
		_polvareda(_usuario)
		await _ir(_usuario, Vector2(_dir * (12 - i * 12), -24 + i * 8), 0.13)
		await _ir(_usuario, Vector2(_dir * (18 - i * 18), 0), 0.11)
	_polvareda(_usuario)
	await _espera(0.1)


func _chapoteo() -> void:
	for i: int in 2:
		await _ir(_usuario, Vector2(0, -12), 0.1)
		await _ir(_usuario, Vector2.ZERO, 0.08)
		_saltan("burbuja", _pies(_usuario), 12, 80.0, 190.0)
		_estallar("explosion_agua", _pies(_usuario) + Vector2(0, 10))
		_rafaga("burbuja", 5, 0.3, 0.02, 14.0, 24.0)
		await _espera(0.2)


# ------------------------------------------------------------------ gritos

func _grito_dragon() -> void:
	await _rugir("aro")
	await _subir("fuego", _usuario, 8, 0.3)


func _rugido_del_oso() -> void:
	_terremoto(0.7)
	await _rugir("aro_tierra")
	_sacudir(_objetivo, 0.3)
	_saltan("polvo", _pies(_objetivo), 8, 60.0, 120.0)
	await _espera(0.3)


# ------------------------------------------------------------------ fuego

func _bola_de_fuego() -> void:
	var bola: Sprite2D = _pieza("bola", _boca())
	_animada(bola, 0.06)
	bola.scale = Vector2(0.5, 0.5)
	await _espera(0.14)
	bola.scale = Vector2.ONE
	await _espera(0.08)
	await _volar(bola, _rival, 0.28)
	bola.visible = false
	_sacudir(_objetivo, 0.3)
	await _estallar("explosion", _rival)


func _lanzallamas() -> void:
	_embestir(0.06, 0.1, 0.6)
	await _rafaga("fuego", 22, 0.3, 0.028, 12.0)
	_saltan("fuego", _rival, 8, 30.0, -70.0)
	await _espera(0.25)


func _explosion_de_almas() -> void:
	# Las almas rodean al rival, se juntan y estallan.
	var noche: ColorRect = _velo(Color(0.1, 0.02, 0.2, 0.55))
	var almas: Array[Sprite2D] = []
	for i: int in 7:
		var alma: Sprite2D = _pieza("alma", _boca())
		alma.flip_h = false
		_animada(alma, 0.1)
		almas.append(alma)
	var girar: Callable = func(t: float) -> void:
		for i: int in almas.size():
			var angulo: float = i * TAU / almas.size() + t * 5.0
			var radio: float = 40.0 * (1.0 if t < 0.7 else (1.0 - t) / 0.3)
			var sitio: Vector2 = _rival + Vector2(cos(angulo), sin(angulo) * 0.7) * radio
			almas[i].position = almas[i].position.lerp(sitio, minf(1.0, t * 3.0)).round()
	var vuelta: Tween = _tween()
	vuelta.tween_method(girar, 0.0, 1.0, 0.85)
	await vuelta.finished
	for alma: Sprite2D in almas:
		alma.visible = false
	_terremoto(0.4)
	_saltan("alma", _rival, 8, 90.0)
	_estallar("explosion", _rival)
	await _espera(0.1)
	await _estallar("explosion_alma", _rival)
	noche.visible = false


func _fragua_viva() -> void:
	# El cuerpo se enciende como una fragua y suelta lava fundida.
	_usuario.modulate = FUEGO
	for i: int in 12:
		var brasa: Sprite2D = _pieza("lava", _yo + Vector2.from_angle(i * 2.4) * 46.0)
		_volar(brasa, _yo, 0.28, 0.0, true)
		await _espera(0.03)
	await _espera(0.15)
	_embestir(0.12, 0.06, 0.4)
	await _rafaga("bola", 9, 0.2, 0.035, 8.0)
	_terremoto(0.5)
	var lava: Sprite2D = _pieza("columna_lava", Vector2(_rival.x, _pies(_objetivo).y - 40))
	await _pasar_cuadros(lava, 0.3)
	await _estallar("explosion", _rival)


# ------------------------------------------------------------------ agua

func _geiser() -> void:
	_terremoto(0.2)
	_saltan("burbuja", _pies(_objetivo), 6, 30.0)
	await _espera(0.2)
	var chorro: Sprite2D = _pieza("columna", Vector2(_rival.x, _pies(_objetivo).y - 40))
	var sube: Tween = _tween()
	sube.tween_property(_objetivo, "position:y", _sitios[_objetivo].y - 10.0, 0.12)
	_saltan("burbuja", _rival - Vector2(0, 30), 16, 80.0, 200.0)
	await _pasar_cuadros(chorro, 0.24)
	for i: int in 4:
		chorro.frame = 2 + i % 2
		await _espera(0.07)


func _agua_control() -> void:
	# Las esferas obedecen: salen, giran en fila alrededor del rival y caen a la vez.
	var esferas: Array[Sprite2D] = []
	for i: int in 5:
		esferas.append(_pieza("esfera", _yo))
	var mover: Callable = func(t: float) -> void:
		for i: int in esferas.size():
			var angulo: float = -PI / 2 + i * TAU / 5.0 + t * 6.0
			var sitio: Vector2 = _rival + Vector2(cos(angulo) * 42.0, sin(angulo) * 20.0)
			esferas[i].position = _yo.lerp(sitio, clampf(t * 2.6 - i * 0.12, 0.0, 1.0)).round()
	var giro: Tween = _tween()
	giro.tween_method(mover, 0.0, 1.0, 0.8)
	await giro.finished
	for esfera: Sprite2D in esferas:
		_volar(esfera, _rival, 0.1, 0.0, true)
	await _espera(0.1)
	_saltan("burbuja", _rival, 12, 70.0, 160.0)
	await _estallar("explosion_agua", _rival)


func _pulsochorro() -> void:
	# Tres pulsos de agua a presión.
	for pulso: int in 3:
		_embestir(-0.05, 0.04, 0.12)
		_rafaga("chorro", 7, 0.2, 0.014, 2.0)
		await _espera(0.26)
		_estallar("explosion_agua", _rival)
		_sacudir(_objetivo, 0.12)
	await _espera(0.2)


func _tintazo() -> void:
	# Un chorro de tinta seguido que le cubre la cara.
	_tenir(_usuario, Color(0.7, 0.6, 0.9), 0.4)
	await _ir(_usuario, Vector2(-_dir * 7, 0), 0.2)
	_ir(_usuario, Vector2(_dir * 5, 0), 0.08)
	_rafaga("tinta", 34, 0.2, 0.016, 3.0)
	await _espera(0.22)
	var mancha: Sprite2D = _pieza("mancha", _rival + Vector2(0, 2))
	mancha.scale = Vector2(0.5, 0.5)
	_estallar("explosion_tinta", _rival)
	_tenir(_objetivo, Color(0.35, 0.28, 0.5), 1.4)
	_sacudir(_objetivo, 0.5)
	await _espera(0.16)
	mancha.scale = Vector2.ONE
	await _espera(0.3)
	_saltan("tinta", _rival, 7, 70.0, 220.0)
	for cuadro: int in [1, 2]:
		mancha.frame = cuadro
		await _espera(0.18)
	_apagar(mancha, 0.25)
	await _volver(0.25)


func _tsunami() -> void:
	var ola: Sprite2D = _pieza("ola", Vector2(120 - _dir * 170, 82))
	_animada(ola, 0.09)
	_terremoto(0.9)
	await _volar(ola, Vector2(_rival.x - _dir * 20, 70), 0.6)
	_sacudir(_objetivo, 0.4)
	_saltan("burbuja", _rival, 18, 90.0, 180.0)
	await _volar(ola, Vector2(120 + _dir * 170, 78), 0.35)


# ------------------------------------------------------------------ planta

func _hojas_vibrantes() -> void:
	for i: int in 12:
		var hoja: Sprite2D = _pieza("hoja", _boca())
		var fin: Vector2 = _rival + Vector2(randf_range(-14, 14), randf_range(-16, 16))
		var vibrar: Callable = func(t: float) -> void:
			hoja.position = (_boca().lerp(fin, t) + Vector2(0, sin(t * 34.0 + i) * 5.0)).round()
			hoja.flip_v = int(t * 20.0) % 2 == 0
		var tween: Tween = _tween()
		tween.tween_method(vibrar, 0.0, 1.0, 0.42)
		tween.tween_callback(hoja.hide)
		await _espera(0.045)
	_sacudir(_objetivo, 0.35)
	await _espera(0.4)


func _golpe_otonal() -> void:
	# Un remolino de hojas secas lo envuelve antes del golpe.
	var hojas: Array[Sprite2D] = []
	for i: int in 14:
		hojas.append(_pieza("hoja_otono", _yo))
	var girar: Callable = func(t: float) -> void:
		for i: int in hojas.size():
			var angulo: float = i * 2.4 + t * 11.0
			var alto: float = 26.0 - fmod(i * 11.0 + t * 60.0, 56.0)
			hojas[i].position = (_yo.lerp(_rival, minf(1.0, t * 2.2)) + Vector2(cos(angulo) * 34.0, alto)).round()
			hojas[i].flip_h = sin(angulo) > 0.0
			hojas[i].z_index = 0 if sin(angulo) > 0.0 else -1
	var giro: Tween = _tween()
	giro.tween_method(girar, 0.0, 1.0, 0.75)
	await giro.finished
	for hoja: Sprite2D in hojas:
		hoja.visible = false
	_embestir(0.4, 0.1, 0.25)
	await _espera(0.09)
	_golpe_seco()
	_saltan("hoja_otono", _rival, 12, 70.0, 60.0, 300.0)
	await _espera(0.4)


func _llamado_aurora() -> void:
	# Se hace de noche, aparece la aurora y sus luces caen sobre el rival.
	var noche: ColorRect = _velo(Color(0.02, 0.06, 0.2, 0.6))
	var luces: Sprite2D = _pieza("aurora", Vector2(120, 32))
	_al_fondo(luces)
	luces.modulate.a = 0.0
	_animada(luces, 0.14)
	var sale: Tween = _tween()
	sale.tween_property(luces, "modulate:a", 1.0, 0.3)
	await _espera(0.45)
	for i: int in 12:
		var luz: Sprite2D = _pieza("brillo", Vector2(_rival.x + randf_range(-40, 40), 12))
		luz.modulate = [Color("#6CF0B4"), Color("#58C8F8"), Color("#E090F0")][i % 3]
		_animada(luz, 0.06)
		_volar(luz, _rival + Vector2(randf_range(-18, 18), randf_range(-14, 14)), 0.26, 0.0, true)
		await _espera(0.04)
	_sacudir(_objetivo, 0.3)
	await _espera(0.3)
	noche.visible = false


func _fotosintesis() -> void:
	for x: float in [-24.0, 0.0, 24.0]:
		var rayo: Sprite2D = _pieza("rayo", Vector2(_yo.x + x, 62))
		_parpadeo(rayo, 5)
		await _espera(0.1)
	_tenir(_usuario, Color(1.15, 1.5, 0.9), 0.7)
	await _subir("brillo", _usuario, 12, 0.7)


func _placas_vitales() -> void:
	_embestir(0.06, 0.1, 0.4)
	await _rafaga("placa", 7, 0.26, 0.07, 14.0, 22.0, 9.0)
	_sacudir(_objetivo, 0.25)
	await _absorber()


# ================================================================== Dino-dots 2
# Los tiempos de cada animación van con su sonido (generar_sonidos.py, ATAQUES de Dino-dots 2).

# ------------------------------------------------------------------ normal

func _rugido_titanico() -> void:
	# El rugido hace temblar el suelo y el rival se encoge.
	_terremoto(1.0)
	_saltan("polvo", _pies(_usuario), 6, 50.0, 100.0)
	await _rugir("aro_tierra")
	await _espera(0.15)


func _enredo() -> void:
	# Lo enreda con lo que tenga: el pulpo con tentáculos que salen del suelo; los demás
	# (Ferroboa, una serpiente) se le enroscan con el cuerpo y aprietan.
	if String(_usuario.especie.id) != "gigactopus":
		await _enroscar()
		return
	var brazos: Array[Sprite2D] = []
	for i: int in 4:
		var x: float = (i - 1.5) * 16.0
		var brazo: Sprite2D = _pieza("tentaculo", Vector2(_rival.x + x, _pies(_objetivo).y + 20))
		brazo.flip_h = x > 0.0
		_volar(brazo, brazo.position - Vector2(0, 40), 0.2)
		brazos.append(brazo)
		await _espera(0.05)
	await _espera(0.15)
	for paso: int in 6:
		for i: int in brazos.size():
			brazos[i].frame = (paso + i) % CUADROS["tentaculo"]
		if paso % 2 == 0:
			_sacudir(_objetivo, 0.12)
		await _espera(0.09)


func _enroscar() -> void:
	# Se lanza, sus anillos rodean al rival de abajo arriba y aprietan dos veces.
	await _ir(_usuario, (_rival - _yo) * 0.3, 0.12)
	var lazos: Array[Sprite2D] = []
	for i: int in 3:
		var lazo: Sprite2D = _pieza("lazo", _rival + Vector2(_dir * -40, 16 - i * 14))
		_volar(lazo, _rival + Vector2(0, 16 - i * 14), 0.12)
		lazos.append(lazo)
		await _espera(0.1)
	for apreton: int in 2:
		for lazo: Sprite2D in lazos:
			lazo.scale.x = 0.8
		_sacudir(_objetivo, 0.12)
		await _espera(0.14)
		for lazo: Sprite2D in lazos:
			lazo.scale.x = 1.0
		await _espera(0.08)
	for lazo: Sprite2D in lazos:
		lazo.visible = false
	await _volver(0.15)


func _ecorracido() -> void:
	# Patalea, levanta la cabeza y se crece.
	for i: int in 3:
		await _ir(_usuario, Vector2(0, -6), 0.06)
		await _ir(_usuario, Vector2.ZERO, 0.06)
		_polvareda(_usuario)
	await _espera(0.15)


func _aullido_boreal() -> void:
	await _rugir("aro_hielo")
	_saltan("copo", _rival, 8, 50.0, 40.0)
	await _espera(0.15)


func _bramido_ancestral() -> void:
	# Retumba todo el bosque: caen hojas y el rival se encoge.
	_terremoto(0.8)
	_llueven("hoja", 10, 0.04, 70.0, 0.5)
	await _rugir("aro_tierra")
	await _espera(0.15)


# ------------------------------------------------------------------ fuego

func _quemador_de_almas() -> void:
	# Almas encendidas rodean al rival y arden sobre él.
	var noche: ColorRect = _velo(Color(0.2, 0.02, 0.05, 0.55))
	_tenir(_usuario, FUEGO, 0.8)
	await _rafaga("alma", 6, 0.3, 0.06, 14.0, 10.0)
	_tenir(_objetivo, FUEGO, 0.8)
	_rafaga("fuego", 10, 0.2, 0.02, 14.0)
	await _espera(0.22)
	_terremoto(0.3)
	_estallar("explosion", _rival)
	await _estallar("explosion_alma", _rival)
	noche.visible = false


func _sables_relampago() -> void:
	# Los sables cargados de estática se clavan, salta la descarga y la vida vuelve al usuario.
	_tenir(_usuario, AMARILLO, 0.6)
	await _chispear(_usuario, 3)
	for lado: float in [-1.0, 1.0]:
		var sable: Sprite2D = _pieza("sable", _rival + Vector2(lado * 20, -40))
		sable.flip_h = lado > 0.0
		sable.modulate = AMARILLO
		_volar(sable, _rival + Vector2(-lado * 4, 4), 0.2)
	await _espera(0.2)
	_sacudir(_objetivo, 0.3)
	_estallar("explosion_rayo", _rival)
	await _chispear(_objetivo, 5)
	await _absorber()


func _embite_solar() -> void:
	# Junta la luz del sol (el turno anterior) y la descarga de un golpe.
	for x: float in [-20.0, 0.0, 20.0]:
		_parpadeo(_pieza("rayo", Vector2(_yo.x + x, 50)), 3)
	_tenir(_usuario, Color(1.8, 1.4, 0.6), 0.6)
	await _subir("brillo", _usuario, 8, 0.3)
	await _ir(_usuario, Vector2(-_dir * 10, 0), 0.1)
	for i: int in 4:
		_apagar(_pieza("fuego", _yo + (_rival - _yo) * 0.15 * i + Vector2(0, 14)), 0.4)
	await _ir(_usuario, (_rival - _yo) * 0.62, 0.12)
	_terremoto(0.4)
	_estallar("explosion", _rival)
	_saltan("fuego", _rival, 10, 60.0, -40.0)
	await _volver(0.3)


func _mandibula_volcanica() -> void:
	_tenir(_usuario, FUEGO, 0.5)
	await _morder("mandibula_lava")
	_saltan("lava", _rival, 8, 40.0, 80.0)
	await _espera(0.3)


func _giro_de_lava() -> void:
	# Las fauces de un cocodrilo de fuego, de pie, lo atrapan y dan dos vueltas con él (el giro de la muerte).
	var boca: Node2D = Node2D.new()
	boca.position = _rival
	boca.scale = Vector2(0.3, 0.3)
	boca.modulate.a = 0.0
	add_child(boca)
	var mitades: Array[Sprite2D] = _fauces(boca, Vector2(0, BISAGRA_FAUCE.y / 2.0))
	var aparecer: Tween = _tween().set_parallel()
	aparecer.tween_property(boca, "scale", Vector2.ONE, 0.15).set_ease(Tween.EASE_OUT)
	aparecer.tween_property(boca, "modulate:a", 1.0, 0.1)
	await aparecer.finished
	await _cerrar_fauces(mitades)
	_sacudir(_objetivo, 0.2)
	_saltan("lava", _rival, 6, 34.0, 100.0)
	await _espera(0.23)
	# Rueda sobre su eje (de pie, así que el eje es vertical): fauces y rival se voltean juntos, dos vueltas.
	var pivote: Vector2 = _objetivo.pivot_offset
	_objetivo.pivot_offset = _rival - _objetivo.position
	var rodar: Callable = func(vueltas: float) -> void:
		var ancho: float = cos(vueltas * TAU)
		var sombra: float = 0.6 + 0.4 * absf(ancho)
		boca.scale.x = ancho
		boca.modulate = Color(sombra, sombra, sombra)
		_objetivo.scale.x = ancho
	var girar: Tween = _tween()
	girar.tween_method(rodar, 0.0, 2.0, 0.68).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	for i: int in 8:
		_apagar(_pieza("lava", _rival + Vector2.from_angle(i * 0.8) * 30.0), 0.3)
		await _espera(0.085)
	# Las chispas duran lo mismo que el giro: si ya acabó, esperarlo dejaría el combate pegado.
	if girar.is_running():
		await girar.finished
	_objetivo.scale.x = 1.0
	_objetivo.pivot_offset = pivote
	_tween().tween_property(boca, "modulate:a", 0.0, 0.15)
	_tenir(_objetivo, FUEGO, 0.6)
	await _estallar("explosion", _rival)


# ------------------------------------------------------------------ agua

func _zambullida() -> void:
	# Se lanza desde lo alto con todo su peso.
	await _ir(_usuario, (_rival - _yo) * 0.4 + Vector2(0, -70), 0.26)
	await _ir(_usuario, (_rival - _yo) * 0.72, 0.1)
	_terremoto(0.35)
	_estallar("explosion_agua", _rival + Vector2(0, 10))
	_saltan("burbuja", _rival, 16, 90.0, 200.0)
	await _espera(0.3)
	await _volver(0.25)


func _giro_torpedo() -> void:
	# Gira como un torpedo y deja una estela de agua.
	await _ir(_usuario, Vector2(-_dir * 8, 0), 0.08)
	for i: int in 4:
		var estela: Sprite2D = _pieza("corriente", _yo + (_rival - _yo) * 0.15 * i)
		_animada(estela, 0.05)
		_apagar(estela, 0.35)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.12)
	_sacudir(_objetivo, 0.25)
	_estallar("explosion_agua", _rival)
	await _volver(0.25)


func _pesca_submarina() -> void:
	# Se hunde y sale de golpe bajo el rival, como un gran pescador.
	var hundir: Tween = _tween()
	hundir.tween_property(_usuario, "modulate:a", 0.0, 0.2)
	await _ir(_usuario, Vector2(0, 16), 0.2)
	_saltan("burbuja", _pies(_objetivo), 6, 24.0)
	await _espera(0.25)
	var chorro: Sprite2D = _pieza("columna", Vector2(_rival.x, _pies(_objetivo).y - 40))
	_tween().tween_property(_objetivo, "position:y", _sitios[_objetivo].y - 12.0, 0.12)
	_saltan("burbuja", _rival - Vector2(0, 20), 12, 80.0, 200.0)
	await _pasar_cuadros(chorro, 0.24)
	chorro.visible = false
	_usuario.modulate.a = 1.0
	await _ir(_usuario, Vector2.ZERO, 0.15)
	await _ir(_objetivo, Vector2.ZERO, 0.1)


func _prensa_marina() -> void:
	# La mordida más fuerte de los mares: enorme y con agua.
	_embestir(0.35, 0.2, 0.3)
	var dientes: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mandibula: Sprite2D = _pieza("mandibula_hierro", _rival + Vector2(0, lado * 46))
		mandibula.flip_v = lado > 0.0
		mandibula.scale = Vector2(1.4, 1.4)
		dientes.append(mandibula)
		_volar(mandibula, _rival + Vector2(0, lado * 34), 0.2)
	await _espera(0.22)
	for mandibula: Sprite2D in dientes:
		_volar(mandibula, _rival + Vector2(0, signf(mandibula.position.y - _rival.y) * 10), 0.05)
	await _espera(0.05)
	_terremoto(0.3)
	_sacudir(_objetivo, 0.35)
	_estallar("explosion_agua", _rival)
	await _espera(0.35)
	for mandibula: Sprite2D in dientes:
		mandibula.visible = false


func _criocontrol() -> void:
	# El agua helada gira alrededor del rival y se congela bajo él.
	var copos: Array[Sprite2D] = []
	for i: int in 6:
		var copo: Sprite2D = _pieza("copo", _yo)
		_animada(copo, 0.08)
		copos.append(copo)
	var mover: Callable = func(t: float) -> void:
		for i: int in copos.size():
			var angulo: float = i * TAU / copos.size() + t * 7.0
			var sitio: Vector2 = _rival + Vector2(cos(angulo) * 40.0, sin(angulo) * 18.0)
			copos[i].position = _yo.lerp(sitio, clampf(t * 2.6 - i * 0.1, 0.0, 1.0)).round()
	var giro: Tween = _tween()
	giro.tween_method(mover, 0.0, 1.0, 0.7)
	await giro.finished
	for copo: Sprite2D in copos:
		copo.visible = false
	var hielo: Sprite2D = _pieza("columna_hielo", Vector2(_rival.x, _pies(_objetivo).y - 40))
	_tenir(_objetivo, HIELO, 0.8)
	await _pasar_cuadros(hielo, 0.28)
	await _espera(0.2)
	hielo.visible = false


# ------------------------------------------------------------------ planta

func _escudo_hoja() -> void:
	# Las hojas duras se juntan en un escudo.
	var escudo: Sprite2D = _pieza("escudo_hoja", _yo + Vector2(_dir * 30, 0))
	escudo.modulate.a = 0.0
	for i: int in 8:
		var hoja: Sprite2D = _pieza("hoja", _yo + Vector2.from_angle(i * 0.8) * 44.0)
		_volar(hoja, escudo.position, 0.25, 0.0, true)
		await _espera(0.03)
	_tween().tween_property(escudo, "modulate:a", 1.0, 0.15)
	await _espera(0.2)
	await _parpadeo(escudo, 2)
	await _espera(0.15)
	escudo.visible = false


func _puas_vitales() -> void:
	# Clava sus púas y le roba la vida.
	_embestir(0.06, 0.1, 0.4)
	for i: int in 6:
		var pua: Sprite2D = _pieza("placa", _boca())
		pua.modulate = VERDE
		pua.create_tween().tween_property(pua, "rotation", 9.0 * _dir, 0.24)
		_volar(pua, _rival + Vector2(randf_range(-14, 14), randf_range(-14, 14)), 0.24, 20.0, true)
		await _espera(0.06)
	await _espera(0.24)
	_sacudir(_objetivo, 0.25)
	await _absorber()


func _parallamado() -> void:
	# El llamado de la cresta suena como un cuerno y entumece al rival.
	_sacudir(_usuario, 0.3)
	for i: int in 3:
		var nota: Sprite2D = _pieza("nota", _boca() + Vector2(0, -10))
		nota.frame = i
		_volar(nota, _rival + Vector2(0, -10 + i * 8), 0.4, 16.0, true)
		await _espera(0.15)
	await _espera(0.3)
	_tenir(_objetivo, AMARILLO, 0.6)
	await _chispear(_objetivo, 6)


func _cola_latigo() -> void:
	# Un restallido por golpe (se anima en cada golpe).
	_embestir(0.2, 0.06, 0.12)
	await _espera(0.04)
	var raya: Sprite2D = _pieza("barrido", _rival + Vector2(randf_range(-8, 8), randf_range(-10, 10)))
	raya.flip_v = randf() < 0.5
	await _pasar_cuadros(raya, 0.12)


func _latigo_de_lianas() -> void:
	# Se cuelga de las lianas y azota.
	await _ir(_usuario, Vector2(-_dir * 6, -8), 0.14)
	var liana: Sprite2D = _pieza("lazo", _yo + (_rival - _yo) * 0.5)
	liana.modulate = VERDE
	liana.rotation = -_dir * 0.4
	liana.create_tween().tween_property(liana, "rotation", _dir * 0.3, 0.16)
	await _espera(0.16)
	liana.visible = false
	_ir(_usuario, Vector2.ZERO, 0.15)
	await _pasar_cuadros(_pieza("barrido_hoja", _rival), 0.18)
	_sacudir(_objetivo, 0.25)
	_saltan("hoja", _rival, 6, 50.0, 60.0, 300.0)
	await _espera(0.3)


func _ramoneo() -> void:
	# Estira el cuello hasta las copas y come hojas.
	await _ir(_usuario, Vector2(0, -16), 0.25)
	for i: int in 8:
		var hoja: Sprite2D = _pieza("hoja", Vector2(_yo.x + randf_range(-30, 30), 4))
		_volar(hoja, _boca() + Vector2(0, -16), 0.3, 0.0, true)
		await _espera(0.06)
	await _ir(_usuario, Vector2.ZERO, 0.2)
	_tenir(_usuario, Color(1.15, 1.5, 0.9), 0.6)
	await _subir("brillo", _usuario, 10, 0.5)


func _savia_letal() -> void:
	# Lo baña en savia venenosa.
	_embestir(0.06, 0.1, 0.5)
	await _rafaga("gota_veneno", 16, 0.26, 0.025, 12.0, 24.0)
	_estallar("explosion_veneno", _rival)
	_tenir(_objetivo, VENENO, 1.0)
	_sacudir(_objetivo, 0.4)
	_saltan("gota_veneno", _rival, 10, 60.0, 180.0)
	await _espera(0.45)


# ------------------------------------------------------------------ tierra

func _cornada_subterranea() -> void:
	# Se mete bajo tierra y embiste desde abajo con el cuerno.
	_polvareda(_usuario)
	_tween().tween_property(_usuario, "modulate:a", 0.0, 0.2)
	await _ir(_usuario, Vector2(0, 20), 0.2)
	_terremoto(0.4)
	_saltan("polvo", _pies(_objetivo), 6, 30.0)
	await _espera(0.3)
	var cuerno: Sprite2D = _pieza("cuerno", _pies(_objetivo) + Vector2(0, 30))
	_volar(cuerno, _rival, 0.12)
	_ir(_objetivo, Vector2(0, -16), 0.12)
	await _espera(0.12)
	_estallar("explosion_polvo", _pies(_objetivo))
	_sacudir(_objetivo, 0.3)
	await _espera(0.15)
	cuerno.visible = false
	_usuario.modulate.a = 1.0
	_ir(_objetivo, Vector2.ZERO, 0.15)
	await _volver(0.2)


func _sismo() -> void:
	_terremoto(1.0)
	for i: int in 3:
		_polvareda(_usuario)
		_polvareda(_objetivo)
		_saltan("roca", _pies(_objetivo), 4, 50.0, 160.0, 360.0)
		_sacudir(_objetivo, 0.2)
		await _espera(0.3)
	await _espera(0.15)


func _grito_de_la_montana() -> void:
	# El rugido hace caer rocas sobre el rival.
	await _rugir("aro_tierra")
	_terremoto(0.5)
	await _llueven("roca", 6, 0.07, 30.0, 0.3)
	_estallar("explosion_polvo", _rival)
	await _espera(0.15)


func _patadon_terrestre() -> void:
	await _ir(_usuario, Vector2(-_dir * 8, -14), 0.12)
	await _ir(_usuario, (_rival - _yo) * 0.55, 0.12)
	_terremoto(0.3)
	_golpe_seco()
	_polvareda(_objetivo)
	await _volver(0.3)


func _marea_de_lodo() -> void:
	var ola: Sprite2D = _pieza("ola_lodo", Vector2(120 - _dir * 170, 82))
	_animada(ola, 0.09)
	_terremoto(0.7)
	await _volar(ola, Vector2(_rival.x - _dir * 20, 72), 0.5)
	_sacudir(_objetivo, 0.4)
	_tenir(_objetivo, Color(0.75, 0.6, 0.45), 0.8)
	_saltan("lodo", _rival, 12, 80.0, 180.0)
	await _volar(ola, Vector2(120 + _dir * 170, 78), 0.3)


func _emboscada_de_magma() -> void:
	# Estaba bajo la lava (el turno anterior). Bajo el rival se abre otro charco y de él salen, de pie, las
	# fauces de un cocodrilo de fuego que se cierran sobre él. Luego el dino sale de su charco.
	var pies: Vector2 = _pies(_objetivo)
	_terremoto(0.9)
	var charco: Sprite2D = _pieza("charco_lava", pies + Vector2(0, 2))
	_animada(charco, 0.12)
	charco.scale = Vector2(0.0, 1.0)
	_tween().tween_property(charco, "scale:x", 1.5, 0.2)
	_saltan("lava", pies, 5, 26.0, 90.0)
	await _espera(0.3)
	# Las dos mitades giran sobre la bisagra, en la lava; lo que aún está bajo el suelo no se ve.
	var recorte: Control = Control.new()
	recorte.clip_contents = true
	recorte.size = Vector2(ESCENARIO.x, pies.y + 3.0)
	add_child(recorte)
	move_child(recorte, 0)
	var mitades: Array[Sprite2D] = _fauces(recorte, pies + Vector2(0, 84))
	var subir: Tween = _tween().set_parallel()
	for mitad: Sprite2D in mitades:
		subir.tween_property(mitad, "position:y", pies.y + 3.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	await subir.finished
	_sacudir(_objetivo, 0.15)
	await _espera(0.15)
	# ¡Muerde!
	await _cerrar_fauces(mitades)
	_estallar("explosion", _rival)
	_saltan("lava", _rival, 8, 40.0, 120.0)
	_sacudir(_objetivo, 0.35)
	_tenir(_objetivo, FUEGO, 0.6)
	await _espera(0.35)
	var bajar: Tween = _tween().set_parallel()
	for mitad: Sprite2D in mitades:
		bajar.tween_property(mitad, "position:y", pies.y + 88.0, 0.25).set_ease(Tween.EASE_IN)
	bajar.tween_property(charco, "scale:x", 0.0, 0.2).set_delay(0.15)
	await bajar.finished
	# El dino vuelve a salir de su charco.
	if _usuario.hundido > 0.0:
		await _salir(_usuario)


## Las dos mitades de las fauces de un cocodrilo de fuego (fauce_lava.png), de pie y abiertas, con la bisagra
## abajo, en `bisagra` de `padre`.
func _fauces(padre: Node, bisagra: Vector2) -> Array[Sprite2D]:
	var mitades: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mitad: Sprite2D = Sprite2D.new()
		mitad.texture = load(RUTA % "fauce_lava")
		mitad.centered = false
		mitad.flip_h = lado > 0.0
		mitad.offset = -Vector2(BISAGRA_FAUCE.x if lado < 0.0 else mitad.texture.get_width() - BISAGRA_FAUCE.x, BISAGRA_FAUCE.y)
		mitad.position = bisagra
		mitad.rotation = lado * ABIERTA_FAUCE
		padre.add_child(mitad)
		mitades.append(mitad)
	return mitades


## ¡Muerden!
func _cerrar_fauces(mitades: Array[Sprite2D]) -> void:
	var morder: Tween = _tween().set_parallel()
	for mitad: Sprite2D in mitades:
		morder.tween_property(mitad, "rotation", 0.0, 0.07).set_ease(Tween.EASE_IN)
	await morder.finished


## Emboscada de magma, primer turno: un charco de lava se abre a sus pies y el dino se hunde en él. Se queda
## abajo (hundido) hasta que ataca o algo lo saca (`salir_de_la_lava`).
func sumergirse(sprite: SpriteDino) -> void:
	_sitios = {sprite: sprite.position}
	Sonido.efecto(&"sumergirse_lava")
	var abrir: Tween = _tween()
	abrir.tween_property(sprite, "charco", 1.0, 0.25)
	await abrir.finished
	_saltan("lava", _pies(sprite), 5, 28.0, 110.0)
	_sacudir(sprite, 0.7)
	_tenir(sprite, FUEGO, 0.8)
	var hundir: Tween = _tween()
	hundir.tween_property(sprite, "hundido", 1.0, 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await hundir.finished
	_saltan("lava", _pies(sprite), 4, 22.0, 90.0)
	await _espera(0.35)
	_limpiar()


## Sale de la lava sin atacar (lo paralizaron o congelaron, vuelve al equipo o se debilitó).
func salir_de_la_lava(sprite: SpriteDino) -> void:
	_sitios = {sprite: sprite.position}
	Sonido.efecto(&"salir_lava")
	await _salir(sprite)
	_limpiar()


func _salir(sprite: SpriteDino) -> void:
	_saltan("lava", _pies(sprite), 5, 30.0, 110.0)
	_tenir(sprite, FUEGO, 0.6)
	var tween: Tween = _tween()
	tween.tween_property(sprite, "hundido", 0.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(sprite, "charco", 0.0, 0.25)
	await tween.finished


func _escamas_de_obsidiana() -> void:
	var escudo: Sprite2D = _pieza("escudo_obsidiana", _yo + Vector2(_dir * 30, 0))
	_tenir(_usuario, Color(0.55, 0.5, 0.65), 0.8)
	await _parpadeo(escudo, 3)
	_saltan("lava", _yo, 6, 40.0, 60.0)
	await _espera(0.15)
	escudo.visible = false


func _pisoton_colosal() -> void:
	await _ir(_usuario, Vector2(0, -20), 0.25)
	await _ir(_usuario, Vector2.ZERO, 0.08)
	_terremoto(0.6)
	_polvareda(_usuario)
	_estallar("explosion_polvo", _pies(_objetivo))
	_saltan("roca", _pies(_objetivo), 5, 50.0, 160.0, 360.0)
	_sacudir(_objetivo, 0.4)
	await _espera(0.45)


func _bloque_de_piramide() -> void:
	# Arranca un bloque de piedra y lo lanza.
	var bloque: Sprite2D = _pieza("bloque", _pies(_usuario))
	await _volar(bloque, _yo + Vector2(0, -44), 0.3)
	_saltan("polvo", _pies(_usuario), 4, 30.0)
	await _espera(0.1)
	await _volar(bloque, _rival, 0.3, 30.0)
	bloque.visible = false
	_terremoto(0.3)
	_estallar("explosion_polvo", _rival)
	_saltan("roca", _rival, 6, 70.0, 180.0, 360.0)
	_sacudir(_objetivo, 0.3)
	await _espera(0.35)


# ------------------------------------------------------------------ hielo

func _marfil_helado() -> void:
	# Embiste con los colmillos cubiertos de hielo.
	_tenir(_usuario, HIELO, 0.6)
	await _ir(_usuario, Vector2(-_dir * 10, 0), 0.16)
	_polvareda(_usuario)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.14)
	_estallar("explosion_hielo", _rival)
	_saltan("copo", _rival, 8, 70.0, 60.0)
	_sacudir(_objetivo, 0.3)
	await _volver(0.3)


func _aurora_boreal() -> void:
	# Luces heladas que caen del cielo.
	var noche: ColorRect = _velo(Color(0.02, 0.06, 0.2, 0.6))
	var luces: Sprite2D = _pieza("aurora", Vector2(120, 32))
	_al_fondo(luces)
	_animada(luces, 0.14)
	await _espera(0.3)
	await _llueven("carambano", 8, 0.06, 30.0, 0.25)
	_estallar("explosion_hielo", _rival)
	_tenir(_objetivo, HIELO, 0.6)
	await _espera(0.35)
	noche.visible = false


func _serenata() -> void:
	# Toca una pequeña serenata con la trompa.
	for i: int in 5:
		var nota: Sprite2D = _pieza("nota", _boca() + Vector2(0, -8))
		nota.frame = i % CUADROS["nota"]
		_volar(nota, nota.position + Vector2(_dir * randf_range(10, 30), -40), 0.6, 0.0, true)
		_ir(_usuario, Vector2(0, -3 if i % 2 == 0 else 0), 0.12)
		await _espera(0.14)
	_tenir(_usuario, Color(1.15, 1.5, 0.9), 0.6)
	await _subir("brillo", _usuario, 8, 0.4)


func _cresta_helada() -> void:
	_embestir(0.4, 0.15, 0.25)
	await _espera(0.12)
	await _pasar_cuadros(_pieza("tajo_hielo", _rival + Vector2(0, -10)), 0.2)
	_sacudir(_objetivo, 0.25)
	_saltan("copo", _rival, 6, 50.0, 60.0)
	await _espera(0.25)


func _aliento_gelido() -> void:
	_embestir(0.05, 0.1, 0.5)
	await _rafaga("copo", 14, 0.3, 0.03, 10.0)
	_tenir(_objetivo, HIELO, 0.7)
	_sacudir(_objetivo, 0.3)
	await _espera(0.3)


func _avalancha() -> void:
	# Cae una avalancha de hielo sobre el rival.
	_terremoto(0.9)
	await _llueven("carambano", 6, 0.05, 30.0, 0.25)
	_llueven("roca", 5, 0.05, 30.0, 0.25)
	await _espera(0.25)
	_estallar("explosion_hielo", _rival)
	_sacudir(_objetivo, 0.4)
	_saltan("copo", _rival, 10, 80.0, 120.0)
	await _espera(0.4)


func _colmillo_de_escarcha() -> void:
	_tenir(_usuario, HIELO, 0.5)
	await _morder("mandibula_hielo")
	_tenir(_objetivo, HIELO, 0.6)
	_saltan("copo", _rival, 8, 50.0, 60.0)
	await _espera(0.3)


func _ventisca() -> void:
	# Una tormenta de nieve cruza toda la pantalla.
	var blanco: ColorRect = _velo(Color(0.8, 0.9, 1.0, 0.35))
	for i: int in 26:
		var copo: Sprite2D = _pieza("copo", Vector2(120 - _dir * 140, randf_range(10, 130)))
		copo.frame = i % 2
		_volar(copo, Vector2(120 + _dir * 140, copo.position.y + randf_range(10, 40)), 0.45, 0.0, true)
		await _espera(0.03)
	_tenir(_objetivo, HIELO, 0.7)
	_sacudir(_objetivo, 0.4)
	await _espera(0.45)
	blanco.visible = false


func _garra_helada() -> void:
	_embestir(0.3, 0.12, 0.25)
	await _espera(0.1)
	_sacudir(_objetivo, 0.4)
	await _tajos("tajo_hielo", 3, 14.0, 0.06)
	_estallar("explosion_hielo", _rival)
	await _espera(0.2)


# ------------------------------------------------------------------ eléctrico

func _choque_estatico() -> void:
	_chispear(_usuario, 5)
	await _espera(0.2)
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.12)
	_estallar("explosion_rayo", _rival)
	_sacudir(_objetivo, 0.3)
	await _volver(0.25)


func _desgarro_electrico() -> void:
	# Un zarpazo eléctrico por golpe (se anima en cada golpe).
	_embestir(0.25, 0.06, 0.14)
	await _espera(0.05)
	var tajo: Sprite2D = _pieza("tajo_rayo", _rival + Vector2(randf_range(-10, 10), randf_range(-8, 8)))
	tajo.flip_h = randf() < 0.5
	_chispear(_objetivo, 3)
	await _pasar_cuadros(tajo, 0.15)


func _octopunzada() -> void:
	# Los ocho tentáculos cargados pinchan uno tras otro.
	_tenir(_usuario, AMARILLO, 0.6)
	for i: int in 4:
		var brazo: Sprite2D = _pieza("tentaculo", _yo + Vector2(_dir * 20, (i - 1.5) * 10))
		brazo.modulate = AMARILLO
		_volar(brazo, _rival + Vector2(-_dir * 18, (i - 1.5) * 10), 0.12, 0.0, true)
		await _espera(0.08)
	_estallar("explosion_rayo", _rival)
	_sacudir(_objetivo, 0.3)
	await _chispear(_objetivo, 6)


func _carga_aleta() -> void:
	# Las placas se cargan y embiste.
	_tenir(_usuario, AMARILLO, 0.7)
	await _chispear(_usuario, 5)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.14)
	_estallar("explosion_rayo", _rival)
	_sacudir(_objetivo, 0.3)
	await _volver(0.3)


func _chispazo() -> void:
	# Chispa rápida de la cola.
	var chispa: Sprite2D = _pieza("chispa", _yo + Vector2(-_dir * 18, -6))
	_animada(chispa, 0.03)
	await _volar(chispa, _rival, 0.18, 14.0)
	chispa.visible = false
	_sacudir(_objetivo, 0.2)
	await _estallar("explosion_rayo", _rival)


func _rayo_de_tormenta() -> void:
	# Llama a un rayo de las tormentas de ceniza.
	var cielo: ColorRect = _velo(Color(0.1, 0.08, 0.15, 0.55))
	_chispear(_usuario, 4)
	await _espera(0.3)
	await _relampago(_rival + Vector2(-8, 0))
	_terremoto(0.3)
	await _relampago(_rival + Vector2(8, 0))
	_tenir(_objetivo, AMARILLO, 0.5)
	await _espera(0.2)
	cielo.visible = false


func _abrazo_voltaico() -> void:
	# Se enrosca y descarga.
	var lazos: Array[Sprite2D] = []
	for i: int in 3:
		var lazo: Sprite2D = _pieza("lazo", _rival + Vector2(_dir * -40, 16 - i * 14))
		_volar(lazo, _rival + Vector2(0, 16 - i * 14), 0.12)
		lazos.append(lazo)
		await _espera(0.1)
	for lazo: Sprite2D in lazos:
		lazo.modulate = AMARILLO
	_estallar("explosion_rayo", _rival)
	_sacudir(_objetivo, 0.4)
	await _chispear(_objetivo, 8)
	for lazo: Sprite2D in lazos:
		lazo.visible = false


# ------------------------------------------------------------------ volador

func _ventarron() -> void:
	_aletear(3)
	for i: int in 3:
		var raya: Sprite2D = _pieza("barrido_viento", _rival + Vector2(0, (i - 1) * 12))
		_pasar_cuadros(raya, 0.2)
		await _espera(0.12)
	_sacudir(_objetivo, 0.35)
	_saltan("polvo", _pies(_objetivo), 4, 40.0)
	await _espera(0.3)


func _aleteo() -> void:
	await _aletear(2)
	_saltan("pluma", _yo, 5, 40.0, 40.0, 180.0)
	await _barrer("barrido_viento")


func _vuelo_bajo() -> void:
	# Rasante sobre el agua, muy rápido.
	await _ir(_usuario, Vector2(-_dir * 6, 8), 0.06)
	for i: int in 4:
		_saltan("burbuja", _pies(_usuario) + (_rival - _yo) * 0.15 * i, 3, 30.0, 120.0)
	await _ir(_usuario, (_rival - _yo) * 0.6 + Vector2(0, 8), 0.1)
	_golpe_seco()
	await _volver(0.2)


func _vuelo_veloz() -> void:
	# Sale volando y vuelve más rápido.
	_saltan("pluma", _yo, 4, 40.0, 40.0, 180.0)
	await _ir(_usuario, Vector2(_dir * 30, -60), 0.15)
	_usuario.position = _sitios[_usuario] + Vector2(-_dir * 40, -50)
	await _ir(_usuario, Vector2.ZERO, 0.15)
	await _espera(0.15)


func _picotazo() -> void:
	_embestir(0.45, 0.08, 0.15)
	await _espera(0.08)
	_sacudir(_objetivo, 0.2)
	_saltan("pluma", _rival, 3, 30.0, 40.0, 180.0)
	await _estallar("explosion_polvo", _rival + Vector2(-_dir * 8, -6))


func _emboscada_voladora() -> void:
	await _en_picada()
	_terremoto(0.3)
	_golpe_seco()
	_saltan("pluma", _rival, 6, 50.0, 40.0, 180.0)
	await _volver(0.3)


func _hacha_pico() -> void:
	# El pico cae como un hacha.
	await _ir(_usuario, Vector2(-_dir * 6, -18), 0.16)
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.08)
	var corte: Sprite2D = _pieza("tajo_tierra", _rival)
	corte.rotation = _dir * 1.2
	_sacudir(_objetivo, 0.35)
	_saltan("pluma", _rival, 4, 40.0, 40.0, 180.0)
	await _pasar_cuadros(corte, 0.2)
	await _volver(0.25)


func _ciclon() -> void:
	# Un remolino de viento y agua lo levanta.
	var remolino: Sprite2D = _pieza("remolino", Vector2(_yo.x, _rival.y))
	_animada(remolino, 0.05)
	await _volar(remolino, _rival, 0.3)
	_ir(_objetivo, Vector2(0, -14), 0.2)
	for i: int in 3:
		_saltan("burbuja", _rival, 5, 60.0, 80.0)
		await _espera(0.12)
	remolino.visible = false
	_sacudir(_objetivo, 0.3)
	await _ir(_objetivo, Vector2.ZERO, 0.12)
	await _espera(0.15)


func _perforadora() -> void:
	# Sube y baja girando como un taladro.
	await _ir(_usuario, Vector2(0, -70), 0.2)
	var giro: Sprite2D = _pieza("remolino", _rival - Vector2(0, 40))
	_animada(giro, 0.04)
	giro.scale = Vector2(0.6, 0.6)
	_volar(giro, _rival, 0.12)
	await _ir(_usuario, (_rival - _yo) * 0.7, 0.12)
	giro.visible = false
	_golpe_seco()
	_terremoto(0.3)
	await _volver(0.3)


func _planeo() -> void:
	# Planea en una curva suave y no falla.
	var camino: Callable = func(t: float) -> void:
		_usuario.position = (_sitios[_usuario] + (_rival - _yo) * 0.6 * t - Vector2(0, sin(t * PI) * 30.0)).round()
	var tween: Tween = _tween()
	tween.tween_method(camino, 0.0, 1.0, 0.35)
	await tween.finished
	_golpe_seco()
	_saltan("pluma", _rival, 4, 40.0, 40.0, 180.0)
	await _volver(0.25)


# ------------------------------------------------------------------ lucha

func _cornada() -> void:
	var cuerno: Sprite2D = _pieza("cuerno", _yo + Vector2(_dir * 24, -6))
	cuerno.rotation = _dir * PI / 2
	await _ir(_usuario, Vector2(-_dir * 8, 0), 0.1)
	_volar(cuerno, _rival + Vector2(-_dir * 14, 0), 0.12, 0.0, true)
	await _ir(_usuario, (_rival - _yo) * 0.55, 0.12)
	_golpe_seco()
	await _volver(0.25)


func _impulso_cerox() -> void:
	# Escarba y carga con todos sus cuernos.
	for i: int in 2:
		await _ir(_usuario, Vector2(-_dir * 8, 0), 0.1)
		_polvareda(_usuario)
		await _ir(_usuario, Vector2(-_dir * 3, 0), 0.08)
	for i: int in 3:
		var cuerno: Sprite2D = _pieza("cuerno", _yo + Vector2(_dir * 24, -14 + i * 10))
		cuerno.rotation = _dir * PI / 2
		_volar(cuerno, _rival + Vector2(-_dir * 14, -14 + i * 10), 0.14, 0.0, true)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.14)
	_terremoto(0.3)
	_golpe_seco()
	_saltan("hoja", _rival, 6, 50.0, 60.0, 300.0)
	await _volver(0.3)


func _azote_osuno() -> void:
	# Un zarpazo por golpe (se anima en cada golpe).
	var lado: float = 1.0 if randf() < 0.5 else -1.0
	var zarpa: Sprite2D = _pieza("zarpa", _rival + Vector2(lado * 40, -20))
	zarpa.flip_h = lado > 0.0
	await _volar(zarpa, _rival + Vector2(-lado * 6, 6), 0.1)
	_sacudir(_objetivo, 0.15)
	zarpa.visible = false
	await _pasar_cuadros(_pieza("tajo_tierra", _rival), 0.12)


func _patada_aviar() -> void:
	await _ir(_usuario, Vector2(-_dir * 6, -16), 0.12)
	await _ir(_usuario, (_rival - _yo) * 0.55 + Vector2(0, -6), 0.1)
	_golpe_seco()
	_estallar("explosion_polvo", _rival + Vector2(0, -10))
	_saltan("pluma", _yo + (_rival - _yo) * 0.5, 4, 40.0, 40.0, 180.0)
	await _volver(0.3)


func _llave_polar() -> void:
	# Cada uno agarra como su cuerpo le deja: el oso abraza con las zarpas, el pliosaurio
	# muerde y gira como en el mar, el terópodo muerde el cuello y lo tumba de un tirón.
	match String(_usuario.especie.id):
		"deprax":
			await _llave_polar_pliosaurio()
		"glacitaurus":
			await _llave_polar_teropodo()
		_:
			await _llave_polar_zarpas()


func _llave_polar_pliosaurio() -> void:
	# Sale del agua, le cierra las fauces encima y lo hace girar (el giro de la muerte) hasta
	# estrellarlo contra el hielo.
	_estallar("explosion_agua", _pies(_usuario))
	_saltan("burbuja", _pies(_usuario), 8, 60.0, 160.0)
	await _ir(_usuario, (_rival - _yo) * 0.55 + Vector2(0, -6), 0.16)
	var fauces: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mandibula: Sprite2D = _pieza("mandibula", _rival + Vector2(-_dir * 6, lado * 38))
		mandibula.flip_v = lado > 0.0
		mandibula.modulate = Color(0.75, 0.85, 1.0)
		fauces.append(mandibula)
		_volar(mandibula, _rival + Vector2(-_dir * 6, lado * 9), 0.1)
	await _espera(0.12)
	_golpe_seco()
	for mandibula: Sprite2D in fauces:
		mandibula.visible = false
	_objetivo.pivot_offset = _objetivo.size / 2.0
	var giro: Tween = _tween()
	giro.tween_property(_objetivo, "rotation", _dir * TAU * 1.5, 0.45).set_trans(Tween.TRANS_SINE)
	_rafaga("burbuja", 8, 0.4, 0.03, 16.0, 30.0)
	await giro.finished
	_objetivo.rotation = _dir * PI
	_terremoto(0.3)
	_estallar("explosion_hielo", _pies(_objetivo))
	_estallar("explosion_agua", _pies(_objetivo) + Vector2(0, 6))
	_saltan("copo", _pies(_objetivo), 8, 60.0, 120.0)
	await _espera(0.15)
	var vuelta: Tween = _tween()
	vuelta.tween_property(_objetivo, "rotation", 0.0, 0.15)
	await vuelta.finished
	_objetivo.pivot_offset = Vector2.ZERO
	await _volver(0.25)


func _llave_polar_teropodo() -> void:
	# Le sujeta el cuello con la boca y las garras escarchadas, lo zarandea y lo tumba de lado
	# con todo el peso del cuerpo.
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.16)
	var garra: Sprite2D = _pieza("tajo_hielo", _rival + Vector2(-_dir * 8, 6))
	garra.flip_h = _dir < 0.0
	_pasar_cuadros(garra, 0.14)
	var fauces: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mandibula: Sprite2D = _pieza("mandibula", _rival + Vector2(0, -16 + lado * 30))
		mandibula.flip_v = lado > 0.0
		mandibula.modulate = Color(0.85, 0.95, 1.0)
		fauces.append(mandibula)
		_volar(mandibula, _rival + Vector2(0, -16 + lado * 8), 0.1)
	await _espera(0.12)
	_golpe_seco()
	for i: int in 4:
		var lado: float = 6.0 if i % 2 == 0 else -6.0
		_ir(_usuario, (_rival - _yo) * 0.5 + Vector2(lado, 0), 0.06)
		await _ir(_objetivo, Vector2(lado, -10), 0.06)
	for mandibula: Sprite2D in fauces:
		mandibula.visible = false
	_objetivo.pivot_offset = Vector2(_objetivo.size.x / 2.0, _objetivo.size.y - Y_SUELO)
	var tumbar: Tween = _tween()
	tumbar.tween_property(_objetivo, "rotation", _dir * 0.5, 0.12)
	_ir(_objetivo, Vector2(_dir * 10, 4), 0.12)
	await tumbar.finished
	_terremoto(0.3)
	_estallar("explosion_hielo", _pies(_objetivo))
	_saltan("copo", _pies(_objetivo), 8, 60.0, 120.0)
	await _espera(0.15)
	var levantar: Tween = _tween()
	levantar.tween_property(_objetivo, "rotation", 0.0, 0.12)
	_ir(_objetivo, Vector2.ZERO, 0.12)
	await levantar.finished
	_objetivo.pivot_offset = Vector2.ZERO
	await _volver(0.25)


func _llave_polar_zarpas() -> void:
	# El oso lo abraza con las zarpas y lo derriba en la nieve.
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.18)
	for lado: float in [-1.0, 1.0]:
		var brazo: Sprite2D = _pieza("zarpa", _rival + Vector2(lado * 50, 0))
		brazo.flip_h = lado > 0.0
		_volar(brazo, _rival + Vector2(lado * 34, 0), 0.12, 0.0, true)
	await _espera(0.14)
	await _ir(_objetivo, Vector2(0, -24), 0.14)
	await _ir(_objetivo, Vector2(0, 4), 0.08)
	_terremoto(0.3)
	_estallar("explosion_hielo", _pies(_objetivo))
	_saltan("copo", _pies(_objetivo), 8, 60.0, 120.0)
	await _ir(_objetivo, Vector2.ZERO, 0.1)
	await _volver(0.25)


func _cabezazo() -> void:
	await _ir(_usuario, Vector2(-_dir * 12, 0), 0.18)
	_polvareda(_usuario)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.12)
	_golpe_seco()
	_sacudir(_usuario, 0.25)
	await _espera(0.15)
	await _volver(0.3)


func _ataque_en_manada() -> void:
	# Un lobo de la manada por golpe (se anima en cada golpe).
	var lado: float = [-1.0, 1.0].pick_random()
	var tajo: Sprite2D = _pieza("tajo", _rival + Vector2(lado * 6, randf_range(-8, 8)))
	tajo.flip_h = lado > 0.0
	_embestir(0.3, 0.06, 0.12)
	_sacudir(_objetivo, 0.15)
	await _pasar_cuadros(tajo, 0.14)


func _puno_colosal() -> void:
	_embestir(0.3, 0.12, 0.25)
	var puno: Sprite2D = _pieza("puno_pelo", _yo + Vector2(_dir * 20, 0))
	puno.scale = Vector2(1.5, 1.5)
	await _volar(puno, _rival + Vector2(-_dir * 10, 0), 0.14)
	puno.visible = false
	_terremoto(0.3)
	_golpe_seco()
	await _espera(0.3)


func _golpes_de_pecho() -> void:
	# Se golpea el pecho, como los gorilas.
	for i: int in 6:
		var puno: Sprite2D = _pieza("puno_pelo", _yo + Vector2(_dir * 10 + (i % 2) * 8 - 4, -4))
		puno.flip_h = i % 2 == 0
		_fugaz(puno, 0.07)
		_sacudir(_usuario, 0.06)
		await _espera(0.11)
	await _espera(0.15)


func _gran_aplastamiento() -> void:
	# Salta y cae con los dos puños.
	await _ir(_usuario, (_rival - _yo) * 0.45 + Vector2(0, -70), 0.3)
	var punos: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var puno: Sprite2D = _pieza("puno_pelo", _rival + Vector2(lado * 12, -50))
		puno.scale = Vector2(1.4, 1.4)
		puno.flip_h = lado < 0.0
		_volar(puno, _rival + Vector2(lado * 10, -6), 0.1, 0.0, true)
		punos.append(puno)
	await _ir(_usuario, (_rival - _yo) * 0.7, 0.1)
	_terremoto(0.6)
	_estallar("explosion_polvo", _rival)
	_saltan("roca", _pies(_objetivo), 6, 60.0, 160.0, 360.0)
	_sacudir(_objetivo, 0.4)
	await _espera(0.3)
	await _volver(0.35)


# ------------------------------------------------------------------ hierro

func _cola_ferroza() -> void:
	await _barrer("barrido_hierro")
	await _estallar("explosion_hierro", _rival)


func _contraplaca() -> void:
	# Las placas devuelven el golpe.
	var placa: Sprite2D = _pieza("escudo", _yo + Vector2(_dir * 30, 0))
	await _parpadeo(placa, 2)
	_tenir(_usuario, HIERRO, 0.5)
	await _volar(placa, _rival, 0.18)
	placa.visible = false
	_sacudir(_objetivo, 0.35)
	await _estallar("explosion_hierro", _rival)


func _hachazo() -> void:
	_embestir(0.4, 0.14, 0.25)
	await _espera(0.12)
	var corte: Sprite2D = _pieza("tajo_hierro", _rival)
	corte.scale = Vector2(1.3, 1.3)
	_sacudir(_objetivo, 0.35)
	await _pasar_cuadros(corte, 0.2)
	await _espera(0.15)


func _garras_de_oro() -> void:
	_embestir(0.3, 0.12, 0.25)
	await _espera(0.1)
	_sacudir(_objetivo, 0.3)
	await _tajos("tajo_oro", 3, 12.0, 0.06)
	await _absorber()


func _cupula_de_hierro() -> void:
	_tenir(_usuario, HIERRO, 0.7)
	await _ir(_usuario, Vector2(-_dir * 12, 0), 0.18)
	_polvareda(_usuario)
	await _ir(_usuario, (_rival - _yo) * 0.6, 0.12)
	_terremoto(0.25)
	_sacudir(_objetivo, 0.3)
	_estallar("explosion_hierro", _rival)
	_sacudir(_usuario, 0.25)
	await _espera(0.15)
	await _volver(0.3)


func _blindaje() -> void:
	var escudo: Sprite2D = _pieza("escudo", _yo + Vector2(_dir * 30, 0))
	_tenir(_usuario, HIERRO, 0.8)
	await _parpadeo(escudo, 3)
	await _espera(0.15)
	escudo.visible = false


func _maza_de_hierro() -> void:
	# La maza de la cola cae sobre el rival.
	var maza: Sprite2D = _pieza("maza", _yo + Vector2(-_dir * 20, 0))
	await _volar(maza, _rival + Vector2(0, -50), 0.3, 30.0)
	await _volar(maza, _rival, 0.08)
	maza.visible = false
	_terremoto(0.4)
	_sacudir(_objetivo, 0.35)
	await _estallar("explosion_hierro", _rival)


func _constrictor_de_acero() -> void:
	var lazos: Array[Sprite2D] = []
	for i: int in 3:
		var lazo: Sprite2D = _pieza("lazo", _rival + Vector2(_dir * -40, 16 - i * 14))
		lazo.modulate = HIERRO
		_volar(lazo, _rival + Vector2(0, 16 - i * 14), 0.12)
		lazos.append(lazo)
		await _espera(0.13)
	for apreton: int in 2:
		for lazo: Sprite2D in lazos:
			lazo.scale.x = 0.8
		_sacudir(_objetivo, 0.1)
		_estallar("explosion_hierro", _rival + Vector2(randf_range(-14, 14), randf_range(-10, 10)))
		await _espera(0.14)
		for lazo: Sprite2D in lazos:
			lazo.scale.x = 1.0
		await _espera(0.08)
	for lazo: Sprite2D in lazos:
		lazo.visible = false


# ------------------------------------------------------------------ dragón

func _tornado_dragon() -> void:
	var tornado: Sprite2D = _pieza("remolino_dragon", _boca())
	_animada(tornado, 0.05)
	await _volar(tornado, _rival, 0.4)
	_sacudir(_objetivo, 0.4)
	_saltan("fuego_dragon", _rival, 8, 60.0)
	await _espera(0.35)
	tornado.visible = false


func _furia_abisal() -> void:
	var abismo: ColorRect = _velo(Color(0.08, 0.02, 0.18, 0.55))
	_tenir(_usuario, DRAGON, 0.8)
	_sacudir(_usuario, 0.3)
	await _espera(0.25)
	await _rafaga("fuego_dragon", 14, 0.24, 0.025, 12.0)
	_estallar("explosion_dragon", _rival)
	_sacudir(_objetivo, 0.35)
	await _espera(0.35)
	abismo.visible = false


func _grito_terrible() -> void:
	await _rugir("aro_dragon")
	await _espera(0.15)


func _ira_del_rey() -> void:
	# La ira del rey de los tiranos.
	var noche: ColorRect = _velo(Color(0.1, 0.0, 0.15, 0.6))
	_tenir(_usuario, DRAGON, 1.2)
	_terremoto(0.4)
	await _subir("fuego_dragon", _usuario, 10, 0.3)
	_embestir(0.4, 0.12, 0.3)
	await _espera(0.1)
	for lado: float in [-1.0, 1.0]:
		var corte: Sprite2D = _pieza("tajo_dragon", _rival)
		corte.flip_v = lado > 0.0
		_pasar_cuadros(corte, 0.2)
		await _espera(0.1)
	_terremoto(0.5)
	_estallar("explosion_dragon", _rival)
	_sacudir(_objetivo, 0.45)
	await _espera(0.45)
	noche.visible = false


# ------------------------------------------------------------------ rutas legendarias (2026-12-19)
# Los tiempos van con su sonido (generar_sonidos.py, ATAQUES_RUTAS). Los cambios de estadística los
# anima después el combate (etapa), como en todos los ataques.

func _mordida_toxica() -> void:
	# El varano muerde con la baba venenosa y salpica veneno.
	_tenir(_usuario, VENENO, 0.5)
	await _morder("mandibula")
	_estallar("explosion_veneno", _rival)
	_saltan("gota_veneno", _rival, 8, 40.0, 90.0)
	await _espera(0.4)


func _fauces_de_dragon() -> void:
	# Se oscurece todo, el varano se llena de fuego de dragón y la mordida estalla en veneno.
	var noche: ColorRect = _velo(Color(0.08, 0.02, 0.15, 0.45))
	_tenir(_usuario, DRAGON, 0.8)
	await _subir("fuego_dragon", _usuario, 8, 0.3)
	await _morder("mandibula", DRAGON)
	_terremoto(0.3)
	_estallar("explosion_dragon", _rival)
	_saltan("gota_veneno", _rival, 10, 50.0, 100.0)
	await _espera(0.45)
	noche.visible = false


func _descarga_de_plumas() -> void:
	# Eriza las plumas, se carga y las lanza; al llegar, suelta toda la estática.
	_tenir(_usuario, AMARILLO, 0.5)
	_sacudir(_usuario, 0.3)
	await _chispear(_usuario, 6)
	await _rafaga("pluma", 6, 0.25, 0.04, 12.0)
	_estallar("explosion_rayo", _rival)
	_sacudir(_objetivo, 0.3)
	await _chispear(_objetivo, 4)


func _guadanas_de_dragon() -> void:
	# Cruza sus garras de un metro como dos guadañas.
	var noche: ColorRect = _velo(Color(0.1, 0.0, 0.15, 0.5))
	_tenir(_usuario, DRAGON, 1.0)
	await _ir(_usuario, (_rival - _yo) * 0.42, 0.2)
	for lado: float in [-1.0, 1.0]:
		var corte: Sprite2D = _pieza("tajo_dragon", _rival)
		corte.flip_v = lado > 0.0
		corte.scale = Vector2(1.3, 1.3)
		_pasar_cuadros(corte, 0.2)
		await _espera(0.1)
	_terremoto(0.4)
	_estallar("explosion_dragon", _rival)
	_sacudir(_objetivo, 0.4)
	await _espera(0.3)
	noche.visible = false
	await _volver(0.3)


func _garras_de_tormenta() -> void:
	# Las garras se cargan, cortan tres veces y cae un rayo.
	_tenir(_usuario, AMARILLO, 0.6)
	await _chispear(_usuario, 4)
	await _ir(_usuario, (_rival - _yo) * 0.4, 0.12)
	await _tajos("tajo_rayo", 3, 14.0)
	await _relampago(_rival)
	await _volver(0.25)


func _embite_porcino() -> void:
	# Escarba, resopla fuego rojo y celeste por la nariz y embiste.
	_polvareda(_usuario)
	await _ir(_usuario, Vector2(-_dir * 6, 0), 0.12)
	for i: int in 4:
		var llama: Sprite2D = _pieza("fuego", _boca() + Vector2(_dir * 5 * i, 2))
		llama.modulate = CELESTE if i % 2 == 0 else Color.WHITE
		_apagar(llama, 0.35)
		await _espera(0.07)
	_tenir(_usuario, FUEGO, 0.5)
	for i: int in 4:
		var rastro: Sprite2D = _pieza("fuego", _yo + (_rival - _yo) * 0.14 * i + Vector2(0, 14))
		rastro.modulate = CELESTE if i == 0 else Color.WHITE
		_apagar(rastro, 0.45)
	await _ir(_usuario, (_rival - _yo) * 0.62, 0.15)
	_estallar("explosion", _rival)
	_saltan("fuego", _rival, 6, 40.0, -40.0)
	_sacudir(_objetivo, 0.35)
	await _volver(0.3)


func _escarbar() -> void:
	# Escarba tres veces, se come lo que encuentra y se cura.
	for i: int in 3:
		await _ir(_usuario, Vector2(_dir * 4, 4), 0.08)
		_saltan("gota_lodo", _pies(_usuario) + Vector2(_dir * 14, -2), 4, 30.0, 120.0)
		await _ir(_usuario, Vector2.ZERO, 0.08)
		await _espera(0.04)
	for i: int in 3:
		var raiz: Sprite2D = _pieza("hoja_otono", _pies(_usuario) + Vector2(_dir * (10 + i * 6), -4))
		_volar(raiz, _boca(), 0.25, 8.0, true)
		await _espera(0.1)
	await _espera(0.15)
	_tenir(_usuario, Color(1.15, 1.5, 0.9), 0.6)
	await _subir("brillo", _usuario, 10, 0.5)


func _mordida_del_infierno() -> void:
	# Embiste con la cabeza, muerde y le parte un hueso; luego se cura con lo que robó.
	_tenir(_usuario, FUEGO, 0.5)
	await _ir(_usuario, (_rival - _yo) * 0.45, 0.12)
	_golpe_seco()
	_terremoto(0.15)
	var dientes: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mandibula: Sprite2D = _pieza("mandibula_fuego", _rival + Vector2(0, lado * 50))
		mandibula.flip_v = lado > 0.0
		dientes.append(mandibula)
	var femur: Sprite2D = _pieza("femur", _rival)
	await _espera(0.12)
	_cerrar_boca(dientes, 16.0, 0.08)
	await _espera(0.08)
	_sacudir(_objetivo, 0.2)
	_terremoto(0.15)
	await _espera(0.16)
	# ¡Crac!
	femur.visible = false
	_cerrar_boca(dientes, 10.0, 0.05)
	for lado: float in [-1.0, 1.0]:
		var mitad: Sprite2D = _pieza("femur_roto", _rival)
		mitad.flip_h = lado > 0.0
		mitad.create_tween().tween_property(mitad, "rotation", lado * 2.4, 0.4)
		_volar(mitad, _rival + Vector2(lado * 52, 26), 0.4, 30.0, true)
	_saltan("hueso", _rival, 8, 85.0, 200.0, 500.0)
	_saltan("fuego", _rival, 6, 40.0, -40.0)
	_terremoto(0.35)
	await _espera(0.4)
	for mandibula: Sprite2D in dientes:
		mandibula.visible = false
	_volver(0.25)
	await _absorber()


func _emboscada() -> void:
	# Se agazapa, salta fuera de la vista y cae con todo su peso sobre el rival.
	await _ir(_usuario, Vector2(-_dir * 6, 6), 0.1)
	await _ir(_usuario, Vector2(-_dir * 10, -90), 0.22)
	await _ir(_usuario, (_rival - _yo) * 0.7, 0.12)
	_terremoto(0.35)
	_golpe_seco()
	_polvareda(_objetivo)
	await _tajos("tajo_dragon", 2, 12.0, 0.05)
	await _volver(0.3)


func _llave_de_garras() -> void:
	# Lo agarra con el pulgar, lo levanta y lo tumba.
	await _ir(_usuario, (_rival - _yo) * 0.5, 0.12)
	var zarpa: Sprite2D = _pieza("zarpa", _rival + Vector2(-_dir * 10, -6))
	zarpa.modulate = Color(2.4, 1.9, 1.1)   # la zarpa del oso, aclarada al ocre del león marsupial
	await _ir(_objetivo, Vector2(0, -12), 0.15)
	await _ir(_objetivo, Vector2(_dir * 4, 2), 0.08)
	zarpa.visible = false
	_golpe_seco()
	_terremoto(0.25)
	_polvareda(_objetivo)
	await _espera(0.2)
	_ir(_objetivo, Vector2.ZERO, 0.15)
	await _volver(0.25)


func _dentellada_draconica() -> void:
	# Concentra energía en los colmillos, muerde y una mandíbula de dragón rojiza envuelve al rival.
	var noche: ColorRect = _velo(Color(0.2, 0.02, 0.05, 0.5))
	_tenir(_usuario, ROJO, 0.7)
	await _subir("fuego_dragon", _usuario, 6, 0.25)
	await _morder("mandibula", MINERAL)
	var fauces: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var grande: Sprite2D = _pieza("mandibula", _rival + Vector2(0, lado * 56))
		grande.flip_v = lado > 0.0
		grande.scale = Vector2(2.0, 2.0)
		grande.modulate = Color(1.7, 0.5, 0.4, 0.85)
		_volar(grande, _rival + Vector2(0, lado * 14), 0.1)
		fauces.append(grande)
	await _espera(0.1)
	var estallido: Sprite2D = _pieza("explosion_dragon", _rival)
	estallido.modulate = Color(1.7, 0.6, 0.5)
	_pasar_cuadros(estallido, 0.3)
	_terremoto(0.4)
	_sacudir(_objetivo, 0.4)
	await _espera(0.35)
	for grande: Sprite2D in fauces:
		grande.visible = false
	noche.visible = false
	await _absorber()


func _alquitran() -> void:
	# Lanza bolas de alquitrán que lo dejan pegajoso y lento.
	for i: int in 4:
		var bola: Sprite2D = _pieza("lodo", _boca())
		bola.modulate = Color(0.3, 0.3, 0.35)
		_volar(bola, _rival + Vector2(randf_range(-10, 10), randf_range(-8, 10)), 0.35, 20.0, true)
		await _espera(0.08)
	await _espera(0.35)
	var mancha: Sprite2D = _pieza("explosion_lodo", _rival)
	mancha.modulate = Color(0.35, 0.33, 0.35)
	_pasar_cuadros(mancha, 0.3)
	_tenir(_objetivo, Color(0.45, 0.45, 0.5), 0.8)
	for i: int in 5:
		var gota: Sprite2D = _pieza("gota_lodo", _rival + Vector2(randf_range(-18, 18), randf_range(-6, 8)))
		gota.modulate = Color(0.3, 0.3, 0.35)
		_volar(gota, gota.position + Vector2(0, 22), 0.35, 0.0, true)
		await _espera(0.06)
	await _espera(0.3)


func _constriccion_de_corriente() -> void:
	# Se enrosca muy rápido, aprieta con las escamas cargadas y descarga.
	_tenir(_usuario, AMARILLO, 0.4)
	var lazos: Array[Sprite2D] = []
	for i: int in 3:
		var lazo: Sprite2D = _pieza("lazo", _rival + Vector2(_dir * -40, 16 - i * 14))
		lazo.modulate = AMARILLO
		_volar(lazo, _rival + Vector2(0, 16 - i * 14), 0.1)
		lazos.append(lazo)
		await _espera(0.08)
	await _espera(0.02)
	for lazo: Sprite2D in lazos:
		lazo.scale.x = 0.8
	_estallar("explosion_rayo", _rival)
	_sacudir(_objetivo, 0.3)
	await _chispear(_objetivo, 4)
	for lazo: Sprite2D in lazos:
		lazo.visible = false


func _aliento_ancestral() -> void:
	# El aliento de los dinos más antiguos: ondas ámbar que hacen temblar al rival.
	var antiguo: ColorRect = _velo(Color(0.25, 0.18, 0.08, 0.35))
	_tenir(_usuario, ANCESTRAL, 0.9)
	for i: int in 5:
		var onda: Sprite2D = _pieza("aro_dragon", _boca())
		onda.modulate = ANCESTRAL
		_volar(onda, _rival, 0.4)
		_pasar_cuadros(onda, 0.4)
		if i == 4:
			_sacudir(_objetivo, 0.4)
		await _espera(0.1)
	await _espera(0.4)
	_estallar("explosion_dragon", _rival)
	await _espera(0.3)
	antiguo.visible = false


func _despertar_ancestral() -> void:
	# Despierta la fuerza antigua: ondas ámbar a su alrededor y destellos que suben.
	var antiguo: ColorRect = _velo(Color(0.25, 0.18, 0.08, 0.35))
	_tenir(_usuario, ANCESTRAL, 1.1)
	for i: int in 3:
		var onda: Sprite2D = _pieza("aro_dragon", _yo)
		onda.modulate = ANCESTRAL
		_pasar_cuadros(onda, 0.35)
		await _espera(0.15)
	await _subir("brillo", _usuario, 10, 0.5)
	antiguo.visible = false


# ------------------------------------------------------------------ Dino-dots 2: movimientos comunes

## Piezas que caen del cielo sobre el rival.
func _llueven(nombre: String, cuantas: int, cada: float, ancho: float, segundos: float) -> void:
	for i: int in cuantas:
		var x: float = _rival.x + randf_range(-ancho, ancho)
		var pieza: Sprite2D = _pieza(nombre, Vector2(x, -12))
		pieza.frame = i % pieza.hframes
		_volar(pieza, Vector2(x + _dir * 8, _rival.y + randf_range(-12, 16)), segundos, 0.0, true)
		await _espera(cada)
	await _espera(segundos)


## Un rayo cae en el sitio, con un destello.
func _relampago(sitio: Vector2) -> void:
	var rayo: Sprite2D = _pieza("relampago", Vector2(sitio.x, sitio.y - 40))
	rayo.flip_h = randf() < 0.5
	_animada(rayo, 0.04)
	var destello: ColorRect = _velo(Color(1.0, 1.0, 0.8, 0.5))
	await _espera(0.08)
	destello.visible = false
	_sacudir(_objetivo, 0.3)
	_estallar("explosion_rayo", sitio)
	await _espera(0.22)
	rayo.visible = false


## Chispas que saltan sobre un dino.
func _chispear(sprite: SpriteDino, cuantas: int) -> void:
	var centro: Vector2 = _centro(sprite)
	for i: int in cuantas:
		var chispa: Sprite2D = _pieza("chispa", centro + Vector2(randf_range(-22, 22), randf_range(-18, 18)))
		chispa.frame = i % 2
		chispa.flip_v = randf() < 0.5
		_fugaz(chispa, 0.1)
		await _espera(0.05)
	await _espera(0.1)


## La pieza desaparece al cabo de `segundos`.
func _fugaz(pieza: Sprite2D, segundos: float) -> void:
	pieza.create_tween().tween_callback(pieza.hide).set_delay(segundos)


## Una estadística sube: el dino brilla del color de la estadística y le suben destellos de los pies.
func _sube(sprite: SpriteDino, color: Color, cuantas: int = 8) -> void:
	_tenir(sprite, color, 0.6 if cuantas <= 8 else 1.0)
	var brillo: Color = Color.WHITE.lerp(color, 0.5)
	for i: int in cuantas:
		var pieza: Sprite2D = _pieza("brillo", _pies(sprite) + Vector2(randf_range(-28, 28), 0))
		pieza.frame = i % pieza.hframes
		pieza.modulate = brillo
		_volar(pieza, pieza.position - Vector2(0, randf_range(34, 56)), 0.4, 0.0, true)
		await _espera(0.35 / 8.0)
	await _espera(0.2)


## Una estadística baja: el dino se oscurece y le caen destellos encima.
func _baja(sprite: SpriteDino, color: Color = Color.WHITE, cuantas: int = 6) -> void:
	_tenir(sprite, TINTE_BAJA.lerp(color.darkened(0.3), 0.3), 0.6 if cuantas <= 6 else 1.0)
	var caen: Color = Color(0.6, 0.6, 1.0).lerp(color, 0.35)
	var centro: Vector2 = _centro(sprite)
	for i: int in cuantas:
		var pieza: Sprite2D = _pieza("brillo", centro + Vector2(randf_range(-24, 24), -40))
		pieza.modulate = caen
		_volar(pieza, pieza.position + Vector2(0, 50), 0.35, 0.0, true)
		await _espera(0.05)
	await _espera(0.3)


func _aletear(veces: int) -> void:
	for i: int in veces:
		await _ir(_usuario, Vector2(0, -10), 0.08)
		await _ir(_usuario, Vector2(0, -2), 0.08)
	await _ir(_usuario, Vector2.ZERO, 0.06)


## Sube fuera de la vista y cae en picada sobre el rival.
func _en_picada() -> void:
	await _ir(_usuario, Vector2(-_dir * 10, -90), 0.22)
	await _ir(_usuario, (_rival - _yo) * 0.7, 0.1)


# ------------------------------------------------------------------ movimientos comunes

func _fondo() -> Control:
	return get_parent().get_node("Fondo")


## Tween que mueve a los dinos o el escenario: se corta al acabar la animación.
func _tween() -> Tween:
	var tween: Tween = create_tween()
	_tweens.append(tween)
	return tween


func _centro(sprite: SpriteDino) -> Vector2:
	var alto: float = sprite.especie.sprite_frente.get_height() if sprite.especie.sprite_frente != null else 60.0
	return (sprite.position + Vector2(sprite.size.x / 2.0, sprite.size.y - alto / 2.0)).round()


func _pies(sprite: SpriteDino) -> Vector2:
	return sprite.position + Vector2(sprite.size.x / 2.0, sprite.size.y - Y_SUELO)


func _boca() -> Vector2:
	return _yo + Vector2(_dir * 22.0, -12.0)


func _pieza(nombre: String, sitio: Vector2) -> Sprite2D:
	var pieza: Sprite2D = Sprite2D.new()
	pieza.texture = load(RUTA % nombre)
	pieza.hframes = CUADROS.get(nombre, 1)
	pieza.flip_h = _dir < 0.0
	pieza.position = sitio.round()
	add_child(pieza)
	return pieza


func _espera(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout


func _pasar_cuadros(pieza: Sprite2D, segundos: float) -> void:
	var tween: Tween = pieza.create_tween()
	for i: int in pieza.hframes:
		tween.tween_callback(pieza.set_frame.bind(i))
		tween.tween_interval(segundos / pieza.hframes)
	if pieza.texture.get_height() < 80:   # las columnas se quedan
		tween.tween_callback(pieza.hide)
	await tween.finished


## Repite sus cuadros hasta que termina la animación.
func _animada(pieza: Sprite2D, segundos: float) -> void:
	var tween: Tween = pieza.create_tween().set_loops()
	tween.tween_interval(segundos)
	tween.tween_callback(func() -> void: pieza.frame = (pieza.frame + 1) % pieza.hframes)


func _volar(pieza: Sprite2D, hasta: Vector2, segundos: float, altura: float = 0.0, se_esconde: bool = false) -> void:
	var desde: Vector2 = pieza.position
	var mover: Callable = func(t: float) -> void:
		pieza.position = (desde.lerp(hasta, t) - Vector2(0, sin(t * PI) * altura)).round()
	var tween: Tween = pieza.create_tween()
	tween.tween_method(mover, 0.0, 1.0, segundos)
	if se_esconde:
		tween.tween_callback(pieza.hide)
	await tween.finished


func _apagar(pieza: Sprite2D, segundos: float) -> void:
	var tween: Tween = pieza.create_tween()
	tween.tween_property(pieza, "modulate:a", 0.0, segundos)


func _parpadeo(pieza: Sprite2D, veces: int) -> void:
	var tween: Tween = pieza.create_tween()
	for i: int in veces:
		tween.tween_callback(pieza.hide)
		tween.tween_interval(0.06)
		tween.tween_callback(pieza.show)
		tween.tween_interval(0.08)
	await tween.finished


## Piezas una tras otra desde el usuario hasta el rival.
func _rafaga(nombre: String, cuantas: int, segundos: float, cada: float, ancho: float, altura: float = 0.0, giro: float = 0.0) -> void:
	for i: int in cuantas:
		var pieza: Sprite2D = _pieza(nombre, _boca())
		pieza.frame = i % pieza.hframes
		if giro != 0.0:
			pieza.create_tween().tween_property(pieza, "rotation", giro * _dir, segundos)
		_volar(pieza, _rival + Vector2(randf_range(-ancho, ancho), randf_range(-ancho, ancho)), segundos, altura, true)
		await _espera(cada)
	await _espera(segundos)


## Piezas que saltan en todas direcciones.
func _saltan(nombre: String, centro: Vector2, cuantas: int, velocidad: float, gravedad: float = 0.0, giro: float = 0.0) -> void:
	for i: int in cuantas:
		var pieza: Sprite2D = _pieza(nombre, centro)
		pieza.frame = i % pieza.hframes
		var impulso: Vector2 = Vector2.from_angle(i * TAU / cuantas + randf_range(-0.3, 0.3)) * velocidad * randf_range(0.7, 1.2)
		impulso.y -= gravedad * 0.25
		var mover: Callable = func(t: float) -> void:
			pieza.position = (centro + impulso * t + Vector2(0, gravedad * t * t / 2.0)).round()
			pieza.rotation_degrees = snappedf(giro * t, 45.0)
		var tween: Tween = pieza.create_tween()
		tween.tween_method(mover, 0.0, 0.5, 0.5)
		tween.tween_callback(pieza.hide)


func _subir(nombre: String, sprite: SpriteDino, cuantas: int, segundos: float) -> void:
	for i: int in cuantas:
		var pieza: Sprite2D = _pieza(nombre, _pies(sprite) + Vector2(randf_range(-28, 28), 0))
		pieza.frame = i % pieza.hframes
		_volar(pieza, pieza.position - Vector2(0, randf_range(34, 56)), 0.4, 0.0, true)
		await _espera(segundos / cuantas)
	await _espera(0.2)


func _estallar(nombre: String, sitio: Vector2) -> void:
	await _pasar_cuadros(_pieza(nombre, sitio), 0.3)


## Lleva al dino a `delta` píxeles de su sitio.
func _ir(sprite: SpriteDino, delta: Vector2, segundos: float) -> void:
	var tween: Tween = _tween()
	tween.tween_property(sprite, "position", (_sitios[sprite] + delta).round(), segundos)
	await tween.finished


func _volver(segundos: float) -> void:
	await _ir(_usuario, Vector2.ZERO, segundos)


## Avanza una parte del camino hacia el rival y vuelve.
func _embestir(parte: float, ida: float, vuelta: float) -> void:
	var tween: Tween = _tween()
	tween.tween_property(_usuario, "position", _sitios[_usuario] + (_rival - _yo) * parte, ida)
	tween.tween_property(_usuario, "position", _sitios[_usuario], vuelta)


func _sacudir(sprite: SpriteDino, segundos: float) -> void:
	var tween: Tween = _tween()
	for i: int in int(segundos / 0.04):
		tween.tween_callback(func() -> void: sprite.position.x = _sitios[sprite].x + (2.0 if i % 2 == 0 else -2.0))
		tween.tween_interval(0.04)
	tween.tween_callback(func() -> void: sprite.position.x = _sitios[sprite].x)


## Tiembla todo el escenario (hacia arriba: abajo lo tapa el texto).
func _terremoto(segundos: float) -> void:
	var fondo: Control = _fondo()
	var tween: Tween = _tween()
	for i: int in int(segundos / 0.05):
		tween.tween_property(fondo, "position:y", -3.0 if i % 2 == 0 else 0.0, 0.0)
		tween.tween_interval(0.05)
	tween.tween_property(fondo, "position:y", 0.0, 0.0)


func _tenir(sprite: SpriteDino, color: Color, segundos: float) -> void:
	var tween: Tween = _tween()
	tween.tween_property(sprite, "modulate", color, segundos * 0.4)
	tween.tween_property(sprite, "modulate", Color.WHITE, segundos * 0.6)


func _velo(color: Color) -> ColorRect:
	var velo: ColorRect = ColorRect.new()
	velo.color = color
	velo.size = ESCENARIO
	add_child(velo)
	_al_fondo(velo)
	return velo


## Detrás de los dinos, pegado al paisaje.
func _al_fondo(pieza: CanvasItem) -> void:
	pieza.reparent(_fondo(), false)
	_detras.append(pieza)


func _tajos(nombre: String, cuantos: int, separacion: float, cada: float = 0.06) -> void:
	for i: int in cuantos:
		_pasar_cuadros(_pieza(nombre, _rival + Vector2((i - (cuantos - 1) / 2.0) * separacion, 0)), 0.2)
		await _espera(cada)
	await _espera(0.2)


func _morder(nombre: String, color: Color = Color.WHITE) -> void:
	_embestir(0.35, 0.2, 0.3)
	var dientes: Array[Sprite2D] = []
	for lado: float in [-1.0, 1.0]:
		var mandibula: Sprite2D = _pieza(nombre, _rival + Vector2(0, lado * 40))
		mandibula.flip_v = lado > 0.0
		mandibula.modulate = color
		dientes.append(mandibula)
		_volar(mandibula, _rival + Vector2(0, lado * 30), 0.16)
	await _espera(0.18)
	for mandibula: Sprite2D in dientes:
		_volar(mandibula, _rival + Vector2(0, signf(mandibula.position.y - _rival.y) * 10), 0.06)
	await _espera(0.06)
	_sacudir(_objetivo, 0.25)
	await _espera(0.25)
	for mandibula: Sprite2D in dientes:
		mandibula.visible = false


func _barrer(nombre: String) -> void:
	await _ir(_usuario, Vector2(-_dir * 8, 0), 0.12)
	_embestir(0.3, 0.1, 0.25)
	await _espera(0.06)
	await _pasar_cuadros(_pieza(nombre, _rival + Vector2(-_dir * 8, 0)), 0.2)
	_sacudir(_objetivo, 0.25)
	await _espera(0.12)


func _golpe_seco() -> void:
	_sacudir(_objetivo, 0.3)
	_estallar("explosion_polvo", _rival + Vector2(-_dir * 8, 0))


func _polvareda(sprite: SpriteDino) -> void:
	for lado: float in [-1.0, 1.0]:
		var polvo: Sprite2D = _pieza("polvo", _pies(sprite) + Vector2(lado * 16, 0))
		_volar(polvo, polvo.position + Vector2(lado * 14, -2), 0.25)
		_pasar_cuadros(polvo, 0.25)


func _rugir(aro: String) -> void:
	Sonido.grito(_usuario.especie.id)
	_sacudir(_usuario, 0.6)
	for i: int in 4:
		var onda: Sprite2D = _pieza(aro, _boca())
		_volar(onda, _rival, 0.5)
		_pasar_cuadros(onda, 0.5)
		await _espera(0.13)
	await _espera(0.4)


## La vida robada vuelve al usuario.
func _absorber() -> void:
	for pieza: Node in get_children():
		pieza.queue_free()
	for i: int in 7:
		var gota: Sprite2D = _pieza("brillo", _rival + Vector2(randf_range(-16, 16), randf_range(-16, 16)))
		gota.frame = 1
		gota.modulate = Color("#7CF07C")
		_volar(gota, _yo, 0.32, 14.0, true)
		await _espera(0.04)
	await _espera(0.3)
