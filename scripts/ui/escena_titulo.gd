class_name EscenaTitulo
extends Control
## La escena viva de la pantalla de título (interfaz.md, 2): el chico y la chica en el risco, mirando el valle al amanecer.
## Encima del fondo del autor se mueven el cielo, los rayos del sol, las nubes, el humo de Tova, el río, los voladores,
## el vaho, la nieve y el logo colgado de sus cuerdas. La usa la pantalla de título y el final de la cinemática inicial,
## que termina exactamente en esta imagen.

const FONDO: Texture2D = preload("res://assets/sprites/ui/titulo_dd2.png")
const VOLTARDILLA: Texture2D = preload("res://assets/sprites/dinos/voltardilla.png")
const SOL: Vector2 = Vector2(178, 51)
const TOVA: Vector2 = Vector2(146, 60)
const RIO: Array[Vector2] = [Vector2(186, 89), Vector2(180, 91), Vector2(174, 93), Vector2(168, 95), Vector2(163, 97), Vector2(159, 99)]
## Las bocas del chico y de la chica (de espaldas: el vaho sale hacia el valle).
const BOCAS: Array[Vector2] = [Vector2(68, 49), Vector2(110, 53)]
## Dónde se sube el Voltardilla: el hombro derecho del chico.
const HOMBRO: Vector2 = Vector2(68, 61)
const DETRAS: Vector2 = Vector2(80, 140)
const ESCALA_VOLTARDILLA: float = 0.3
const NUBES: Array[Array] = [
	[30.0, 14.0, 1.4, ["...hhhh.....", ".hhHHHHhh...", "hHHHHHHHHhhh", "sssssssssss."]],
	[150.0, 26.0, 2.1, ["..hhh....", ".hHHHhh..", "hHHHHHHh.", "ssssssss."]],
	[215.0, 9.0, 1.1, [".hhh......", "hHHHHhh...", "HHHHHHHhh.", "sssssssss."]],
]
const COLORES_NUBE: Dictionary = {"h": Color("#fff7e6"), "H": Color("#ffffff"), "s": Color("#d8cdbb")}
const PTERO: Array = [["W.......W", ".WW...WW.", "..WWBWW..", "....B....", "....b...."],
	[".........", "WWW...WWW", "..WWBWW..", "....B....", "....b...."]]
const QUETZ: Array = [
	["WW.................WW", ".WWW.............WWW.", "..WWWW....B....WWWW..", "....WWWW.BBB.WWWW....", "......WWWBBBWWW......", ".........BBB.........", "..........B..........", "..........b.........."],
	[".....................", ".....................", "WWWWWW....B....WWWWWW", "..WWWWWW.BBB.WWWWWW..", "......WWWBBBWWW......", ".........BBB.........", "..........B..........", "..........b.........."]]
const HIERA: Array = [["W.....W", "WW...WW", ".WWBWW.", "..BBB..", "...B..."], ["...B...", "..WBW..", ".WWBWW.", ".W.B.W.", "...B..."]]
const COLORES_VOLADOR: Dictionary = {"W": Color("#3b3129"), "B": Color("#2c241e"), "b": Color("#2c241e")}
const MAMUT: Array = [["..TTTT..", ".TTTTTTT", "TTTTTTTT", "TTTTTTT.", "T.T..T.T"], ["..TTTT..", ".TTTTTTT", "TTTTTTTT", "TTTTTTT.", ".T.TT.T."]]
## Madera, hueso, cuerda y pergamino (guía de pixel art, paleta de la interfaz).
const BORDE: Color = Color("#2c1b10")
const MADERA: Color = Color("#7a4f2c")
const VENA: Color = Color("#5e3a1f")
const LUZ_MADERA: Color = Color("#9b6a3d")
const HUESO: Color = Color("#efe3c4")
const HUESO_SOMBRA: Color = Color("#b8a982")
const CUERDA: Color = Color("#c9a96b")
const CUERDA_SOMBRA: Color = Color("#7d6238")
const PERGAMINO: Color = Color("#efe2c2")
const PERGAMINO_SOMBRA: Color = Color("#cdb98f")
const TEXTO_PERGAMINO: Color = Color("#4a2f1a")
const DORADO: Color = Color("#f6d58a")
const LOGO: Rect2 = Rect2(80, 2, 154, 36)
## Segundos entre un volador y el siguiente, y sin tocar nada hasta que pasa la manada.
const CADA_VOLADOR: Vector2 = Vector2(10, 14)
const QUIETO_PARA_MANADA: float = 60.0
const SHADER: String = """
shader_type canvas_item;
uniform float color = 1.0;
uniform float luz = 1.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float gris = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	vec3 ceniza = mix(vec3(gris), vec3(gris * 0.92, gris * 0.95, gris * 1.05), 0.6);
	COLOR = vec4(mix(ceniza, c.rgb, color) * luz, c.a);
}
"""

## 0 = gris de ceniza; 1 = todo su color (la cinemática lo colorea poco a poco).
var color: float = 1.0:
	set(valor):
		color = valor
		_fondo.material.set_shader_parameter(&"color", valor)
## 0 = oscuro (dentro de la cueva); 1 = la luz del amanecer.
var luz: float = 1.0:
	set(valor):
		luz = valor
		_fondo.material.set_shader_parameter(&"luz", valor)
## Fuerza de los rayos del sol (la cinemática los abre en abanico).
var rayos: float = 1.0
var con_logo: bool = true
var con_pulsa: bool = true
## Los voladores pasan solos (la cinemática los lanza a su hora).
var voladores_solos: bool = true

var tiempo: float = 0.0
var _fondo: Sprite2D
var _voltardilla: DinoVivo
var _caida_logo: float = 0.0   # píxeles que le faltan al logo para llegar
var _vaiven_extra: float = 0.0
var _humo: Array[Vector3] = []   # x, y, vida
var _brillos: Array[Vector3] = []
var _nieve: Array[Vector4] = []   # x, y, velocidad, fase
var _volador: Dictionary = {}
var _turno_volador: int = 0
var _proximo_volador: float = 3.0
var _manada: float = -1.0
var _quieto: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	size = Vector2(240, 160)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.seed = 2026
	_fondo = Sprite2D.new()
	_fondo.texture = FONDO
	_fondo.centered = false
	var sombreado: Shader = Shader.new()
	sombreado.code = SHADER
	_fondo.material = ShaderMaterial.new()
	(_fondo.material as ShaderMaterial).shader = sombreado
	_fondo.show_behind_parent = true
	add_child(_fondo)
	_voltardilla = DinoVivo.new(VOLTARDILLA, HOMBRO, true)
	_voltardilla.scale = Vector2(-ESCALA_VOLTARDILLA, ESCALA_VOLTARDILLA)
	_voltardilla.respira = 2.0
	_voltardilla.cuello = 1.0
	add_child(_voltardilla)
	for i: int in 70:
		_nieve.append(Vector4(_rng.randf() * 240, _rng.randf() * 160, 6 + _rng.randf() * 10, _rng.randf() * 6))


## El Voltardilla espera escondido detrás de los dos (al principio de la cinemática).
func esconder_voltardilla() -> void:
	_voltardilla.position = DETRAS
	_voltardilla.visible = false


## Asoma por detrás y se sube de un salto al hombro del chico.
func subir_voltardilla() -> void:
	_voltardilla.visible = true
	_voltardilla.position = DETRAS + Vector2(0, 10)
	var tween: Tween = _voltardilla.create_tween()
	tween.tween_property(_voltardilla, "position", DETRAS, 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.4)
	var desde: Vector2 = DETRAS
	tween.tween_method(func(t: float) -> void:
		_voltardilla.position = desde.lerp(HOMBRO, t) - Vector2(0, sin(t * PI) * 22.0), 0.0, 1.0, 0.55)
	tween.tween_callback(func() -> void:
		Sonido.grito(&"voltardilla")
		_voltardilla.agacha = 2.0
		_voltardilla.create_tween().tween_property(_voltardilla, "agacha", 0.0, 0.25))


## El logo cae colgado de sus cuerdas y se balancea hasta quedarse quieto.
func caer_logo() -> void:
	con_logo = true
	_caida_logo = 60.0
	_vaiven_extra = 6.0
	var tween: Tween = create_tween()
	tween.tween_property(self, "_caida_logo", 0.0, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "_vaiven_extra", 0.0, 2.4)


## Lanza ya el siguiente volador (0 = bandada de Pterocatcher, 1 = Quetzalodon, 2 = Hieratorei).
func lanzar_volador(tipo: int = -1) -> void:
	if tipo < 0:
		tipo = _turno_volador % 3
		_turno_volador += 1
	_volador = {"tipo": tipo, "t0": tiempo}
	Sonido.suceso(&"chillido_lejano")


func _process(delta: float) -> void:
	tiempo += delta
	_quieto = 0.0 if Input.is_anything_pressed() else _quieto + delta
	if voladores_solos and _volador.is_empty() and tiempo > _proximo_volador:
		lanzar_volador()
		_proximo_volador = tiempo + _rng.randf_range(CADA_VOLADOR.x, CADA_VOLADOR.y)
	if _manada < 0.0 and _quieto > QUIETO_PARA_MANADA:
		_manada = tiempo
	if _rng.randf() < delta * 3.0:
		_humo.append(Vector3(TOVA.x + _rng.randf(), TOVA.y, 0.0))
	if _rng.randf() < delta * 9.0:
		var k: int = _rng.randi_range(0, RIO.size() - 2)
		var sitio: Vector2 = RIO[k].lerp(RIO[k + 1], _rng.randf())
		_brillos.append(Vector3(sitio.x, sitio.y, 0.0))
	for i: int in range(_humo.size() - 1, -1, -1):
		var h: Vector3 = _humo[i]
		h.z += delta
		h.y -= (3.0 + fmod(h.x * 7.0, 2.0)) * delta
		h.x += (1.2 + h.z * 0.6) * delta
		_humo[i] = h
		if h.z > 6.0:
			_humo.remove_at(i)
	for i: int in range(_brillos.size() - 1, -1, -1):
		var b: Vector3 = _brillos[i]
		b.z += delta
		b.x -= 4.0 * delta
		b.y += 1.5 * delta
		_brillos[i] = b
		if b.z > 0.7:
			_brillos.remove_at(i)
	for i: int in _nieve.size():
		var n: Vector4 = _nieve[i]
		n.y += n.z * delta
		n.x -= (5.0 + sin(tiempo + n.w) * 3.0) * delta
		if n.y > 160.0:
			n.y = -2.0
			n.x = _rng.randf() * 280.0
		if n.x < -2.0:
			n.x += 244.0
		_nieve[i] = n
	queue_redraw()


func _draw() -> void:
	# El cielo se calienta poco a poco (un amanecer de 2 minutos).
	var calor: float = minf(1.0, tiempo / 120.0)
	for y: int in 90:
		draw_rect(Rect2(0, y, 240, 1), Color(1.0, 0.67, 0.35, 0.10 * calor * (1.0 - y / 90.0) * luz))
	# Rayos de sol que laten.
	var latido: float = (0.07 + 0.06 * (0.5 + 0.5 * sin(tiempo * PI / 2.0))) * rayos * luz
	for k: int in 7:
		var angulo: float = -PI / 2.0 + (k - 3) * 0.32 + sin(tiempo * 0.2) * 0.02
		var puntos: PackedVector2Array = [SOL, SOL + Vector2.from_angle(angulo - 0.06) * 120.0, SOL + Vector2.from_angle(angulo + 0.06) * 120.0]
		draw_colored_polygon(puntos, Color(1.0, 0.93, 0.67, latido * (0.6 if k % 2 else 1.0)))
	for nube: Array in NUBES:
		var ancho: float = (nube[3][0] as String).length()
		var x: float = fposmod(nube[0] - tiempo * nube[2] + ancho + 2.0, 240.0 + ancho + 6.0) - ancho - 2.0
		_mapa(nube[3], Vector2(x, nube[1]), COLORES_NUBE, 0.9 * luz)
	for h: Vector3 in _humo:   # humo de Tova, al fondo entre las montañas
		var alfa: float = maxf(0.0, 0.55 - h.z * 0.09) * luz
		draw_rect(Rect2(roundf(h.x), roundf(h.y), 2 if h.z > 1.5 else 1, 1), Color("#8c8780", alfa))
	for b: Vector3 in _brillos:   # destellos del río
		draw_rect(Rect2(roundf(b.x), roundf(b.y), 1, 1), Color("#fffbe8", sin(b.z / 0.7 * PI) * luz * color))
	_dibujar_manada()
	_dibujar_volador()
	for i: int in BOCAS.size():   # vaho
		var ciclo: float = fmod(tiempo + i * 2.5, 5.0)
		if ciclo < 1.4:
			var r: float = ciclo / 1.4
			for k: int in 4:
				draw_rect(Rect2(roundf(BOCAS[i].x + r * 7.0 + k % 2), roundf(BOCAS[i].y - r * 3.0 + (1 if k > 1 else 0) - 1), 1, 1), Color(1, 1, 1, 0.55 * (1.0 - r)))
	for n: Vector4 in _nieve:
		var grande: bool = fmod(n.w * 10.0, 7.0) < 1.0
		draw_rect(Rect2(roundf(n.x), roundf(n.y), 2 if grande else 1, 2 if grande else 1), Color(1, 1, 1, 0.85))
	if con_logo:
		_dibujar_logo()
	if con_pulsa and int(tiempo) % 2 == 0:
		_dibujar_pulsa()


func _dibujar_volador() -> void:
	if _volador.is_empty():
		return
	var e: float = tiempo - float(_volador["t0"])
	var tipo: int = _volador["tipo"]
	var ala: int = int(e * (3.0 if tipo == 1 else 6.0)) % 2
	if tipo == 0:   # bandada en V, lejos
		var p: float = e / 9.0
		if p > 1.0:
			_volador = {}
			return
		var base: Vector2 = Vector2(250.0 - p * 290.0, 36.0 - sin(p * PI) * 14.0)
		for i: int in 3:
			var hueco: Vector2 = [Vector2.ZERO, Vector2(11, -5), Vector2(11, 6)][i]
			_mapa(PTERO[(ala + i) % 2], base + hueco + Vector2(i * 2, 0), COLORES_VOLADOR, 0.9)
	elif tipo == 1:   # Quetzalodon grande, pasa delante del sol
		var p: float = e / 11.0
		if p > 1.0:
			_volador = {}
			return
		var sitio: Vector2 = Vector2(255.0 - p * 300.0, 58.0 - sin(p * PI) * 26.0)
		_mapa(QUETZ[ala], sitio, COLORES_VOLADOR, 1.0)
		var d: float = (sitio + Vector2(10, 4)).distance_to(SOL)
		if d < 18.0:
			draw_rect(Rect2(0, 0, 240, 160), Color("#1a1208", 0.12 * (1.0 - d / 18.0)))
	else:   # Hieratorei: planea y cae en picada hacia el valle
		var p: float = e / 7.0
		if p > 1.0:
			_volador = {}
			return
		var sitio: Vector2
		var cuadro: int = ala
		if p < 0.45:
			var q: float = p / 0.45
			sitio = Vector2(245.0 - q * 70.0, 18.0 + q * 6.0)
		else:
			var q: float = (p - 0.45) / 0.55
			sitio = Vector2(175.0 - q * 25.0, 24.0 + q * q * 80.0)
			cuadro = 1
		if sitio.y < 100.0:
			_mapa(HIERA[cuadro], sitio, COLORES_VOLADOR, 1.0 if p < 0.45 else maxf(0.0, 1.0 - (p - 0.8) * 5.0))


## La manada de Mamuthus que cruza el valle si nadie toca nada durante un minuto.
func _dibujar_manada() -> void:
	if _manada < 0.0:
		return
	var e: float = tiempo - _manada
	var x0: float = 205.0 - e * 5.0
	if x0 < -60.0:
		_manada = -1.0
		_quieto = 0.0
		return
	for i: int in 4:
		var x: float = x0 + i * 11 + (i % 2) * 2
		var alfa: float = 0.0
		if x > 165.0 and x < 215.0:
			alfa = 0.75
		elif x > 145.0 and x <= 165.0:
			alfa = 0.75 * (x - 145.0) / 20.0
		elif x >= 215.0 and x < 225.0:
			alfa = 0.75 * (225.0 - x) / 10.0
		if alfa > 0.0:
			_mapa(MAMUT[int(e * 3.0 + i) % 2], Vector2(x, 104 + i % 2), {"T": Color("#4a3f30")}, alfa)


func _dibujar_logo() -> void:
	var vaiven: float = roundf(sin(tiempo * 1.1) * (1.4 + _vaiven_extra))
	var caja: Rect2 = Rect2(LOGO.position + Vector2(vaiven, -roundf(_caida_logo)), LOGO.size)
	for cx: float in [96.0, 218.0]:   # las dos cuerdas
		for y: int in int(caja.position.y) + 2:
			draw_rect(Rect2(cx + roundf(vaiven * y / (caja.position.y + 2.0)), y, 1, 1), CUERDA if y % 2 else CUERDA_SOMBRA)
	_tabla(caja)
	var fuente: Font = get_theme_default_font()
	var titulo: String = "DINO-DOTS 2"
	var ancho: float = fuente.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x * 2.0
	var arriba: Vector2 = caja.position + Vector2(roundf((caja.size.x - ancho) / 2.0), 1)
	draw_set_transform(arriba + Vector2(1, 1), 0.0, Vector2(2, 2))
	draw_string(fuente, Vector2(0, fuente.get_ascent(11)), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, BORDE)
	draw_set_transform(arriba, 0.0, Vector2(2, 2))
	draw_string(fuente, Vector2(0, fuente.get_ascent(11)), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, HUESO)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(caja.position + Vector2(8, 23), Vector2(caja.size.x - 16, 1)), VENA)
	var subtitulo: String = "LA EVOLUCIÓN INMINENTE"
	var ancho_sub: float = fuente.get_string_size(subtitulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var abajo: Vector2 = caja.position + Vector2(roundf((caja.size.x - ancho_sub) / 2.0), 24 + fuente.get_ascent(11))
	draw_string(fuente, abajo + Vector2(1, 1), subtitulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, BORDE)
	draw_string(fuente, abajo, subtitulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, DORADO)


func _dibujar_pulsa() -> void:
	var fuente: Font = get_theme_default_font()
	var texto: String = "PULSA ACEPTAR"
	var ancho: float = fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14.0
	var caja: Rect2 = Rect2(roundf(192.0 - ancho / 2.0), 144, ancho, 13)
	draw_rect(caja, PERGAMINO_SOMBRA)
	draw_rect(caja.grow(-1), PERGAMINO)
	draw_rect(Rect2(caja.position + Vector2(0, 12), Vector2(3, 1)), PERGAMINO_SOMBRA)
	draw_string(fuente, caja.position + Vector2(7, 1 + fuente.get_ascent(11)), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, TEXTO_PERGAMINO)


## Una tabla de madera con vetas y dos huesos cruzados en cada esquina.
func _tabla(caja: Rect2) -> void:
	draw_rect(caja, BORDE)
	draw_rect(caja.grow(-1), MADERA)
	draw_rect(Rect2(caja.position + Vector2(1, 1), Vector2(caja.size.x - 2, 1)), LUZ_MADERA)
	for k: int in 3:
		var vy: float = caja.position.y + 4 + roundf((caja.size.y - 8) * (k + 0.5) / 3.0)
		for i: int in range(int(caja.position.x) + 3, int(caja.end.x) - 3):
			if (i * 7 + k * 13) % 11 < 7:
				draw_rect(Rect2(i, vy + (1 if (i + k) % 9 < 2 else 0), 1, 1), VENA)
	for esquina: Vector2 in [caja.position - Vector2(2, 2), Vector2(caja.end.x - 5, caja.position.y - 2),
			Vector2(caja.position.x - 2, caja.end.y - 5), caja.end - Vector2(5, 5)]:
		for i: int in 7:
			draw_rect(Rect2(esquina + Vector2(i, i), Vector2.ONE), HUESO)
			draw_rect(Rect2(esquina + Vector2(6 - i, i), Vector2.ONE), HUESO)
		draw_rect(Rect2(esquina + Vector2(0, 6), Vector2.ONE), HUESO_SOMBRA)
		draw_rect(Rect2(esquina + Vector2(6, 6), Vector2.ONE), HUESO_SOMBRA)


## Dibuja un mapa de letras: cada letra es un color de `colores`; "." es vacío.
func _mapa(filas: Array, sitio: Vector2, colores: Dictionary, alfa: float) -> void:
	sitio = sitio.round()
	for j: int in filas.size():
		var fila: String = filas[j]
		for i: int in fila.length():
			if colores.has(fila[i]):
				draw_rect(Rect2(sitio + Vector2(i, j), Vector2.ONE), Color(colores[fila[i]], alfa))
