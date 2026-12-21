extends NivelRio
## Aldea Tres Ríos (mundo.md 10, mapa 2; historia.md, capítulo 3, escena 2): una aldea sobre pilotes donde se
## juntan tres ríos. La plataforma de combate de la tribu del Río está tomada por el escenario de los Estruendo
## (tambores enormes, conchas y banderas) y han tendido una red de orilla a orilla: no pasa ni un pez.
## Para llegar a Bombo hay que vencer antes a Platillo y a Cascabel. Vencido Bombo, los Estruendo recogen y se
## van remando río abajo; los peces vuelven, Caudal sube a su plataforma y sus 2 guerreros vigilan. Vencidos
## ellos, Caudal, líder 4 (Agua), da la Escama de río y enseña a montar un dino acuático.

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"

const PRESENTACION_RUFINA: String = "¡Agua clara, {mi chino|mi china}! Bajé con la corriente, como todo el mundo. Siéntate, que vienes {empapado|empapada}."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, {mijo|mija}?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Agua de los tres ríos, que cura el triple…",
	"¡Listo! Frescos como el agua de la mañana.",
]
const TEXTO_RUFINA_ADIOS: String = "Esos tambores… Tres días sin dormir. ¡Tres!"
const PRESENTACION_HARRY: String = "¡Agua clara! Aquí sigo, con mi capa de hojas enceradas. Lo que no se moja, se vende."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que no se te mojen."
## objetos.md, la tienda de Harry antes del 4.º líder (la misma que en Puerto Junco).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.SUPERPOCION, "precio": Balance.PRECIO_SUPERPOCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.RED_CUERO, "precio": Balance.PRECIO_RED_CUERO},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

const TEXTOS_NINO: PackedStringArray = ["¡Agua clara! …Bueno, no tan clara. No pasa ni un pez."]
const TEXTOS_NINO_DESPUES: PackedStringArray = ["¡Volvieron los peces! Me hacen cosquillas en los pies."]
## El de paso (mundo.md 10, mapa 2): [bandera, equipo, textos].
const TEJEDOR: Array = [&"entrenador_tres_rios_tejedor", [[&"ferroboa", 16]], {
	"reto": ["¡Agua clara! Una red es para pescar, no para cerrar el río. Hay que explicarlo.",
		"…A ti no, a ellos. Pero ya que estás aquí, ¡a ver esos nudos!"],
	"vencido": "Buenas manos. Para pelear y, seguro, para desenredar.",
	"despues": "Esas redes de los Estruendo están mal hechas. Ni un nudo como es debido.",
	"gana": "Un nudo bien hecho no se suelta. Como tú, en el suelo.",
}]

## Abajo, entre las balsas, el río sigue hacia el Río Grande: solo montado en un dino acuático (NivelDD2).

## Los Estruendo (personajes.md): [bandera, equipo, textos].
const PLATILLO: Array = [&"entrenador_estruendo_platillo", [[&"dunkletipus", 15]], {
	"reto": "¡¡SILENCIO!! …No, espera, eso lo digo yo. ¡¡RUIDO!!",
	"vencido": "¡¡CRASH!! …Ese era el platillo. Se me cayó.",
	"despues": "¡Bombo está en el escenario! ¡El GRAN FINAL!",
	"gana": "¡¡TCHÁÁÁN!! ¡Otra vez desde el principio!",
}]
const CASCABEL: Array = [&"entrenador_estruendo_cascabel", [[&"manglespino", 15], [&"voltardilla", 16]], {
	"reto": ["¡Tú no sales en el cartel!", "¡Fuera del escenario! …O pelea. Pelea también sirve."],
	"ultimo": "¡Voltardilla! ¡Sube el volumen!",
	"vencido": "Chin-chin… Así suena perder.",
	"despues": "Bombo toca el último. Siempre toca el último.",
	"gana": "¡Chin-chin-chin! ¡Bis! ¡Bis!",
}]
const BOMBO: Array = [&"entrenador_estruendo_bombo", [[&"manglespino", 16], [&"ictiorey", 17]], {
	"reto": "¡¡BIENVENIDO A LA GRAN FIESTA DEL ESTRUENDO!! ¿Vienes a vernos? ¿No? ¡¡PUES A PELEAR!!",
	"ultimo": ["¡¡ESTO ES EL GRAN FINAL!!", "¡¡REDOBLE DE TAMBOR!! ¡¡ICTIOREY!!"],
	"vencido": "…¿Se acabó el concierto?",
	"despues": "¡La próxima fiesta será MÁS GRANDE!",
	"gana": "¡¡BUM!! ¡Y el público, encantado!",
}]
const TEXTO_BOMBO_TELONEROS: String = "¡Eh, eh! ¡Primero los teloneros! Platillo y Cascabel abren el concierto."
## Vencido Bombo (historia.md, escena 2).
const TEXTOS_BOMBO_SE_VA: Array[String] = [
	"…Nadie nos escuchaba. Si no hacemos ruido, no existimos.",
	"Las redes eran para el banquete. Para que viniera mucha gente.",
	"…Bueno, las quitamos. ¡Pero la próxima fiesta será MÁS GRANDE! ¡Al pantano, Estruendo!",
]
const TEXTO_SE_VAN: String = "Los Estruendo se van remando río abajo, tocando. Los peces vuelven…"
const BANDERA_ESTRUENDO_IDO: StringName = &"estruendo_se_fue"
## El escenario de los Estruendo, sobre la franja de tablones de atrás de la plataforma (su pie en píxeles del
## mapa): a su escala, los tambores llegan al pecho y las banderas pasan por encima de la gente. Se pasa por
## delante por la pasarela. Las casillas que se miran son las de esa franja, que no se pisan.
const RUTA_ESCENARIO: String = "res://assets/sprites/mapas/objetos/escenario_estruendo.png"
const PIE_ESCENARIO: Vector2 = Vector2(242, 161)
const ESCALA_ESCENARIO: float = 0.7
const CASILLAS_ESCENARIO: Array[Vector2i] = [Vector2i(14, 9), Vector2i(15, 9), Vector2i(16, 9)]
const TEXTO_ESCENARIO: String = "Un tambor enorme de piel de Mamuthus. ¡BUM!"
## La red de orilla a orilla, atada entre las dos balsas de abajo: cierra el río hacia el Río Grande.
const RUTA_RED: String = "res://assets/sprites/mapas/objetos/red_estruendo.png"
const CENTRO_RED: Vector2 = Vector2(232, 280)
const CASILLAS_RED: Array[Vector2i] = [Vector2i(12, 17), Vector2i(13, 17), Vector2i(14, 17), Vector2i(15, 17), Vector2i(16, 17)]
const TEXTO_RED: String = "Una red de orilla a orilla, llena de banderitas. No pasa ni un pez… ni nadie."

## Guerreros de la tribu del Río: [bandera, equipo, textos].
const GUERRERO: Array = [&"entrenador_rio_guerrero", [[&"dunkletipus", 16], [&"ictiorey", 16]], {
	"reto": "En la plataforma se pelea descalzo. Así se nota cuándo resbalas.",
	"ultimo": "¡Ictiorey, que no se te escape!",
	"vencido": "Resbalé. Y eso que voy descalzo.",
	"despues": "Caudal te espera en el centro. No te acerques al borde.",
	"gana": "¡Al agua! Sécate y vuelve.",
}]
const GUERRERA: Array = [&"entrenador_rio_guerrera", [[&"spirokraken", 17]], {
	"reto": "Mi Spirokraken no suelta. Nunca. Ni a mí.",
	"vencido": "Te soltó. Es la primera vez que suelta algo.",
	"despues": "Los peces volvieron. Esta noche sí comemos de verdad.",
	"gana": "¿Ves? No suelta.",
}]
const TEXTO_GUERREROS_ESTRUENDO: String = "Con ese escándalo en la plataforma no se puede pelear. Ni pensar."
## Caudal, líder 4 (mundo.md 4.1): Dunkletipus 16, Manglespino 17, Spirokraken 17 y su as, Shastatitan 18.
const CAUDAL: Array = [&"lider_caudal_vencido",
		[[&"dunkletipus", 16], [&"manglespino", 17], [&"spirokraken", 17], [&"shastatitan", 18]], {
	"reto": "¡Agua clara! Ahora sí. En la plataforma, el que se cae al agua, pierde.",
	"ultimo": "¡Shastatitan! ¡Que suba la marea!",
	"vencido": "¡Y corriente! Peleas como el río: no te para nada.",
	"despues": "Peleas como el río. Sigue la corriente hasta el pantano.",
	"gana": "Al agua. Pero el río siempre te deja salir. Vuelve.",
}]
const NOMBRE_CAUDAL: String = "Caudal"
const BANDERA_TROFEO: StringName = &"trofeo_escama_rio"
## Dónde espera Caudal: en la orilla mientras los Estruendo ocupan su plataforma; luego, en el centro.
const CASILLA_CAUDAL_PLATAFORMA: Vector2i = Vector2i(15, 11)
## Los guerreros, en las esquinas de abajo de la plataforma (vigilan los tablones de los lados).
const CASILLA_GUERRERO: Vector2i = Vector2i(13, 12)
const CASILLA_GUERRERA: Vector2i = Vector2i(17, 12)
const TEXTO_CAUDAL_SIN_PLATAFORMA: String = "¡Agua clara! Me quitaron hasta la plataforma. Así no se puede pelear."
const TEXTO_CAUDAL_GUERREROS: String = "Primero, mis guerreros. En el río se rema en orden."
const TEXTO_CAUDAL_GRACIAS: String = "Los peces vuelven y la plataforma es nuestra otra vez. Te lo debo, forastero."
const TEXTO_CAUDAL_CAMINO: String = "El río sigue más allá. Monta a un dino de agua y llegarás al pantano."
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste la ESCAMA DE RÍO, el trofeo de la tribu!"
const TEXTO_APRENDE_MONTAR: String = "Caudal te enseñó a MONTAR un dino acuático. ¡Ya puedes cruzar los ríos!"
## La piedrita roja del premio: otra pista de los cristales de Sekita (historia.md, capítulo 5, escena 7).
const TEXTO_CAUDAL_PIEDRA: Array[String] = [
	"Mira: la piedra de la escama brilla más cerca de las otras. ¿Cuántas llevas ya? ¿Cuatro? Qué cosa tan rara.",
	"Los ríos guardan lo que se les tira: piedras, huesos… historias. Esta la sacó mi bisabuela del fondo del Gran Lago.",
	"Decía que estaba al lado de una estatua de un hombre sin cara. Que alguien le había borrado la cara a golpes, como para olvidarlo.",
]

## Lo que se mira en el dibujo: la cabaña de Caudal y las dos cabañas sobre pilotes.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(14, 4): "La cabaña de Caudal. Dentro gotea, aunque no llueva.",
	Vector2i(15, 4): "La cabaña de Caudal. Dentro gotea, aunque no llueva.",
	Vector2i(6, 5): "Una cabaña sobre pilotes. La escalera está mojada y la puerta, cerrada.",
	Vector2i(24, 5): "Una cabaña sobre pilotes. Huele a pescado ahumado… de hace tres días.",
}
## La plataforma de combate: ahí se lucha sobre sus tablones con el círculo pintado.
const PLATAFORMA: Rect2i = Rect2i(12, 9, 6, 4)

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var nino: Npc = $Entidades/Nino
@onready var platillo: Npc = $Entidades/Platillo
@onready var cascabel: Npc = $Entidades/Cascabel
@onready var bombo: Npc = $Entidades/Bombo
@onready var caudal: Npc = $Entidades/Caudal
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera

var escenario: Sprite2D
var red: Sprite2D
var tambores: Array[Interactuable] = []


func _ready() -> void:
	super()
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	preparar_entrenador($Entidades/Tejedor, TEJEDOR)
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	for datos: Array in [[guerrero, GUERRERO], [guerrera, GUERRERA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void: await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
	caudal.accion = _hablar_caudal
	if estruendo_ido():
		_quedan_los_de_la_aldea()
	else:
		nino.textos = TEXTOS_NINO
		preparar_entrenador(platillo, PLATILLO)
		preparar_entrenador(cascabel, CASCABEL)
		bombo.accion = _hablar_bombo
		_ocultar(guerrero)
		_ocultar(guerrera)
		_poner_escenario()
	recibir_derrotado(rufina)


## Sobre la plataforma se lucha con el círculo pintado de la tribu; en las orillas, el río de siempre.
func _escenario_combate() -> String:
	if jugador != null and PLATAFORMA.has_point(jugador.casilla):
		return "caudal"
	return "rio"


func estruendo_ido() -> bool:
	return EstadoJuego.bandera(BANDERA_ESTRUENDO_IDO)


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


func caudal_vencido() -> bool:
	return EstadoJuego.bandera(CAUDAL[0])


## Ya sin los Estruendo: Caudal en su plataforma, los guerreros vigilando y el niño contento.
func _quedan_los_de_la_aldea() -> void:
	for npc: Npc in [platillo, cascabel, bombo]:
		_ocultar(npc)
	nino.textos = TEXTOS_NINO_DESPUES
	caudal.colocar(CASILLA_CAUDAL_PLATAFORMA, Vector2i.DOWN)
	guerrero.colocar(CASILLA_GUERRERO, Vector2i.UP)
	guerrera.colocar(CASILLA_GUERRERA, Vector2i.UP)
	vigilar(guerrero, GUERRERO[0])
	vigilar(guerrera, GUERRERA[0])


func _ocultar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


## El escenario (tambores, banderas y conchas) al fondo de la plataforma y la red de orilla a orilla. La pasarela
## queda libre: se pasa por delante de los tambores.
func _poner_escenario() -> void:
	escenario = Sprite2D.new()
	escenario.name = "Escenario"
	escenario.texture = TexturaHD.cargar(RUTA_ESCENARIO)
	escenario.centered = false
	escenario.offset = Vector2(-escenario.texture.get_width() / 2.0, -escenario.texture.get_height())
	escenario.position = PIE_ESCENARIO
	escenario.scale = Vector2.ONE * ESCALA_ESCENARIO
	$Entidades.add_child(escenario)
	TexturaHD.filtrar(escenario)
	red = Sprite2D.new()
	red.name = "Red"
	red.texture = TexturaHD.cargar(RUTA_RED)
	red.position = CENTRO_RED
	$Entidades.add_child(red)
	TexturaHD.filtrar(red)
	for casilla: Vector2i in CASILLAS_ESCENARIO:
		tambores.append(poner_examinable(casilla, TEXTO_ESCENARIO))
	for casilla: Vector2i in CASILLAS_RED:
		tambores.append(poner_examinable(casilla, TEXTO_RED))


# ------------------------------------------------------------------ LOS ESTRUENDO

func _hablar_bombo(_j: Node) -> void:
	if EstadoJuego.bandera(BOMBO[0]):
		await se_van_los_estruendo()   # ganó, pero la escena se cortó
		return
	if not (EstadoJuego.bandera(PLATILLO[0]) and EstadoJuego.bandera(CASCABEL[0])):
		await bombo.decir(TEXTO_BOMBO_TELONEROS)
		return
	if await luchar_entrenador(bombo, BOMBO[0], BOMBO[1], BOMBO[2]):
		await se_van_los_estruendo()


## Escena 2: Bombo confiesa, los Estruendo recogen el escenario y la red y se van remando río abajo. Los peces
## vuelven, Caudal sube a su plataforma y sus guerreros se ponen a vigilar.
func se_van_los_estruendo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	for linea: String in TEXTOS_BOMBO_SE_VA:
		await bombo.decir(linea)
	var tween: Tween = create_tween().set_parallel()
	for cosa: CanvasItem in [platillo, cascabel, bombo, escenario, red, caudal]:
		if is_instance_valid(cosa):
			tween.tween_property(cosa, "modulate:a", 0.0, 0.8)
	await tween.finished
	for cosa: Node in [escenario, red]:
		if is_instance_valid(cosa):
			cosa.queue_free()
	for tambor: Interactuable in tambores:
		if is_instance_valid(tambor):
			tambor.queue_free()
	tambores.clear()
	EstadoJuego.poner_bandera(BANDERA_ESTRUENDO_IDO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_SE_VAN)
	_quedan_los_de_la_aldea()
	var vuelven: Tween = create_tween().set_parallel()
	for npc: Npc in [caudal, guerrero, guerrera]:
		npc.modulate.a = 0.0
		npc.visible = true
		npc.process_mode = Node.PROCESS_MODE_INHERIT
		vuelven.tween_property(npc, "modulate:a", 1.0, 0.5)
	await vuelven.finished
	caudal.mirar(Vector2i.DOWN)
	jugador.bloqueado = false


# ------------------------------------------------------------------ CAUDAL

func _hablar_caudal(_j: Node) -> void:
	if await revancha_lider(caudal, CAUDAL):
		return
	if caudal_vencido():
		if not EstadoJuego.bandera(BANDERA_TROFEO):
			await dar_trofeo()   # ganó, pero la entrega se cortó
		else:
			await caudal.decir(CAUDAL[2]["despues"])
		return
	if not estruendo_ido():
		await caudal.decir(TEXTO_CAUDAL_SIN_PLATAFORMA)
		return
	if not guerreros_vencidos():
		await caudal.decir(TEXTO_CAUDAL_GUERREROS)
		return
	await caudal.decir(TEXTO_CAUDAL_GRACIAS)
	caudal.set_meta(&"ya_te_vio", true)   # ya lo está mirando: sin "!"
	if await luchar_entrenador(caudal, CAUDAL[0], CAUDAL[1], CAUDAL[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_CAUDAL
		await dar_trofeo()


func dar_trofeo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await caudal.decir(TEXTO_CAUDAL_CAMINO)
	EstadoJuego.agregar_objeto(Objetos.ESCAMA_RIO)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	EstadoJuego.poner_bandera(BANDERA_MONTAR)
	await Dialogo.decir(TEXTO_APRENDE_MONTAR)
	await caudal.decir(TEXTO_CAUDAL_PIEDRA)
	jugador.bloqueado = false
