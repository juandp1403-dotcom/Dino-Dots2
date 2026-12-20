extends NivelDD2
## Mapa 4 · Campamento Colmillo Blanco (mundo.md 8; historia.md, escena 8). El campamento de la tribu del
## Hielo: tiendas de pieles alrededor de un lago helado, arcos de colmillo de mamut y una hoguera de piedras
## apagada desde que los Tizones se llevaron la leña. Nevra, la líder, no lucha mientras su gente tirita.
##
## El hilo: el jugador trae la Leña de la tribu (la dio Brasa en el Barranco) → la hoguera vuelve a arder →
## Nevra se va al círculo de hielo del lago → luchan sus 2 guerreros → lucha Nevra (líder 1) y da el
## Colmillo de hielo (trofeo de la tribu) → el guardián del glaciar deja pasar a la cueva del Paso del Glaciar.
## Aquí no hay salvajes ni Rufina ni Harry: la tribu tiene su propia hoguera.

const TEXTO_NINA_FRIO: String = "Sin hoguera, Nevra no lucha. Primero la tribu."
const TEXTO_NINA_FUEGO: String = "¡Ya no tirito! Mira cómo arde nuestra hoguera."
const TEXTO_GUARDIAN_ESPERA: String = "El Paso del Glaciar lleva al bosque. Solo dejo pasar a quien venció a Nevra."
const TEXTO_GUARDIAN_PASA: String = "El Paso del Glaciar lleva al bosque. Venciste a Nevra: pasa."
const TEXTO_SALIDA_BLOQUEADA: String = "El guardián del glaciar te cierra el paso con su lanza de colmillo."

const TEXTO_HOGUERA_FRIA: String = "La hoguera de la tribu está fría. Solo quedan cenizas."
const TEXTO_HOGUERA_ARDE: String = "El fuego crepita. Da gusto calentarse las manos."
const TEXTO_NEVRA_SIN_FUEGO: String = "Sin fuego no hay combate."
const TEXTO_ENTREGA: String = "Entregas la LEÑA DE LA TRIBU."
const TEXTOS_NEVRA_FUEGO: Array[String] = [
	"Los Tizones… Solo tenían frío, como todos.",
	"Gracias. Ahora sí: al círculo de hielo.",
]
const TEXTO_NEVRA_ESPERA: String = "Primero, mis guerreros. Así se lucha en Colmillo Blanco."
const TEXTO_NEVRA_LEYENDA: String = "Dicen que un oso enfrentó solo al hombre que rompió el mundo. Ni el hielo olvida eso."
## La piedrita roja del premio: una pista de los cristales de Sekita (historia.md, capítulo 5, escena 7).
const TEXTO_NEVRA_PIEDRA: String = "¿Ves la piedrita roja de la base? La tribu la guarda desde siempre. Nadie recuerda por qué… solo que no se pierde."
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste el COLMILLO DE HIELO, el trofeo de la tribu!"

## Los guerreros, antes de que vuelva el fuego.
const TEXTO_GUERRERO_FRIO: String = "La hoguera está fría. Nevra no luchará hasta que vuelva el fuego."
const TEXTO_GUERRERA_FRIO: String = "Los Tizones se llevaron la leña. Hasta los dinos tiritan."

## Entrenadores (mundo.md 8): [bandera, equipo, textos].
const GUERRERO: Array = [&"entrenador_colmillo_guerrero", [[&"criolophus", 7]], {
	"reto": "¡El fuego ha vuelto! Para llegar a Nevra, primero yo.",
	"vencido": "Tus dinos aguantan el frío. Bien.",
	"despues": "Nevra te espera en el círculo de hielo.",
	"gana": "El hielo no perdona. Vuelve cuando estés listo.",
}]
const GUERRERA: Array = [&"entrenador_colmillo_guerrera", [[&"mamuthus", 7], [&"voltardilla", 8]], {
	"reto": "Nadie pisa el círculo sin pasar por mí.",
	"ultimo": "¡Voltardilla! Que se oiga el trueno.",
	"vencido": "Ja… Nevra va a disfrutar este combate.",
	"despues": "Pisa con cuidado: el hielo del lago cruje, pero aguanta.",
	"gana": "Vuelve cuando el frío no te haga temblar.",
}]
## Nevra, líder 1 (Hielo): Mamuthus 7 y su as, Criolophus 9 (personajes.md).
const NEVRA: Array = [&"lider_nevra_vencida", [[&"mamuthus", 7], [&"criolophus", 9]], {
	"reto": "Aquí, sobre el hielo, no hay dónde esconderse. ¡Lucha!",
	"ultimo": "Criolophus… enséñale el frío de verdad.",
	"vencido": "Fuerte como el hielo… y sin romperte. Pasa.",
	"despues": "El glaciar te espera. Al otro lado está el bosque.",
	"gana": "Sin romperte, he dicho. Vuelve cuando el hielo no te asuste.",
}]
const NOMBRE_NEVRA: String = "Nevra"

const BANDERA_HOGUERA: StringName = &"colmillo_hoguera_encendida"
const BANDERA_TROFEO: StringName = &"trofeo_colmillo_hielo"

## El guardián cierra la boca de la cueva (en el generador, 22,4); vencida Nevra se aparta a un lado del
## camino, bajo el arco de colmillo, mirando a quien pasa.
const CASILLA_GUARDIAN_APARTADO: Vector2i = Vector2i(21, 5)

## Donde lucha Nevra: el centro del círculo de hielo del lago, mirando a quien llega por el oeste.
const CASILLA_CIRCULO: Vector2i = Vector2i(18, 11)

## El anillo de piedras de la hoguera en el dibujo del mapa: el pie, en píxeles del mapa.
const PIE_HOGUERA: Vector2 = Vector2(139.5, 196.0)
## Casillas que ocupa (las piedras): se revisa desde cualquiera de sus lados.
const CASILLAS_HOGUERA: Rect2i = Rect2i(7, 10, 4, 2)
const RUTA_FUEGO: String = "res://assets/sprites/mapas/objetos/colmillo_fuego_%d.png"
## Cuadros del fuego (hoguera_colmillo_dd2.py): 0 troncos, 1 chispa, 2 llama, 3 fuego grande.
const CUADROS_FUEGO: int = 4

@onready var nina: Npc = $Entidades/NinaDelHielo
@onready var nevra: Npc = $Entidades/Nevra
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera
@onready var guardian: Npc = $Entidades/Guardian

var atmosfera: AtmosferaNivel
## El fuego de la hoguera (null mientras está fría) y su luz.
var fuego: Sprite2D = null
var luz_fuego: Node2D = null
var _cuadros_fuego: Array[Texture2D] = []
var _tiempo_fuego: float = 0.0
## El fuego ya arde del todo (humo, brasas y llama que se mueve).
var _humo_activo: bool = false
var hoguera: Interactuable


func _ready() -> void:
	super()
	atmosfera = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.TUNDRA, Rect2(Vector2.ZERO, Vector2(480, 320)))
	for i: int in CUADROS_FUEGO:
		_cuadros_fuego.append(TexturaHD.cargar(RUTA_FUEGO % i))
	_crear_hoguera()
	nina.accion = func(_j: Node) -> void: await nina.decir(TEXTO_NINA_FUEGO if hoguera_encendida() else TEXTO_NINA_FRIO)
	guardian.accion = _hablar_guardian
	nevra.accion = _hablar_nevra
	guerrero.accion = _hablar_guerrero.bind(guerrero, GUERRERO, TEXTO_GUERRERO_FRIO)
	guerrera.accion = _hablar_guerrero.bind(guerrera, GUERRERA, TEXTO_GUERRERA_FRIO)
	if hoguera_encendida():
		_encender(false)
		nevra.colocar(CASILLA_CIRCULO, Vector2i.LEFT)
		_vigilar_guerreros()
	_abrir_glaciar()


func _escenario_combate() -> String:
	return "colmillo"


static func hoguera_encendida() -> bool:
	return EstadoJuego.bandera(BANDERA_HOGUERA)


static func nevra_vencida() -> bool:
	return EstadoJuego.bandera(NEVRA[0])


## True si el jugador ya venció a los dos guerreros de la tribu.
static func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


## La salida a la cueva solo se abre tras vencer a Nevra (el guardián la cierra hasta entonces).
func _abrir_glaciar() -> void:
	for nombre: String in ["SalidaGlaciar", "SalidaGlaciar2"]:
		var salida: Salida = get_node("Salidas/" + nombre) as Salida
		salida.activa = nevra_vencida()
		salida.mensaje_bloqueada = TEXTO_SALIDA_BLOQUEADA
	if nevra_vencida():
		guardian.colocar(CASILLA_GUARDIAN_APARTADO, Vector2i.RIGHT)


func _vigilar_guerreros() -> void:
	vigilar(guerrero, GUERRERO[0])
	vigilar(guerrera, GUERRERA[0])


func _hablar_guardian(_j: Node) -> void:
	await guardian.decir(TEXTO_GUARDIAN_PASA if nevra_vencida() else TEXTO_GUARDIAN_ESPERA)


func _hablar_guerrero(_j: Node, npc: Npc, datos: Array, texto_frio: String) -> void:
	if not hoguera_encendida():
		await npc.decir(texto_frio)
		return
	await luchar_entrenador(npc, datos[0], datos[1], datos[2])


## Nevra: sin fuego no lucha; con la leña en la mochila, la hoguera se enciende; después espera en el
## círculo de hielo a que el jugador venza a sus dos guerreros.
func _hablar_nevra(_j: Node) -> void:
	if await revancha_lider(nevra, NEVRA):
		return
	if not hoguera_encendida():
		if tiene_lena():
			await encender_hoguera()
		else:
			await nevra.decir(TEXTO_NEVRA_SIN_FUEGO)
		return
	if nevra_vencida():
		if not EstadoJuego.bandera(BANDERA_TROFEO):
			await dar_trofeo()   # ganó, pero la entrega se cortó (p. ej., se cerró el juego)
		else:
			await nevra.decir(NEVRA[2]["despues"])
		return
	if not guerreros_vencidos():
		await nevra.decir(TEXTO_NEVRA_ESPERA)
		return
	if await luchar_entrenador(nevra, NEVRA[0], NEVRA[1], NEVRA[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_NEVRA
		_abrir_glaciar()
		await dar_trofeo()


func tiene_lena() -> bool:
	return EstadoJuego.cantidad_objeto(Objetos.LENA_TRIBU) > 0


func dar_trofeo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await nevra.decir(TEXTO_NEVRA_LEYENDA)
	EstadoJuego.agregar_objeto(Objetos.COLMILLO_HIELO)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	await nevra.decir(TEXTO_NEVRA_PIEDRA)
	jugador.bloqueado = false


# ------------------------------------------------------------------ LA HOGUERA

## Las piedras de la hoguera se pueden revisar: fría, con la leña o ardiendo.
func _crear_hoguera() -> void:
	hoguera = Interactuable.new()
	hoguera.name = "Hoguera"
	hoguera.collision_layer = 8
	hoguera.collision_mask = 0
	var forma: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(CASILLAS_HOGUERA.size * Jugador.TAM_CASILLA) - Vector2(2, 2)
	forma.shape = rect
	hoguera.add_child(forma)
	hoguera.position = Vector2(CASILLAS_HOGUERA.position * Jugador.TAM_CASILLA) + rect.size / 2.0 + Vector2.ONE
	hoguera.accion = _revisar_hoguera
	add_child(hoguera)


func _revisar_hoguera(_j: Node) -> void:
	if hoguera_encendida():
		await Dialogo.decir(TEXTO_HOGUERA_ARDE)
	elif tiene_lena():
		await encender_hoguera()
	else:
		await Dialogo.decir(TEXTO_HOGUERA_FRIA)


## El jugador entrega la leña: los troncos caen en el anillo, salta la chispa y el fuego crece. Nevra da
## las gracias y se va al círculo de hielo; desde entonces sus guerreros vigilan.
func encender_hoguera() -> void:
	jugador.bloqueado = true
	await nevra.mostrar_emote(&"!", 0.6)
	await Dialogo.decir(TEXTO_ENTREGA)
	EstadoJuego.quitar_objeto(Objetos.LENA_TRIBU)
	EstadoJuego.poner_bandera(BANDERA_HOGUERA)
	await _encender(true)
	nevra.mirar(Vector2i.LEFT)
	await get_tree().create_timer(0.4).timeout
	await nevra.decir(TEXTOS_NEVRA_FUEGO)
	await _ir_al_circulo()
	_vigilar_guerreros()
	jugador.bloqueado = false


## Nevra camina hasta el centro del círculo de hielo. Si el jugador le habló desde el este (está en su
## camino), da un rodeo por la fila de abajo.
func ruta_al_circulo(desde: Vector2i, casilla_jugador: Vector2i) -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var rodeo: bool = casilla_jugador.y == desde.y and casilla_jugador.x > desde.x and casilla_jugador.x <= CASILLA_CIRCULO.x
	if rodeo:
		pasos.append(Vector2i.DOWN)
	for i: int in CASILLA_CIRCULO.x - desde.x:
		pasos.append(Vector2i.RIGHT)
	if rodeo:
		pasos.append(Vector2i.UP)
	return pasos


func _ir_al_circulo() -> void:
	await nevra.seguir_ruta(ruta_al_circulo(nevra.casilla, jugador.casilla))
	nevra.mirar(Vector2i.LEFT)


## Pone el fuego en el anillo de piedras. `animado`: los troncos caen, salta la chispa y la llama crece
## (al entregar la leña); si no, ya arde (al volver al mapa).
func _encender(animado: bool) -> void:
	fuego = Sprite2D.new()
	fuego.name = "Fuego"
	fuego.position = PIE_HOGUERA
	_poner_cuadro(3 if not animado else 0)
	$Entidades.add_child(fuego)
	luz_fuego = atmosfera.agregar_luz_fuego(PIE_HOGUERA - Vector2(0, 22), 54.0)
	if not animado:
		_humo_y_brasas()
		return
	luz_fuego.modulate.a = 0.0
	luz_fuego.scale = Vector2(0.3, 0.3)
	var foco: PointLight2D = luz_fuego.get_child(0) as PointLight2D
	var energia: float = foco.energy
	foco.energy = 0.0
	fuego.modulate.a = 0.0
	fuego.scale = Vector2(1.0, 0.6)
	var cae: Tween = create_tween().set_parallel()
	cae.tween_property(fuego, "modulate:a", 1.0, 0.35)
	cae.tween_property(fuego, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sonido.efecto(&"golpe")
	await cae.finished
	await get_tree().create_timer(0.5).timeout
	Sonido.efecto(&"ataque_chispazo")
	_chispas()
	var crece: Tween = create_tween()
	crece.tween_property(luz_fuego, "modulate:a", 0.6, 0.3)
	crece.parallel().tween_property(luz_fuego, "scale", Vector2(0.6, 0.6), 0.3)
	for cuadro: int in [1, 2, 3]:
		crece.tween_callback(_poner_cuadro.bind(cuadro))
		crece.tween_interval(0.42)
	crece.parallel().tween_property(luz_fuego, "modulate:a", 1.0, 0.8)
	crece.parallel().tween_property(luz_fuego, "scale", Vector2.ONE, 0.8)
	crece.parallel().tween_property(foco, "energy", energia, 0.8)
	await get_tree().create_timer(0.2).timeout
	Sonido.suceso(&"fuego", 3.0)
	await crece.finished
	_humo_y_brasas()
	await get_tree().create_timer(0.6).timeout


func _poner_cuadro(cuadro: int) -> void:
	var textura: Texture2D = _cuadros_fuego[cuadro]
	fuego.texture = textura
	fuego.set_meta(&"cuadro", cuadro)
	fuego.offset = Vector2(0, -textura.get_height() / 2.0)
	TexturaHD.filtrar(fuego)


## El fuego encendido vive: alterna la llama y el fuego grande a ritmo irregular, a veces del revés, y
## respira un poco hacia arriba desde el pie.
func _process(delta: float) -> void:
	super(delta)
	if fuego == null or not _humo_activo:
		return
	_tiempo_fuego -= delta
	if _tiempo_fuego > 0.0:
		return
	_tiempo_fuego = randf_range(0.11, 0.24)
	_poner_cuadro(3 if int(fuego.get_meta(&"cuadro", 3)) == 2 else 2)
	fuego.flip_h = randf() < 0.5
	fuego.scale = Vector2(randf_range(0.97, 1.03), randf_range(0.94, 1.06))



## Un hilo de humo claro (leña seca, no como la de los Tizones) y brasas que saltan.
func _humo_y_brasas() -> void:
	_humo_activo = true
	var humo: CPUParticles2D = _particulas(PIE_HOGUERA - Vector2(0, 52), 16, 4.0, Vector2(8, 13))
	humo.texture = EscenaViva.textura_humo()
	humo.emission_rect_extents = Vector2(4, 2)
	humo.spread = 12.0
	humo.gravity = Vector2(3.0, -1.5)
	humo.angle_min = 0.0
	humo.angle_max = 360.0
	humo.angular_velocity_min = -10.0
	humo.angular_velocity_max = 10.0
	humo.scale_amount_min = 0.3
	humo.scale_amount_max = 0.5
	var crece: Curve = Curve.new()
	crece.add_point(Vector2(0.0, 0.4))
	crece.add_point(Vector2(1.0, 1.5))
	humo.scale_amount_curve = crece
	var gris: Gradient = Gradient.new()
	gris.set_color(0, Color(0.85, 0.85, 0.9, 0.0))
	gris.add_point(0.15, Color(0.8, 0.8, 0.85, 0.35))
	gris.set_color(gris.get_point_count() - 1, Color(0.9, 0.92, 0.95, 0.0))
	humo.color_ramp = gris
	humo.z_index = 3

	var brasas: CPUParticles2D = _particulas(PIE_HOGUERA - Vector2(0, 26), 18, 1.4, Vector2(14, 30))
	brasas.emission_rect_extents = Vector2(10, 3)
	brasas.spread = 24.0
	brasas.gravity = Vector2(3, -5)
	brasas.scale_amount_min = 0.18
	brasas.scale_amount_max = 0.3
	brasas.color_ramp = _degradado(Color(1.8, 1.2, 0.5), Color(0.9, 0.25, 0.1, 0.0))
	brasas.z_index = 3
	var aditivo: CanvasItemMaterial = CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	brasas.material = aditivo


## El estallido de chispas al prender.
func _chispas() -> void:
	var chispas: CPUParticles2D = _particulas(PIE_HOGUERA - Vector2(0, 18), 26, 0.8, Vector2(20, 55))
	chispas.preprocess = 0.0
	chispas.one_shot = true
	chispas.explosiveness = 0.9
	chispas.emission_rect_extents = Vector2(6, 2)
	chispas.spread = 60.0
	chispas.gravity = Vector2(0, 40)
	chispas.scale_amount_min = 0.15
	chispas.scale_amount_max = 0.28
	chispas.color_ramp = _degradado(Color(2.0, 1.6, 0.7), Color(1.0, 0.4, 0.1, 0.0))
	chispas.z_index = 3
	var aditivo: CanvasItemMaterial = CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	chispas.material = aditivo
	get_tree().create_timer(1.5).timeout.connect(chispas.queue_free)


func _particulas(sitio: Vector2, cuantas: int, vida: float, velocidad: Vector2) -> CPUParticles2D:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.texture = EscenaViva.textura_punto()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.position = sitio
	p.amount = cuantas
	p.lifetime = vida
	p.preprocess = vida
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.direction = Vector2.UP
	p.initial_velocity_min = velocidad.x
	p.initial_velocity_max = velocidad.y
	add_child(p)
	return p


static func _degradado(desde: Color, hasta: Color) -> Gradient:
	var g: Gradient = Gradient.new()
	g.set_color(0, desde)
	g.set_color(1, hasta)
	return g
