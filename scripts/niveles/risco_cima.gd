extends NivelLadera
## Lo alto del Risco (historia.md, escenas 5 y 6; mundo.md 9): bancales de huertos en escalera y, en la terraza
## más alta, la Semilla Madre que guarda Terrón, el jefe de las Terrazas. Dos de las Terrazas vigilan la subida.
## Vencido Terrón, llega Bellota, que subió siguiendo al jugador, y los dos deciden plantar la Semilla juntos:
## las Terrazas quitan los huertos de los nidos. Solo entonces la tribu del Cielo acepta combates: sus 2 guerreros
## vigilan la repisa y, vencidos ellos, Aira, líder 3 (Volador), lucha al borde del vacío y da la Pluma de viento.

## Las Terrazas (personajes.md, los Semilleros): [bandera, equipo, textos].
const TERRAZA_HOMBRE: Array = [&"entrenador_terraza_hombre", [[&"brontopress", 12]], {
	"reto": "¡Un forastero! ¡Seguro que te mandan las Raíces!",
	"vencido": "¡Uf! Pegas como una pala de piedra.",
	"despues": "Terrón está arriba, junto a la Semilla. No se mueve de ahí ni para comer.",
	"gana": "¡Abajo, con las Raíces!",
}]
const TERRAZA_MUJER: Array = [&"entrenador_terraza_mujer", [[&"minmetal", 12]], {
	"reto": "¿Vienes por la Semilla? ¡Aquí arriba le da el sol!",
	"vencido": "…Bueno. De pronto no te mandan las Raíces.",
	"despues": "Plantamos hasta en los nidos. Los del Cielo están que echan humo.",
	"gana": "¡Las Terrazas no se mueven!",
}]
## Terrón, jefe de las Terrazas (historia.md, escena 5): Minmetal 13 y su as, SaberBeast 14.
const TERRON: Array = [&"banda_terron_vencido", [[&"minmetal", 13], [&"saberbeast", 14]], {
	"reto": "Aquí arriba le da el sol. Abajo se pudriría. ¡No te la llevas!",
	"ultimo": ["Ni el viento me ha movido nunca de esta terraza.", "¡SaberBeast! ¡Enséñale lo que es estar arriba!"],
	"vencido": "…Tampoco crece aquí. La tierra es piedra. Lleva tres lunas sin brotar.",
	"despues": "Juntos. Pero yo cavo.",
	"gana": "¡Ja! ¡De esta terraza no me mueve nadie!",
}]
const TEXTO_TERRON_PELEANDO: String = "Ellos tienen agua. Nosotros, sol. Y nos pasamos el día peleando."
## Escena 5: llega Bellota. [quién habla, texto]; "B" es Bellota y "T", Terrón.
const DIALOGO_JUNTOS: Array[Array] = [
	["B", "…Terrón."],
	["T", "…Bellota."],
	["B", "¿Y si la plantamos en medio? Donde el bosque se junta con la ladera."],
	["T", "Con agua de abajo… y sol de arriba."],
	["B", "Juntos."],
	["T", "Juntos. Pero yo cavo."],
	["B", "Ni de riesgos, cavo yo."],
]
const TEXTO_NIDOS_LIBRES: String = "Las Terrazas quitan los huertos de los nidos. ¡Los voladores vuelven a las repisas!"
const TEXTO_BELLOTA_DESPUES: String = "Ni de riesgos, cavo yo. ¡Y no se hable más!"
const BANDERA_SEMILLA_JUNTOS: StringName = &"semilla_juntos"
## Por dónde sube Bellota: de la escalera (abajo a la izquierda) entre los bancales hasta quedar al lado de Terrón.
const INICIO_BELLOTA: Vector2i = Vector2i(6, 18)
const RUTA_BELLOTA: Array[Vector2i] = [
	Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.UP, Vector2i.UP,
	Vector2i.RIGHT, Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.UP,
]
const CASILLA_BELLOTA: Vector2i = Vector2i(9, 5)

## Guerreros de la tribu del Cielo: [bandera, equipo, textos].
const GUERRERO: Array = [&"entrenador_cielo_guerrero", [[&"pterocatcher", 13]], {
	"reto": "Para llegar a Aira hay que saber volar. O caer con estilo.",
	"vencido": "Aterrizaste bien.",
	"despues": "Aira está en la repisa. Ni se te ocurra asomarte sin agarrarte.",
	"gana": "Desde aquí, la caída es larga.",
}]
const GUERRERA: Array = [&"entrenador_cielo_guerrera", [[&"hieratorei", 13], [&"pterocatcher", 13]], {
	"reto": "Mi honda nunca falla. ¿Y tus dinos?",
	"ultimo": "¡Pterocatcher, en picada!",
	"vencido": "Fallé. Por primera vez.",
	"despues": "Los nidos vuelven a tener dueño. Gracias, forastero.",
	"gana": "Te lo dije: nunca falla.",
}]
const TEXTO_GUERREROS_NIDOS: String = "La líder no acepta combates. Nuestros voladores no tienen dónde posarse."
## Aira, líder 3 (mundo.md 4.1): Pterocatcher 13, Hieratorei 14 y su as, Quetzalodon 15.
const AIRA: Array = [&"lider_aira_vencida", [[&"pterocatcher", 13], [&"hieratorei", 14], [&"quetzalodon", 15]], {
	"reto": "Pero aquí arriba no se regala nada. Demuéstrame que sabes caer.",
	"vencido": "Caes bien. Y te levantas mejor.",
	"despues": "Caes bien. Y te levantas mejor. No lo olvides ahí abajo.",
	"gana": "Te caíste. Ahora aprende a levantarte.",
}]
const NOMBRE_AIRA: String = "Aira"
const BANDERA_TROFEO: StringName = &"trofeo_pluma_viento"
const TEXTO_AIRA_NIDOS: String = "Mis dinos no tienen dónde posarse. Hoy no peleo con nadie."
const TEXTO_AIRA_GUERREROS: String = "Primero, mis guerreros. Aquí arriba nadie se cuela en la fila."
const TEXTO_AIRA_LLEGAS: String = "Mis dinos vuelven a casa. Te lo debo."
const TEXTO_AIRA_CAMINO: String = "Abajo, el bosque se vuelve hondo y oscuro. Detrás están los ríos."
## La piedrita roja del premio: una pista de los cristales de Sekita (historia.md, capítulo 5, escena 7).
const TEXTO_AIRA_PIEDRA: String = "Un consejo: no mires mucho la piedrita. Dicen que, si la miras demasiado, te dan ganas de tener más."
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste la PLUMA DE VIENTO, el trofeo de la tribu!"

@onready var terraza_hombre: Npc = $Entidades/TerrazaHombre
@onready var terraza_mujer: Npc = $Entidades/TerrazaMujer
@onready var terron: Npc = $Entidades/Terron
@onready var bellota: Npc = $Entidades/Bellota
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera
@onready var aira: Npc = $Entidades/Aira


func _ready() -> void:
	super()
	for datos: Array in [[terraza_hombre, TERRAZA_HOMBRE], [terraza_mujer, TERRAZA_MUJER]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
		vigilar(npc, entrenador[0])
	terron.accion = func(_j: Node) -> void: await _luchar_terron()
	for datos: Array in [[guerrero, GUERRERO], [guerrera, GUERRERA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			if not semilla_juntos() and not EstadoJuego.bandera(entrenador[0]):
				await npc.decir(TEXTO_GUERREROS_NIDOS)
				return
			await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
		if semilla_juntos():
			vigilar(npc, entrenador[0])
	aira.accion = _hablar_aira
	if EstadoJuego.bandera(&"semilla_plantada"):
		_ocultar(bellota)   # bajaron al Bosque Hondo a plantar la Semilla
		_ocultar(terron)
	elif semilla_juntos():
		bellota.colocar(CASILLA_BELLOTA, Vector2i.DOWN)
		bellota.textos = PackedStringArray([TEXTO_BELLOTA_DESPUES])
	else:
		_ocultar(bellota)


## En lo alto del Risco se lucha sobre la repisa de Aira.
func _escenario_combate() -> String:
	return "aira"


func terron_vencido() -> bool:
	return EstadoJuego.bandera(TERRON[0])


func semilla_juntos() -> bool:
	return EstadoJuego.bandera(BANDERA_SEMILLA_JUNTOS)


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


func aira_vencida() -> bool:
	return EstadoJuego.bandera(AIRA[0])


# ------------------------------------------------------------------ TERRÓN Y BELLOTA

func _luchar_terron() -> void:
	if terron_vencido():
		if not semilla_juntos():
			await llega_bellota()   # ganó, pero la escena se cortó
		else:
			await terron.decir(TERRON[2]["despues"])
		return
	if await luchar_entrenador(terron, TERRON[0], TERRON[1], TERRON[2]):
		await llega_bellota()


## Escena 5: Terrón, vencido, confiesa que la Semilla tampoco crece arriba. Bellota sube por la escalera
## siguiendo al jugador y, entre los dos jefes, deciden plantarla juntos. Las Terrazas liberan los nidos.
func llega_bellota() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await terron.decir(TEXTO_TERRON_PELEANDO)
	if jugador.casilla == CASILLA_BELLOTA and not await jugador.paso_forzado(Vector2i.LEFT):
		jugador.colocar(CASILLA_BELLOTA + Vector2i.LEFT, Vector2i.RIGHT)   # le deja sitio junto a Terrón
	bellota.colocar(INICIO_BELLOTA, Vector2i.UP)
	bellota.modulate.a = 0.0
	bellota.visible = true
	bellota.process_mode = Node.PROCESS_MODE_INHERIT
	var tween: Tween = create_tween()
	tween.tween_property(bellota, "modulate:a", 1.0, 0.3)
	await tween.finished
	await bellota.seguir_ruta(RUTA_BELLOTA)
	bellota.mirar(Vector2i.RIGHT)
	terron.mirar(Vector2i.LEFT)
	var hacia: Vector2i = terron.casilla - jugador.casilla
	jugador.colocar(jugador.casilla, Vector2i(signi(hacia.x), 0) if absi(hacia.x) > absi(hacia.y) else Vector2i(0, signi(hacia.y)))
	for linea: Array in DIALOGO_JUNTOS:
		var quien: Npc = bellota if linea[0] == "B" else terron
		await quien.decir(linea[1])
	terron.mirar(Vector2i.DOWN)
	bellota.mirar(Vector2i.DOWN)
	EstadoJuego.poner_bandera(BANDERA_SEMILLA_JUNTOS)
	bellota.textos = PackedStringArray([TEXTO_BELLOTA_DESPUES])
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_NIDOS_LIBRES)
	for npc: Npc in [guerrero, guerrera]:
		vigilar(npc, GUERRERO[0] if npc == guerrero else GUERRERA[0])
	jugador.bloqueado = false


func _ocultar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


# ------------------------------------------------------------------ AIRA

func _hablar_aira(_j: Node) -> void:
	if await revancha_lider(aira, AIRA):
		return
	if aira_vencida():
		if not EstadoJuego.bandera(BANDERA_TROFEO):
			await dar_trofeo()   # ganó, pero la entrega se cortó
		else:
			await aira.decir(AIRA[2]["despues"])
		return
	if not semilla_juntos():
		await aira.decir(TEXTO_AIRA_NIDOS)
		return
	if not guerreros_vencidos():
		await aira.decir(TEXTO_AIRA_GUERREROS)
		return
	await aira.decir(TEXTO_AIRA_LLEGAS)
	aira.set_meta(&"ya_te_vio", true)   # ya la está mirando: sin "!"
	if await luchar_entrenador(aira, AIRA[0], AIRA[1], AIRA[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_AIRA
		await dar_trofeo()


func dar_trofeo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await aira.decir(TEXTO_AIRA_CAMINO)
	EstadoJuego.agregar_objeto(Objetos.PLUMA_VIENTO)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	await aira.decir(TEXTO_AIRA_PIEDRA)
	jugador.bloqueado = false
