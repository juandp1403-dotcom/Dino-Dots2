extends NivelHondo
## Entrada del Bosque Hondo (historia.md, escena 7): donde el bosque se junta con la ladera. En el claro del rayo
## de luz, Bellota y Terrón plantan la Semilla Madre en el hoyo, discutiendo cómo hacerlo; al ver al jugador le
## dan las gracias. Desde entonces en el hoyo hay un brote. Dos entrenadores de paso: el Explorador junto al
## camino que baja de la ladera y el Cazador junto al camino que baja hacia la niebla.

const EXPLORADOR: Array = [&"entrenador_hondo_explorador", [[&"brontopress", 13], [&"voltardilla", 12]], {
	"reto": "¡Alto! Llevo tres días mapeando este bosque. Tú no estabas en el mapa. ¡Lucha!",
	"ultimo": "¡Voltardilla, ilumina esto, que no veo nada!",
	"vencido": "Apuntado: \"forastero, muy fuerte\". Con dibujito.",
	"despues": "Por aquí abajo hay un río que se mete en una niebla. Mi mapa ahí dice: \"ni idea\".",
	"gana": "¿Ves? Si tuvieras mapa no te habrías perdido.",
}]
const CAZADOR: Array = [&"entrenador_hondo_cazador", [[&"saberbeast", 13]], {
	"reto": "Shh… Aquí abajo se caza en silencio. Pero contigo voy a hacer una excepción.",
	"vencido": "Has hecho más ruido que una manada de Parasiphon. Y aun así ganaste.",
	"despues": "Los Uthabite se esconden en los helechos más hondos. Hay que tener paciencia.",
	"gana": "Silencio y paciencia. Te faltan las dos.",
}]
const BANDERA_PLANTADA: StringName = &"semilla_plantada"
## El hoyo del claro (bosque_hondo_1.png), en casillas: se tapa al plantar y ahí sale el brote.
const HOYO: Rect2i = Rect2i(19, 7, 3, 2)
## Al acercarse al claro (columna 11 en adelante, entre las filas 6 y 9) empieza la escena.
const ZONA_ESCENA: Rect2i = Rect2i(11, 6, 19, 4)
## Hasta dónde se acerca el jugador al empezar la escena (columna), para que la cámara los muestre a los dos.
const CASILLA_MIRAR: Vector2i = Vector2i(16, 0)
const DISCUSION: Array[Array] = [
	["B", "Más hondo."],
	["T", "Más sol."],
	["B", "¡Más hondo! Las raíces quieren tierra."],
	["T", "¡Más sol! Las hojas quieren cielo."],
]
const TEXTO_GRACIAS: String = "¡Gracias, forastero!"
const TEXTO_PLANTAN: String = "Bellota cava un poco más hondo. Terrón aparta las ramas para que entre el sol. La Semilla Madre queda plantada entre los dos."
const DESPEDIDA: Array[Array] = [
	["B", "Aquí, donde el bosque se junta con la ladera. Ni tuya ni mía."],
	["T", "De los dos. Y del que pase por aquí."],
]
const TEXTO_BELLOTA_DESPUES: String = "Raíces y Terrazas la vamos a regar por turnos. Bueno… eso dice Terrón."
const TEXTO_TERRON_DESPUES: String = "Más sol… ya verás cuando crezca. Le va a dar sombra a medio bosque."
const TEXTO_BROTE: String = "Un brote verde asoma de la tierra removida. Huele a lluvia."
const RUTA_BROTE: String = "res://assets/sprites/mapas/objetos/semilla_brote.png"
## Arena que tapa el montón de tierra sacado del hoyo (semilla_brote_dd2.py): esquina en píxeles del juego.
## Centro del brote: el montículo (la parte de abajo del dibujo) queda sobre el hoyo del fondo, que está centrado en
## (322, 123) y no en el centro de las casillas de HOYO.
const POS_BROTE: Vector2 = Vector2(322, 114)
const RUTA_PARCHE: String = "res://assets/sprites/mapas/objetos/semilla_parche.png"
const PARCHE: Vector2 = Vector2(332, 130)

@onready var bellota: Npc = $Entidades/Bellota
@onready var terron: Npc = $Entidades/Terron
@onready var explorador: Npc = $Entidades/Explorador
@onready var cazador: Npc = $Entidades/Cazador

var brote: Sprite2D
var parche: Sprite2D
var en_escena: bool = false


func _ready() -> void:
	super()
	preparar_entrenador(explorador, EXPLORADOR)
	preparar_entrenador(cazador, CAZADOR)
	bellota.textos = PackedStringArray([TEXTO_BELLOTA_DESPUES])
	terron.textos = PackedStringArray([TEXTO_TERRON_DESPUES])
	_poner_brote()
	brote.visible = plantada()
	parche.visible = plantada()
	if plantada():
		poner_examinable(HOYO.position + Vector2i(1, 0), TEXTO_BROTE)
	else:
		bellota.accion = func(_j: Node) -> void: await plantar_semilla()
		terron.accion = bellota.accion
		jugador.paso_terminado.connect(_al_pasar)


func plantada() -> bool:
	return EstadoJuego.bandera(BANDERA_PLANTADA)


func _al_pasar(casilla: Vector2i) -> void:
	if not plantada() and not en_escena and ZONA_ESCENA.has_point(casilla):
		plantar_semilla()


## Escena 7: discuten cómo plantarla, ven al jugador, le dan las gracias y la plantan entre los dos.
func plantar_semilla() -> void:
	if en_escena or plantada():
		return
	en_escena = true
	jugador.bloqueado = true
	# Se acerca al claro para verlos a los dos.
	while jugador.casilla.x < CASILLA_MIRAR.x and await jugador.paso_forzado(Vector2i.RIGHT):
		pass
	for linea: Array in DISCUSION:
		var quien: Npc = bellota if linea[0] == "B" else terron
		var otro: Npc = terron if quien == bellota else bellota
		quien.mirar(Vector2i.RIGHT if quien == bellota else Vector2i.DOWN)
		await quien.decir(linea[1])
		if linea == DISCUSION[DISCUSION.size() - 1]:
			await otro.mostrar_emote(&"enojo", 0.6)
	# Se dan cuenta de que el jugador los mira.
	for npc: Npc in [bellota, terron]:
		npc.mirar(_hacia(npc.casilla, jugador.casilla))
	await bellota.mostrar_emote(&"!", 0.5)
	await Dialogo.decir(TEXTO_GRACIAS, "Bellota y Terrón")
	# Plantan: Bellota cava, Terrón salta de alegría y sale el brote.
	bellota.mirar(Vector2i.RIGHT)
	terron.mirar(Vector2i.LEFT)
	await Dialogo.decir(TEXTO_PLANTAN)
	await _brotar()
	for i: int in 2:   # Terrón salta de alegría
		terron.saltar()
		await get_tree().create_timer(0.3).timeout
	for linea: Array in DESPEDIDA:
		var quien: Npc = bellota if linea[0] == "B" else terron
		await quien.decir(linea[1])
	await bellota.mostrar_emote(&"corazon", 0.6)
	EstadoJuego.poner_bandera(BANDERA_PLANTADA)
	bellota.accion = Callable()
	terron.accion = Callable()
	poner_examinable(HOYO.position + Vector2i(1, 0), TEXTO_BROTE)
	jugador.bloqueado = false
	en_escena = false


func _hacia(desde: Vector2i, hasta: Vector2i) -> Vector2i:
	var d: Vector2i = hasta - desde
	return Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))


## El brote sobre el hoyo, encima del dibujo del mapa y por debajo de la gente.
func _poner_brote() -> void:
	brote = Sprite2D.new()
	brote.name = "Brote"
	brote.texture = TexturaHD.cargar(RUTA_BROTE)
	brote.centered = true
	brote.position = POS_BROTE
	brote.z_index = 0
	$Entidades.add_child(brote)
	$Entidades.move_child(brote, 0)
	TexturaHD.filtrar(brote)
	parche = Sprite2D.new()
	parche.name = "Parche"
	parche.texture = TexturaHD.cargar(RUTA_PARCHE)
	parche.centered = false
	parche.position = PARCHE - Vector2(0, 24)   # se ordena antes que el brote (Entidades ordena por altura)
	parche.offset = Vector2(0, 24)
	$Entidades.add_child(parche)
	$Entidades.move_child(parche, 0)
	TexturaHD.filtrar(parche)
	# Se mece despacio, como si respirara.
	var vaiven: Tween = create_tween().set_loops()
	vaiven.tween_property(brote, "skew", 0.06, 1.6).set_trans(Tween.TRANS_SINE)
	vaiven.tween_property(brote, "skew", -0.06, 1.6).set_trans(Tween.TRANS_SINE)


func _brotar() -> void:
	brote.visible = true
	parche.visible = true
	parche.modulate.a = 0.0
	create_tween().tween_property(parche, "modulate:a", 1.0, 0.9)
	brote.scale = Vector2(0.2, 0.0)
	brote.modulate = Color(1.4, 1.4, 1.0, 0.0)
	Sonido.efecto(&"objeto")
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(brote, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(brote, "modulate", Color.WHITE, 0.9)
	await tween.finished
