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

## Por dónde entra el rival (la puerta) y dónde se pone a hablar.
const ENTRADA_RIVAL: Vector2i = Vector2i(7, 9)
const RUTA_RIVAL: Array[Vector2i] = [Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.RIGHT, Vector2i.RIGHT]
const RUTA_RIVAL_SALIDA: Array[Vector2i] = [Vector2i.LEFT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN]

## Para las pruebas: los resultados del combate con el rival, en orden.
var resultados_rival: Array[int] = []

@onready var farmsworth: Npc = $Entidades/Farmsworth
@onready var rival: Npc = $Entidades/Rival


func _ready() -> void:
	super()
	Sonido.ambiente(&"")
	farmsworth.accion = _hablar_farmsworth
	rival.visible = false
	rival.process_mode = Node.PROCESS_MODE_DISABLED


func _hablar_farmsworth(_jugador: Node) -> void:
	if EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO):
		await farmsworth.decir(TEXTO_FARMSWORTH_LUEGO % EstadoJuego.nombre_visible())
		return
	if not EstadoJuego.bandera(EstadoJuego.BANDERA_BOLSA_ABIERTA):
		await _dar_inicial()
	await _llega_el_rival()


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
