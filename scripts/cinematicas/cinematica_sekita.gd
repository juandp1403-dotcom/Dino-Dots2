class_name CinematicaSekita
extends CanvasLayer
## Historia.md, capítulo 6, escenas 3-4: las cinemáticas del espejismo de Sekita, a pantalla completa sobre la Cima de
## las gemas (el fondo del combate final). `emerger`: los ocho premios lanzan sus hilos de luz a la piedra roja, la
## piedra retumba, una luz sale de ella y baja, y Sekita se forma desde los pies, transparente y temblando como el aire sobre la lava. `despedirse` (el jugador
## ganó): habla y se deshace en chispas línea a línea. `reirse` (el jugador perdió): se ríe a carcajadas y amenaza
## con volver. Se abre con `abrir` y se cierra con `cerrar`; el nivel sigue debajo.

const FONDO: String = "res://assets/sprites/ui/combate_cima.png"
const RETRATO: String = "res://assets/sprites/personajes/retratos/sekita.png"
const RIENDO: String = "res://assets/sprites/cinematica/sekita_riendo.png"
## La piedra roja en el fondo y los pies de Sekita (píxeles del juego, 240×160).
const PIEDRA: Vector2 = Vector2(120, 27)
const PIES: Vector2 = Vector2(120, 134)
const ROSA: Color = Color(1.0, 0.5, 0.62)
## Transparente, como el espejismo del mapa (pero algo más visible de cerca).
const ALFA: float = 0.82

## Revela (progreso 1) o deshace (0) la figura con ruido, desde los pies (`desde_arriba` = 0) o desde la cabeza (1),
## con un borde de luz; `brillo` la lleva hacia el blanco y `ondas` la hace temblar como el aire caliente.
const SHADER: String = """
shader_type canvas_item;
uniform float progreso : hint_range(0.0, 1.0) = 1.0;
uniform float desde_arriba = 0.0;
uniform float brillo = 0.0;
uniform float ondas = 0.0;
uniform vec4 borde : source_color = vec4(1.0, 0.5, 0.62, 1.0);
varying vec4 tinte;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x), mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() { tinte = COLOR; }

void fragment() {
	vec2 uv = UV;
	uv.x += sin(uv.y * 34.0 + TIME * 7.0) * ondas * 0.008;
	vec4 c = texture(TEXTURE, uv);
	float altura = mix(1.0 - UV.y, UV.y, desde_arriba);
	float v = altura * 0.75 + ruido(UV * vec2(14.0, 26.0)) * 0.25;
	float d = progreso * 1.08 - v;
	if (d < 0.0) {
		c.a = 0.0;
	} else if (d < 0.06) {
		c.rgb = mix(borde.rgb * 1.6, c.rgb, d / 0.06);
	}
	c.rgb = mix(c.rgb, vec3(1.0, 0.93, 0.96), brillo);
	COLOR = c * tinte;
}
"""

var raiz: Node2D
var fondo: Sprite2D
var figura: Sprite2D
var resplandor: Sprite2D
var chispas: CPUParticles2D
var _material: ShaderMaterial
var _risa: Tween
var _flota: Tween


## La cinemática sobre el nivel, todavía invisible; `emerger`, `despedirse` y `reirse` la muestran.
static func abrir(nivel: Node) -> CinematicaSekita:
	var cine: CinematicaSekita = CinematicaSekita.new()
	cine.name = "CinematicaSekita"
	nivel.add_child(cine)
	return cine


func _init() -> void:
	layer = 10
	raiz = Node2D.new()
	raiz.modulate.a = 0.0
	add_child(raiz)
	fondo = Sprite2D.new()
	fondo.texture = TexturaHD.cargar(FONDO)
	TexturaHD.filtrar(fondo)
	fondo.centered = false
	raiz.add_child(fondo)
	resplandor = Sprite2D.new()
	resplandor.texture = _degradado(64)
	resplandor.position = PIEDRA
	resplandor.modulate = Color(ROSA, 0.0)
	resplandor.material = _suma()
	raiz.add_child(resplandor)
	figura = Sprite2D.new()
	figura.texture = TexturaHD.cargar(RETRATO)
	TexturaHD.filtrar(figura)
	figura.centered = false
	_material = ShaderMaterial.new()
	_material.shader = Shader.new()
	_material.shader.code = SHADER
	figura.material = _material
	figura.modulate.a = ALFA
	_poner_figura()
	raiz.add_child(figura)
	chispas = CPUParticles2D.new()
	chispas.texture = _degradado(6)
	chispas.material = _suma()
	chispas.emitting = false
	chispas.amount = 48
	chispas.lifetime = 1.4
	chispas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	chispas.direction = Vector2.UP
	chispas.spread = 25.0
	chispas.gravity = Vector2(0, -18)
	chispas.initial_velocity_min = 8.0
	chispas.initial_velocity_max = 26.0
	chispas.scale_amount_min = 0.4
	chispas.scale_amount_max = 1.0
	var apaga: Gradient = Gradient.new()
	apaga.set_color(0, Color(1, 0.8, 0.88, 1))
	apaga.set_color(1, Color(1, 0.5, 0.7, 0))
	chispas.color_ramp = apaga
	raiz.add_child(chispas)


## La figura de pie en PIES, sea el retrato o la risa (miden distinto).
func _poner_figura() -> void:
	var tam: Vector2 = figura.texture.get_size()
	figura.position = PIES - Vector2(tam.x / 2.0, tam.y)
	if chispas != null:
		chispas.position = PIES - Vector2(0, tam.y / 2.0)
		chispas.emission_rect_extents = tam / 2.0 * Vector2(0.7, 0.9)


func _poner(parametro: StringName, valor: float) -> void:
	_material.set_shader_parameter(parametro, valor)


func _tween_parametro(tween: Tween, parametro: StringName, desde: float, hasta: float, segundos: float) -> MethodTweener:
	return tween.tween_method(func(x: float) -> void: _poner(parametro, x), desde, hasta, segundos)


func _mostrar(segundos: float = 0.6) -> void:
	var entra: Tween = create_tween()
	entra.tween_property(raiz, "modulate:a", 1.0, segundos)
	await entra.finished


## Sekita flota despacio y tiembla, como el aire sobre la lava.
func _flotar() -> void:
	_poner(&"ondas", 1.0)
	if _flota != null:
		_flota.kill()
	var y: float = figura.position.y
	_flota = figura.create_tween().set_loops()
	_flota.tween_property(figura, "position:y", y - 2.0, 1.1).set_trans(Tween.TRANS_SINE)
	_flota.tween_property(figura, "position:y", y, 1.1).set_trans(Tween.TRANS_SINE)


## Los ocho premios flotan en fila (como sobre la cabeza del jugador) y cada uno lanza su hilo de luz a la piedra
## roja; la piedra retumba, una luz baja de ella y Sekita se forma desde los pies.
func emerger(iconos: Array[Texture2D] = [], colores: Array[Color] = []) -> void:
	_poner(&"progreso", 0.0)
	_poner(&"desde_arriba", 0.0)
	_poner(&"brillo", 1.0)
	var premios: Array[Sprite2D] = _poner_premios(iconos)
	await _mostrar()
	# Los hilos de luz, uno por premio, hacia la piedra.
	Sonido.efecto(&"sekita_premios")
	var hilos: Array[Line2D] = []
	for i: int in premios.size():
		var color: Color = colores[i] if i < colores.size() else ROSA
		var brillo: Sprite2D = Sprite2D.new()
		brillo.texture = _degradado(24)
		brillo.material = _suma()
		brillo.modulate = Color(color, 0.0)
		premios[i].add_child(brillo)
		var hilo: Line2D = Line2D.new()
		hilo.width = 1.5
		hilo.default_color = Color(color, 0.9)
		hilo.material = _suma()
		hilo.points = PackedVector2Array([premios[i].position, premios[i].position])
		raiz.add_child(hilo)
		raiz.move_child(hilo, figura.get_index())
		hilos.append(hilo)
		var lanza: Tween = create_tween()
		lanza.tween_interval(i * 0.16)
		lanza.tween_property(brillo, "modulate:a", 1.0, 0.12)
		lanza.tween_method(func(t: float) -> void:
			hilo.points = PackedVector2Array([premios[i].position, premios[i].position.lerp(PIEDRA, t)]),
			0.0, 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		lanza.tween_property(brillo, "modulate:a", 0.45, 0.4)
	await get_tree().create_timer(premios.size() * 0.16 + 0.5).timeout
	# La piedra se llena de luz y la cima retumba.
	Sonido.efecto(&"sekita_retumbo")
	_temblar(2.2, 1.0)
	var late: Tween = create_tween()
	for i: int in 3:
		late.tween_property(resplandor, "modulate:a", 0.55 + i * 0.2, 0.4).set_trans(Tween.TRANS_SINE)
		late.parallel().tween_property(resplandor, "scale", Vector2.ONE * (0.8 + i * 0.3), 0.4)
		late.tween_property(resplandor, "modulate:a", 0.3 + i * 0.1, 0.3)
	for hilo: Line2D in hilos:
		var vibra: Tween = hilo.create_tween().set_loops(6)
		vibra.tween_property(hilo, "width", 2.5, 0.1)
		vibra.tween_property(hilo, "width", 1.2, 0.1)
	await late.finished
	# Una bola de luz sale de la piedra y baja hasta donde estará Sekita.
	var bola: Sprite2D = Sprite2D.new()
	bola.texture = _degradado(24)
	bola.material = _suma()
	bola.modulate = Color(1, 0.6, 0.7, 0.0)
	bola.position = PIEDRA
	bola.scale = Vector2.ONE * 0.4
	raiz.add_child(bola)
	var estela: CPUParticles2D = chispas.duplicate() as CPUParticles2D
	estela.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	estela.emission_sphere_radius = 3.0
	estela.amount = 30
	estela.lifetime = 0.7
	estela.local_coords = false
	bola.add_child(estela)
	estela.position = Vector2.ZERO
	estela.emitting = true
	var centro: Vector2 = PIES - Vector2(0, figura.texture.get_size().y * 0.55)
	var baja: Tween = create_tween()
	baja.tween_property(bola, "modulate:a", 1.0, 0.2)
	baja.parallel().tween_property(resplandor, "modulate:a", 1.0, 0.2)
	baja.tween_property(bola, "position", centro, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	baja.parallel().tween_property(bola, "scale", Vector2.ONE * 1.6, 0.9)
	baja.parallel().tween_property(resplandor, "modulate:a", 0.4, 0.9)
	for hilo: Line2D in hilos:
		baja.parallel().tween_property(hilo, "modulate:a", 0.35, 0.9)
	await baja.finished
	# Estalla: un fogonazo, y de la luz sale la figura, de los pies a la cabeza.
	Sonido.efecto(&"sekita_aparece")
	_temblar(0.5, 2.5)
	estela.emitting = false
	chispas.emitting = true
	var fogonazo: ColorRect = ColorRect.new()
	fogonazo.size = Vector2(240, 160)
	fogonazo.color = Color(1, 0.85, 0.9, 0.8)
	raiz.add_child(fogonazo)
	var forma: Tween = create_tween()
	forma.tween_property(fogonazo, "color:a", 0.0, 0.6)
	forma.parallel().tween_property(bola, "scale", Vector2.ONE * 4.0, 0.5)
	forma.parallel().tween_property(bola, "modulate:a", 0.0, 0.5)
	_tween_parametro(forma.parallel(), &"progreso", 0.0, 1.0, 1.8).set_trans(Tween.TRANS_SINE)
	_tween_parametro(forma.parallel(), &"brillo", 1.0, 0.0, 2.2).set_trans(Tween.TRANS_SINE)
	await forma.finished
	bola.queue_free()
	fogonazo.queue_free()
	chispas.emitting = false
	_flotar()
	await get_tree().create_timer(1.0).timeout


## Los premios en fila abajo, delante de todo, flotando cada uno a su ritmo.
func _poner_premios(iconos: Array[Texture2D]) -> Array[Sprite2D]:
	var premios: Array[Sprite2D] = []
	for i: int in iconos.size():
		var premio: Sprite2D = Sprite2D.new()
		premio.texture = iconos[i]
		TexturaHD.filtrar(premio)
		premio.position = Vector2(120 + (i - (iconos.size() - 1) / 2.0) * 17.0, 148)
		raiz.add_child(premio)
		premios.append(premio)
		var flota: Tween = premio.create_tween().set_loops()
		flota.tween_property(premio, "position:y", 146.0, 0.8 + i * 0.05).set_trans(Tween.TRANS_SINE)
		flota.tween_property(premio, "position:y", 149.0, 0.8 + i * 0.05).set_trans(Tween.TRANS_SINE)
	return premios


## Gana el jugador: Sekita dice sus últimas palabras y se va deshaciendo en chispas, de los pies a la cabeza.
func despedirse(sekita: Npc, textos: Array[String]) -> void:
	_poner(&"progreso", 1.0)
	_poner(&"desde_arriba", 1.0)
	_poner(&"brillo", 0.0)
	_flotar()
	resplandor.modulate.a = 0.35
	await _mostrar()
	chispas.amount = 20
	chispas.emitting = true
	for i: int in textos.size():
		await sekita.decir(textos[i])
		var se_va: Tween = create_tween()
		_tween_parametro(se_va, &"progreso", 1.0 - 0.75 * i / textos.size(), 1.0 - 0.75 * (i + 1) / textos.size(), 0.6)
	# Lo que queda se deshace del todo y sube en chispas.
	Sonido.efecto(&"sekita_se_va")
	chispas.amount = 60
	var final: Tween = create_tween()
	_tween_parametro(final, &"progreso", 0.25, 0.0, 2.2).set_trans(Tween.TRANS_SINE)
	_tween_parametro(final.parallel(), &"brillo", 0.0, 0.7, 2.2)
	final.parallel().tween_property(resplandor, "modulate:a", 0.0, 2.2)
	await final.finished
	chispas.emitting = false
	await get_tree().create_timer(1.2).timeout


## Pierde el jugador: Sekita estalla en carcajadas y avisa que quizá vuelva con el caos.
func reirse(sekita: Npc, textos: Array[String]) -> void:
	_poner(&"progreso", 1.0)
	_poner(&"brillo", 0.0)
	_flotar()
	await _mostrar()
	await get_tree().create_timer(0.4).timeout
	# Un destello rojo de la piedra y la pose de risa, con su carcajada.
	Sonido.efecto(&"sekita_risa")
	figura.texture = TexturaHD.cargar(RIENDO)
	_poner_figura()
	_flotar()
	var destello: Tween = create_tween()
	_tween_parametro(destello, &"brillo", 0.9, 0.0, 0.5)
	destello.parallel().tween_property(resplandor, "modulate", Color(1, 0.3, 0.35, 1), 0.2)
	destello.tween_property(resplandor, "modulate:a", 0.5, 0.6)
	_risa = figura.create_tween().set_loops()
	_risa.tween_property(figura, "scale", Vector2(1.03, 0.97), 0.11)
	_risa.tween_property(figura, "scale", Vector2.ONE, 0.11)
	_temblar(1.2, 2.0)
	for texto: String in textos:
		await sekita.decir(texto)
	await get_tree().create_timer(0.6).timeout


## La pantalla tiembla un momento (el retumbo, el estallido, la carcajada).
func _temblar(segundos: float, fuerza: float) -> void:
	var sacude: Tween = create_tween()
	var veces: int = int(segundos / 0.05)
	for i: int in veces:
		sacude.tween_property(raiz, "position", Vector2(randf_range(-fuerza, fuerza), randf_range(-fuerza, fuerza) / 2.0), 0.05)
	sacude.tween_property(raiz, "position", Vector2.ZERO, 0.05)


## Se funde con el nivel y desaparece.
func cerrar() -> void:
	var sale: Tween = create_tween()
	sale.tween_property(raiz, "modulate:a", 0.0, 0.6)
	await sale.finished
	if _risa != null:
		_risa.kill()
	if _flota != null:
		_flota.kill()
	queue_free()


static func _degradado(lado: int) -> GradientTexture2D:
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color.WHITE)
	degradado.set_color(1, Color(1, 1, 1, 0))
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = lado
	textura.height = lado
	return textura


static func _suma() -> CanvasItemMaterial:
	var mezcla: CanvasItemMaterial = CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return mezcla
