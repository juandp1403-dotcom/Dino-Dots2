extends NivelDD2
## La tienda del profesor Farmsworth en Velecium (historia.md, escenas 2, 3 y 4). El profesor da la
## Dinorecorder y uno de los tres iniciales, que están en las redes de la mesa. Después llega el rival,
## se queda con el inicial débil contra el del jugador y luchan (combate tutorial). Al final el profesor
## da 3 Pociones y el rival se va.

const ESCENA_ELEGIR_INICIAL: PackedScene = preload("res://scenes/ui/elegir_inicial.tscn")
## En el orden de la historia: "T-Rey, Mozza y Trice".
const INICIALES: Array[StringName] = [&"t_rey", &"mozza", &"trice"]
## El rival se queda con el inicial débil contra el del jugador (historia.md, escena 3).
const INICIAL_RIVAL: Dictionary[StringName, StringName] = {&"t_rey": &"trice", &"mozza": &"t_rey", &"trice": &"mozza"}

const TEXTOS_INTRO: Array[String] = [
	"Ey, ¿qué pasa? ¿Todo bien? ¿Todo correcto?",
	"Aaah, con que eres %s. Un gusto.",
	"Se nota que eres nuevo en el pueblo…",
]
## La historia dice qué explica el profesor, pero no lo escribe: textos del juego (GDD 15.1).
const TEXTOS_DINOS: Array[String] = [
	"Los dinos volvieron a la tierra después del gran invierno. Cada uno es de un tipo: Fuego, Agua, Planta, Hielo…",
	"Un tipo vence a otro: el Agua apaga el Fuego, el Fuego quema la Planta y la Planta bebe el Agua.",
	"Toma, esta es tu Dinorecorder.",
]
const TEXTO_RECIBE_DINORECORDER: String = "¡Recibiste la DINORECORDER!"
const TEXTOS_DINORECORDER: Array[String] = [
	"Cada dino que veas se dibuja solo en una hoja, a lápiz, como si lo hubieras dibujado tú.",
	"Para tener todos sus datos tendrás que capturarlo.",
	"En la mesa hay tres redes, cada una con un dino dentro. Escoge solo uno.",
]
const TEXTO_SE_UNE: String = "¡%s se une a ti!"
const TEXTOS_RIVAL_LLEGA: Array[String] = [
	"¡Ey, ey, ey! Hasta ahora llego, pero bueeeeeno.",
	"¿Qué queda?",
	"Uy, este me gusta.",
]
const TEXTO_RIVAL_ELIGE: String = "%s se quedó con %s."
const TEXTO_RIVAL_RETA: String = "Bien, %s. Ya tenemos un dino. ¿Lo probamos?"
const TEXTOS_TUTORIAL: Array[String] = [
	"Este es tu primer combate.",
	"LUCHAR: tu dino usa uno de sus ataques. Cada ataque tiene PA: las veces que lo puedes usar.",
	"DINOS: cambias de dino, pero gastas el turno.",
	"MOCHILA: tus objetos. Una Poción cura 20 PS.",
]
const TEXTO_REINTENTO: String = "¡Otra vez! Esta vez no me ganas."
const TEXTOS_DESPUES: Array[String] = [
	"Muchachos, muchachos, cálmense.",
	"Estos dinos son poderosos, no un juego.",
	"Aprovéchenlos y disfruten del nuevo mundo.",
]
const TEXTO_RECIBE_POCIONES: String = "¡Recibiste 3 POCIONES!"
const TEXTOS_DESPEDIDA: Array[String] = [
	"Recuerden: no los dejen debilitar.",
	"Suerte, chicos…",
]
const TEXTOS_RIVAL_SE_VA: Array[String] = [
	"Bueno, a comerme el mundo. Adiós, %s.",
	"Nos veremos después del primer líder.",
]
const TEXTO_FARMSWORTH_LUEGO: String = "Cuida bien de tu dino y apunta todo en tu Dinorecorder, %s."
const POCIONES_DEL_PROFESOR: int = 3

## Después de dar el inicial, el profesor mira la Dinorecorder y la evalúa. El total de especies
## se parte en 5 tramos; cada tramo tiene su comentario (el último, uno más si está completa).
const TEXTO_EVALUA: String = "A ver esa Dinorecorder, %s… Llevas %d de %d dinos."
const TEXTOS_TRAMOS: Array[String] = [
	"Apenas empiezas. Sal a la hierba alta: cada dino que veas se dibuja solo.",
	"Vas bien. Fíjate en los mapas: cada zona esconde dinos que no salen en otras.",
	"¡La mitad del camino! Prueba en el agua y de noche… y no olvides los corrales.",
	"Esto ya es trabajo de investigador. Pocos han visto tantos dinos juntos.",
	"Increíble. Te faltan solo los más difíciles: busca en los santuarios y los lugares sagrados.",
]
## Postgame (el autor): si en la Dinorecorder hay un legendario que el rival no ha visto, el profesor grita tan fuerte
## que el rival llega corriendo y pide verlo (una vez por legendario).
const TEXTOS_GRITO: Array[String] = [
	"…",
	"¡¿QUÉEE?! ¡¡¿UN LEGENDARIO?!! ¡¡¡%s!!!",
	"¡Está en tu Dinorecorder, con todos sus datos! ¡Nunca pensé que vería uno con mis propios ojos!",
]
const TEXTOS_RIVAL_OYE_GRITO: Array[String] = [
	"¡Ey, ey, ey! ¿Qué fue ese grito? ¡Se oyó hasta Pueblo Espejismo!",
	"¿Un legendario? ¿TÚ tienes uno?",
	"¡Tráelo a Velecium! Quiero verlo con mis propios ojos. ¡Te espero afuera!",
]
const RUTA_RIVAL_GRITO: Array[Vector2i] = [Vector2i.UP, Vector2i.UP]
const RUTA_RIVAL_GRITO_SALIDA: Array[Vector2i] = [Vector2i.DOWN, Vector2i.DOWN]
const TEXTO_COMPLETA: String = "…¿Todos? ¿De verdad? ¡Has completado la Dinorecorder! Gracias, de corazón."

## Tras perder en las dunas, el tipo raro vuelve a Velecium y se queda junto al profesor.
## Enseña los ataques que aprende el dino elegido o su línea evolutiva.
const BANDERA_TIPO_RARO_DUNAS: StringName = &"entrenador_oasis_tipo_raro"
const CASILLA_TIPO_RARO: Vector2i = Vector2i(11, 4)
const TEXTO_TUTOR: String = "Así como conocí dinos, aprendí ataques. ¿A qué dino tuyo le enseño a moverse?"
const TEXTO_TUTOR_ELEGIR: String = "¿Qué dino aprende?"
const TEXTO_TUTOR_NADA: String = "Ese ya sabe todo lo que le puedo enseñar."
const TEXTO_TUTOR_OLVIDAR: String = "Bueno, ¿qué movimiento olvidamos?"
const TEXTO_TUTOR_ADIOS: String = "Cuando quieras. Yo de aquí no me muevo."

## Por dónde entra el rival (la puerta) y dónde se pone a hablar.
const ENTRADA_RIVAL: Vector2i = Vector2i(7, 9)
const RUTA_RIVAL: Array[Vector2i] = [Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.RIGHT, Vector2i.RIGHT]
const RUTA_RIVAL_SALIDA: Array[Vector2i] = [Vector2i.LEFT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN]

## Las tres redes de la mesa, cerradas con su inicial dentro (en el orden de INICIALES): el fondo HD trae la
## mesa vacía (mapas_hd_dd2.py) y aquí se ponen encima, cada una con el brillo de su tipo y algo que se mueve.
const RED_MESA: String = "res://assets/sprites/ui/redes/red.png"
const POSICIONES_REDES: Array[Vector2] = [Vector2(110, 67), Vector2(124, 67), Vector2(138, 67)]
const ANCHO_RED_MESA: float = 14.0

## Para las pruebas: los resultados del combate con el rival, en orden.
var resultados_rival: Array[int] = []
## Inicial → su red de la mesa.
var redes_mesa: Dictionary[StringName, Node2D] = {}

@onready var farmsworth: Npc = $Entidades/Farmsworth
@onready var rival: Npc = $Entidades/Rival
@onready var tipo_raro: Npc = $Entidades/TipoRaro


func _ready() -> void:
	super()
	Sonido.ambiente(&"")
	farmsworth.accion = _hablar_farmsworth
	if tipo_raro_en_tienda():
		tipo_raro.colocar(CASILLA_TIPO_RARO, Vector2i.DOWN)
		tipo_raro.accion = _hablar_tipo_raro
	else:
		tipo_raro.visible = false
		tipo_raro.process_mode = Node.PROCESS_MODE_DISABLED
	rival.visible = false
	rival.process_mode = Node.PROCESS_MODE_DISABLED
	_poner_redes_mesa()


func _poner_redes_mesa() -> void:
	var textura: Texture2D = TexturaHD.cargar(RED_MESA)
	if textura == null:
		return
	var propio: StringName = _inicial_del_jugador()
	var del_rival: StringName = INICIAL_RIVAL.get(propio, &"")
	var fondo: Node = get_node_or_null("Fondo")
	for i: int in INICIALES.size():
		var id: StringName = INICIALES[i]
		var red: Node2D = _red_mesa(id, textura, i)
		red.position = POSICIONES_REDES[i]
		add_child(red)
		if fondo != null:
			move_child(red, fondo.get_index() + 1)
		redes_mesa[id] = red
		red.visible = not (id == propio or (id == del_rival and EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO)))


## El inicial que se llevó el jugador ("" si aún no ha escogido).
func _inicial_del_jugador() -> StringName:
	if not EstadoJuego.bandera(EstadoJuego.BANDERA_BOLSA_ABIERTA):
		return &""
	var mejor: StringName = &""
	for id: StringName in INICIALES:
		var orden: int = EstadoJuego.dinos_capturados.find(id)
		if orden >= 0 and (mejor == &"" or orden < EstadoJuego.dinos_capturados.find(mejor)):
			mejor = id
	return mejor


## Una red cerrada sobre la mesa: un halo del color del tipo de su dino que late y la red que "respira" y a
## ratos da un tirón, como si el dino se moviera dentro.
func _red_mesa(id: StringName, textura: Texture2D, orden: int) -> Node2D:
	var especie: DinoEspecie = Catalogo.obtener_especie(id)
	var color: Color = CartaDino.color_de_tipo(especie.tipo if especie != null else "Normal")
	var raiz: Node2D = Node2D.new()
	raiz.name = "Red_%s" % id
	var halo: Sprite2D = Sprite2D.new()
	var degradado: GradientTexture2D = GradientTexture2D.new()
	degradado.fill = GradientTexture2D.FILL_RADIAL
	degradado.fill_from = Vector2(0.5, 0.5)
	degradado.fill_to = Vector2(0.5, 0.0)
	degradado.width = 64
	degradado.height = 32
	degradado.gradient = Gradient.new()
	degradado.gradient.set_color(0, Color(color, 0.85))
	degradado.gradient.set_color(1, Color(color, 0.0))
	halo.texture = degradado
	halo.scale = Vector2(0.42, 0.5)
	halo.position = Vector2(0, -2)
	raiz.add_child(halo)
	var red: Sprite2D = Sprite2D.new()
	red.texture = textura
	red.modulate = Color.WHITE.lerp(color, 0.22)
	TexturaHD.filtrar(red)
	var escala: float = ANCHO_RED_MESA / textura.get_size().x
	red.scale = Vector2(escala, escala)
	red.offset = Vector2(0, -textura.get_size().y / 2.0)  # apoyada por abajo: respira desde la mesa
	red.position = Vector2(0, 5)
	raiz.add_child(red)
	var latido: Tween = raiz.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	latido.tween_interval(0.35 * orden + 0.01)
	latido.tween_property(halo, "modulate:a", 0.45, 0.9)
	latido.tween_property(halo, "modulate:a", 1.0, 0.9)
	var respira: Tween = raiz.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	respira.tween_interval(0.5 * orden + 0.2)
	respira.tween_property(red, "scale", Vector2(escala * 0.97, escala * 1.05), 0.8)
	respira.tween_property(red, "scale", Vector2(escala, escala), 0.8)
	respira.tween_interval(1.2 + 0.7 * orden)
	respira.tween_property(red, "rotation", 0.12, 0.07)
	respira.tween_property(red, "rotation", -0.1, 0.09)
	respira.tween_property(red, "rotation", 0.0, 0.08)
	return raiz


## La red de la mesa se queda vacía: se encoge y se va (cuando alguien se lleva su inicial).
func _vaciar_red(id: StringName) -> void:
	var red: Node2D = redes_mesa.get(id)
	if red == null or not red.visible:
		return
	var tween: Tween = red.create_tween().set_parallel()
	tween.tween_property(red, "scale", Vector2(0.4, 0.4), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(red, "modulate:a", 0.0, 0.25)
	await tween.finished
	red.visible = false
	red.scale = Vector2.ONE
	red.modulate.a = 1.0


func _hablar_farmsworth(_jugador: Node) -> void:
	if EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO):
		await farmsworth.decir(textos_evaluacion())
		if EstadoJuego.traje_espejismo():
			await _grito_legendario()
		return
	if not EstadoJuego.bandera(EstadoJuego.BANDERA_BOLSA_ABIERTA):
		await _dar_inicial()
	await _llega_el_rival()


## La evaluación de la Dinorecorder: lo que lleva el jugador y el comentario de su tramo (de 5).
static func textos_evaluacion() -> Array[String]:
	var total: int = Catalogo.ids_especies().size()
	var llevas: int = EstadoJuego.dinos_capturados.size()
	var tramo: int = clampi(llevas * TEXTOS_TRAMOS.size() / maxi(total, 1), 0, TEXTOS_TRAMOS.size() - 1)
	var textos: Array[String] = [TEXTO_EVALUA % [EstadoJuego.nombre_visible(), llevas, total], TEXTOS_TRAMOS[tramo]]
	if llevas >= total:
		textos.append(TEXTO_COMPLETA)
	return textos


func _grito_legendario() -> void:
	var nuevos: Array[StringName] = Legendario.sin_ver_por_el_rival(false).filter(
			func(id: StringName) -> bool: return not EstadoJuego.bandera(StringName("farmsworth_grito_%s" % id)))
	if nuevos.is_empty():
		return
	jugador.bloqueado = true
	for id: StringName in nuevos:
		EstadoJuego.poner_bandera(StringName("farmsworth_grito_%s" % id))
	var grito: Array[String] = TEXTOS_GRITO.duplicate()
	grito[1] = grito[1] % Catalogo.obtener_especie(nuevos[0]).nombre.to_upper()
	await farmsworth.decir(grito[0])
	await farmsworth.mostrar_emote(&"!", 0.6)
	var tiembla: Tween = create_tween()
	for i: int in 8:
		tiembla.tween_property(self, "position", Vector2(2.0 if i % 2 == 0 else -2.0, 0), 0.04)
	tiembla.tween_property(self, "position", Vector2.ZERO, 0.04)
	await farmsworth.decir(grito.slice(1))
	_vestir_rival()
	rival.colocar(ENTRADA_RIVAL, Vector2i.UP)
	rival.visible = true
	rival.process_mode = Node.PROCESS_MODE_INHERIT
	await rival.seguir_ruta(RUTA_RIVAL_GRITO, true)
	await rival.mostrar_emote(&"!", 0.6)
	await rival.decir(TEXTOS_RIVAL_OYE_GRITO)
	await rival.seguir_ruta(RUTA_RIVAL_GRITO_SALIDA, true)
	rival.visible = false
	rival.process_mode = Node.PROCESS_MODE_DISABLED
	jugador.bloqueado = false


## Está junto al profesor desde que el jugador le ganó en las dunas (en el postgame, después de su aviso en el
## pueblo: velecium.gd).
static func tipo_raro_en_tienda() -> bool:
	if not EstadoJuego.bandera(BANDERA_TIPO_RARO_DUNAS):
		return false
	return not EstadoJuego.traje_espejismo() or EstadoJuego.bandera(EstadoJuego.BANDERA_TIPO_RARO_POSTGAME)


func _hablar_tipo_raro(_jugador: Node) -> void:
	await tipo_raro.decir(TEXTO_TUTOR)
	var indice: int = await DonCambalache.elegir_dino_del_equipo(self, TEXTO_TUTOR_ELEGIR)
	if indice < 0:
		await tipo_raro.decir(TEXTO_TUTOR_ADIOS)
		return
	var dino: DinoInstancia = EstadoJuego.equipo[indice]
	var ataques: Array[Movimiento] = PantallaTutor.ataques_de_linea(dino)
	if ataques.is_empty():
		await tipo_raro.decir(TEXTO_TUTOR_NADA)
		return
	var elegido: int = await PantallaTutor.elegir_ataque(dino, ataques)
	if elegido < 0:
		await tipo_raro.decir(TEXTO_TUTOR_ADIOS)
		return
	await ensenar(tipo_raro, dino, ataques[elegido])


## Enseña `mov` al dino: si tiene hueco lo aprende; si no, el jugador elige cuál olvida.
static func ensenar(npc: Npc, dino: DinoInstancia, mov: Movimiento) -> bool:
	var nombre: String = dino.nombre_mayusculas()
	var ataque: String = mov.nombre.to_upper()
	if dino.aprender(mov):
		Sonido.efecto(&"subir_nivel")
		await Dialogo.decir("¡%s aprendió %s!" % [nombre, ataque])
		return true
	await npc.decir(TEXTO_TUTOR_OLVIDAR)
	var olvidar: int = await PantallaAprender.elegir(dino, mov)
	if olvidar < 0:
		await npc.decir(TEXTO_TUTOR_ADIOS)
		return false
	var olvidado: String = dino.ataques[olvidar].nombre.to_upper()
	dino.reemplazar_ataque(olvidar, mov)
	Sonido.efecto(&"subir_nivel")
	await Dialogo.decir(["1, 2 y… ¡listo!", "%s olvidó %s." % [nombre, olvidado], "Y… ¡%s aprendió %s!" % [nombre, ataque]])
	return true


## Escena 2: la Dinorecorder y el inicial.
func _dar_inicial() -> void:
	var intro: Array[String] = TEXTOS_INTRO.duplicate()
	intro[1] = intro[1] % EstadoJuego.nombre_visible()
	await farmsworth.decir(intro)
	await farmsworth.decir(TEXTOS_DINOS)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_DINORECORDER)
	await farmsworth.decir(TEXTOS_DINORECORDER)
	var pantalla: ElegirInicial = ESCENA_ELEGIR_INICIAL.instantiate()
	add_child(pantalla)
	var id: StringName = await pantalla.elegir(INICIALES)
	EstadoJuego.dar_dino_inicial(id)
	_vaciar_red(id)
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_BOLSA_ABIERTA)
	Sonido.efecto(&"se_une")
	await Dialogo.decir(TEXTO_SE_UNE % EstadoJuego.dino_principal().nombre_mayusculas())
	pantalla.queue_free()


## Escenas 3 y 4: el rival llega, se lleva el inicial débil, luchan y se va.
func _llega_el_rival() -> void:
	_vestir_rival()
	rival.colocar(ENTRADA_RIVAL, Vector2i.UP)
	rival.visible = true
	rival.process_mode = Node.PROCESS_MODE_INHERIT
	await rival.seguir_ruta(RUTA_RIVAL, true)
	rival.mirar(_hacia(rival.casilla, jugador.casilla))
	jugador.colocar(jugador.casilla, _hacia(jugador.casilla, rival.casilla))
	await rival.mostrar_emote(&"!", 0.6)
	await rival.decir(TEXTOS_RIVAL_LLEGA)
	var id_rival: StringName = INICIAL_RIVAL.get(EstadoJuego.dino_principal().especie.id, &"trice")
	await _vaciar_red(id_rival)
	await Dialogo.decir(TEXTO_RIVAL_ELIGE % [rival.nombre, Catalogo.obtener_especie(id_rival).nombre.to_upper()])
	await rival.decir(TEXTO_RIVAL_RETA % EstadoJuego.nombre_visible())
	await _combate_con_el_rival(id_rival)

	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO)
	await farmsworth.decir(TEXTOS_DESPUES)
	EstadoJuego.agregar_objeto(Objetos.POCION, POCIONES_DEL_PROFESOR)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_POCIONES)
	await farmsworth.decir(TEXTOS_DESPEDIDA)
	var despedida: Array[String] = TEXTOS_RIVAL_SE_VA.duplicate()
	despedida[0] = despedida[0] % EstadoJuego.nombre_visible()
	await rival.decir(despedida)
	await rival.seguir_ruta(RUTA_RIVAL_SALIDA)
	rival.visible = false
	rival.process_mode = Node.PROCESS_MODE_DISABLED


## Combate tutorial (GDD 7.1): IA suave, sin perder monedas; si el jugador pierde, se cura y se repite.
func _combate_con_el_rival(id_rival: StringName) -> void:
	var primera_vez: bool = true
	while true:
		var opciones: Dictionary = {
			"modo_ia": IaRival.MODO_SUAVE,
			"nombre_entrenador": rival.nombre,
			"quien": rival.nombre,
			"escenario": _escenario_combate(),
			"monedas_derrota": 0,
			"premios_victoria": [],
		}
		var retrato: Texture2D = retrato_de(rival)
		if retrato != null:
			opciones["retrato_entrenador"] = retrato
		if primera_vez:
			opciones["mensajes_primer_turno"] = TEXTOS_TUTORIAL
		var pantalla: PantallaCombate = ESCENA_COMBATE.instantiate()
		add_child(pantalla)
		var resultado: int = await pantalla.combatir(EstadoJuego.equipo, [EstadoJuego.crear_dino(id_rival)] as Array[DinoInstancia], opciones)
		pantalla.queue_free()
		resultados_rival.append(resultado)
		EstadoJuego.curar_equipo()
		if resultado == MotorCombate.Resultado.VICTORIA:
			return
		primera_vez = false
		await rival.decir(TEXTO_REINTENTO)


## El rival es el personaje que el jugador no escogió (historia.md, escena 3).
func _vestir_rival() -> void:
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.sprite.texture = rival.textura
	rival.nombre = EstadoJuego.nombre_contraparte()


## La dirección (de las 4) que más acerca `desde` a `hasta`.
func _hacia(desde: Vector2i, hasta: Vector2i) -> Vector2i:
	var d: Vector2i = hasta - desde
	if absi(d.x) > absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y)) if d.y != 0 else Vector2i.UP
