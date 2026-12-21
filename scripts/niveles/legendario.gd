class_name Legendario
extends Node2D
## Un legendario en su santuario (mundo.md 5): se ve en el mapa, grande, respirando despacio. Al hablarle ruge
## y lucha como salvaje a nivel 30 (se puede huir y lanzar redes). Atrapado, no vuelve (bandera
## `legendario_<id>_atrapado`). Si se debilita, se va y vuelve a aparecer la próxima vez que se entra al mapa: así
## no se pierde para siempre. Si el jugador huye, se queda donde está.

const NIVEL: int = 30
const RUTA_DINO: String = "res://assets/sprites/dinos/%s.png"
const TEXTO_RUGE: String = "¡%s ruge!"
const TEXTO_SE_VA: String = "%s se aleja, herido… Volverá a su sitio cuando vuelvas."
const TEXTO_ATRAPADO: String = "El santuario queda en silencio."
## En el mapa cada uno hace lo suyo (dibujo de Gemini, legendarios_mapa_dd2.py): Lavasuchus
## sumergido en la lava como un cocodrilo, Silvatherium y Yutyrano dormidos, Gigantopitlán sentado. Al despertar,
## la pose deja paso al dino de combate (Lavasuchus salta fuera de la lava).
const RUTA_POSE: String = "res://assets/sprites/mapas/legendarios/%s.png"
## "efecto": partículas de lo que hace; "boca": dónde sale el vaho (fracción de la pose, desde arriba a la izquierda
## del dibujo sin voltear); "salta": sale de la lava de un salto; "respira": cuánto se estira al respirar.
const POSES: Dictionary[StringName, Dictionary] = {
	&"lavasuchus": {"efecto": "burbujas", "salta": true, "respira": 0.012},
	&"silvatherium": {"efecto": "hojas", "respira": 0.035},
	&"yutyrano": {"efecto": "vaho", "boca": Vector2(0.06, 0.72), "respira": 0.03},
	&"gigantopitlan": {"respira": 0.018},
}
const SEGUNDOS_RESPIRO: float = 1.6

var especie: StringName
## Lo que se ve (o se cuenta) antes de que despierte.
var presentacion: Array = []
var cuerpo: Sprite2D
## La pose del mapa (dormido, sentado, sumergido); null si no hay dibujo: entonces se ve `cuerpo`.
var pose: Sprite2D
var _datos_pose: Dictionary = {}
var _toques: Array[Interactuable] = []


## Los cuatro de los santuarios.
const IDS: Array[StringName] = [&"lavasuchus", &"silvatherium", &"gigantopitlan", &"yutyrano"]


## Postgame (el autor): el rival quiere ver cada legendario una vez, en combate.
static func bandera_rival_vio(id: StringName) -> StringName:
	return StringName("rival_vio_%s" % id)


## Los legendarios que el rival todavía no ha visto: en el equipo (`en_equipo`) o en la Dinorecorder.
static func sin_ver_por_el_rival(en_equipo: bool) -> Array[StringName]:
	var lista: Array[StringName] = []
	for id: StringName in IDS:
		if EstadoJuego.bandera(bandera_rival_vio(id)):
			continue
		var lo_tiene: bool = EstadoJuego.equipo.any(func(d: DinoInstancia) -> bool: return d.especie.id == id) \
				if en_equipo else EstadoJuego.dino_capturado(id)
		if lo_tiene:
			lista.append(id)
	return lista


## Si el rival ya vio algún legendario (la primera vez lo pide en Velecium; las demás, en Pueblo Espejismo).
static func alguno_visto_por_el_rival() -> bool:
	return IDS.any(func(id: StringName) -> bool: return EstadoJuego.bandera(bandera_rival_vio(id)))


static func bandera_de(id: StringName) -> StringName:
	return StringName("legendario_%s_atrapado" % id)


## Pone a `id` con los pies en `pie` (píxeles del mapa) y se le habla desde las `casillas` que ocupa (deben ser
## muro en el mapa). No pone nada si ya se atrapó.
static func poner(nivel: NivelDD2, id: StringName, pie: Vector2, casillas: Array[Vector2i], mirar_derecha: bool = false,
		textos: Array = []) -> Legendario:
	if EstadoJuego.bandera(bandera_de(id)):
		return null
	var legendario: Legendario = Legendario.new()
	legendario.name = "Legendario"
	legendario.especie = id
	legendario.presentacion = textos
	legendario.position = pie
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = TexturaHD.cargar(RUTA_DINO % id)
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2.0, -sprite.texture.get_height())
	sprite.flip_h = mirar_derecha
	TexturaHD.filtrar(sprite)
	legendario.cuerpo = sprite
	legendario.add_child(sprite)
	if ResourceLoader.exists(RUTA_POSE % id):
		legendario._poner_pose(TexturaHD.cargar(RUTA_POSE % id), mirar_derecha)
	nivel.get_node("Entidades").add_child(legendario)
	for casilla: Vector2i in casillas:
		var toque: Interactuable = nivel._interactuable_en(casilla, "Legendario_%d_%d" % [casilla.x, casilla.y])
		toque.accion = func(_j: Node) -> void: await legendario.despertar(nivel)
		legendario._toques.append(toque)
	legendario._respirar()
	return legendario


func _poner_pose(textura: Texture2D, voltear: bool) -> void:
	_datos_pose = POSES.get(especie, {})
	pose = Sprite2D.new()
	pose.name = "Pose"
	pose.texture = textura
	pose.centered = false
	pose.offset = Vector2(-textura.get_width() / 2.0, -textura.get_height())
	pose.flip_h = voltear
	TexturaHD.filtrar(pose)
	add_child(pose)
	cuerpo.visible = false
	match String(_datos_pose.get("efecto", "")):
		"burbujas":
			_burbujas()
		"hojas":
			_hojas()


## Respira despacio: el cuerpo (o la pose) se estira un poco hacia arriba desde los pies.
func _respirar() -> void:
	var quien: Sprite2D = pose if pose != null else cuerpo
	var cuanto: float = _datos_pose.get("respira", 0.025)
	var respira: Tween = create_tween().set_loops()
	respira.tween_property(quien, "scale", Vector2(1.0 + cuanto * 0.3, 1.0 + cuanto), SEGUNDOS_RESPIRO).set_trans(Tween.TRANS_SINE)
	if _datos_pose.get("efecto", "") == "vaho":
		respira.tween_callback(_vaho)
	respira.tween_property(quien, "scale", Vector2.ONE, SEGUNDOS_RESPIRO).set_trans(Tween.TRANS_SINE)


## Partículas pequeñas, de píxeles, alrededor de la pose.
func _particulas(nombre: String, color: Color, cantidad: int, vida: float, zona: Vector2, centro: Vector2) -> CPUParticles2D:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.name = nombre
	p.amount = cantidad
	p.lifetime = vida
	p.position = centro
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = zona
	p.color = color
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	add_child(p)
	return p


## Lavasuchus: burbujas que suben y revientan en la lava, alrededor del lomo.
func _burbujas() -> void:
	var tam: Vector2 = pose.texture.get_size()
	var p: CPUParticles2D = _particulas("Burbujas", Color("#FFC24A"), 10, 1.1, Vector2(tam.x * 0.42, 3), Vector2(0, -tam.y * 0.3))
	p.direction = Vector2.UP
	p.spread = 15.0
	p.gravity = Vector2(0, 8)
	p.initial_velocity_min = 6.0
	p.initial_velocity_max = 12.0


## Silvatherium: hojas que caen despacio de las plantas del lomo, mecidas.
func _hojas() -> void:
	var tam: Vector2 = pose.texture.get_size()
	var p: CPUParticles2D = _particulas("Hojas", Color("#7FB24A"), 6, 3.0, Vector2(tam.x * 0.3, 2), Vector2(0, -tam.y * 0.8))
	p.direction = Vector2.DOWN
	p.spread = 30.0
	p.gravity = Vector2(4, 6)
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0


## Yutyrano: al soltar el aire, se congela delante de la boca (una nubecita blanca).
func _vaho() -> void:
	if pose == null or not pose.visible:
		return
	var tam: Vector2 = pose.texture.get_size()
	var boca: Vector2 = _datos_pose.get("boca", Vector2(0.1, 0.5))
	var x: float = (boca.x - 0.5) * tam.x * (-1.0 if pose.flip_h else 1.0)
	var p: CPUParticles2D = _particulas("Vaho", Color(0.92, 0.97, 1.0, 0.85), 8, 1.2, Vector2(2, 2), Vector2(x, -tam.y * (1.0 - boca.y)))
	p.one_shot = true
	p.explosiveness = 0.6
	p.direction = Vector2(-1.0 if not pose.flip_h else 1.0, -0.4)
	p.spread = 25.0
	p.gravity = Vector2(0, -4)
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 10.0
	p.scale_amount_max = 3.0
	p.emitting = true
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)


## Deja la pose del mapa y se ve el dino de combate: de un salto fuera de la lava o levantándose.
func _levantarse() -> void:
	if pose == null or not pose.visible:
		return
	for hijo: Node in get_children():
		if hijo is CPUParticles2D:
			hijo.queue_free()
	cuerpo.visible = true
	cuerpo.modulate.a = 0.0
	var t: Tween = create_tween().set_parallel()
	t.tween_property(pose, "modulate:a", 0.0, 0.2)
	if _datos_pose.get("salta", false):
		var salpica: CPUParticles2D = _particulas("Salpica", Color("#FF8A2A"), 24, 0.7, Vector2(pose.texture.get_width() * 0.35, 2), Vector2.ZERO)
		salpica.one_shot = true
		salpica.explosiveness = 0.9
		salpica.direction = Vector2.UP
		salpica.spread = 50.0
		salpica.gravity = Vector2(0, 120)
		salpica.initial_velocity_min = 30.0
		salpica.initial_velocity_max = 60.0
		salpica.emitting = true
		cuerpo.position.y = 12.0
		t.tween_property(cuerpo, "modulate:a", 1.0, 0.1)
		var arco: Tween = create_tween()
		arco.tween_property(cuerpo, "position:y", -22.0, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		arco.tween_property(cuerpo, "position:y", 0.0, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await arco.finished
	else:
		cuerpo.scale = Vector2(1.0, 0.85)
		t.tween_property(cuerpo, "modulate:a", 1.0, 0.3)
		t.tween_property(cuerpo, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await t.finished
	pose.visible = false


func despertar(nivel: NivelDD2) -> void:
	var jugador: Jugador = nivel.jugador
	jugador.bloqueado = true
	if not presentacion.is_empty():
		await Dialogo.decir(presentacion)
	var nombre: String = Catalogo.obtener_especie(especie).nombre.to_upper()
	await _levantarse()
	Sonido.grito(especie)
	var sacude: Tween = create_tween()
	for i: int in 8:
		sacude.tween_property(cuerpo, "position:x", 2.0 if i % 2 == 0 else -2.0, 0.05)
	sacude.tween_property(cuerpo, "position:x", 0.0, 0.05)
	await jugador.sorprenderse()
	await Dialogo.decir(TEXTO_RUGE % nombre)
	var resultado: int = await nivel.combate_salvaje(EstadoJuego.crear_dino(especie, NIVEL))
	match resultado:
		MotorCombate.Resultado.CAPTURA:
			EstadoJuego.poner_bandera(bandera_de(especie))
			await _irse()
			await Dialogo.decir(TEXTO_ATRAPADO)
		MotorCombate.Resultado.VICTORIA:
			await _irse()
			await Dialogo.decir(TEXTO_SE_VA % nombre)
	if resultado != MotorCombate.Resultado.DERROTA:
		jugador.bloqueado = false


func _irse() -> void:
	for toque: Interactuable in _toques:
		toque.queue_free()
	_toques.clear()
	var funde: Tween = create_tween()
	funde.tween_property(self, "modulate:a", 0.0, 0.6)
	await funde.finished
	visible = false
