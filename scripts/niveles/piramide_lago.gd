extends NivelRio
## Pirámide del Gran Lago (mundo.md 5; personajes.md e historia.md, Tonalli): la isla de la pirámide en medio
## del Gran Lago. Se llega en dino de Agua al embarcadero, donde Tonalli cuenta la leyenda de Gigantopitlán. Los
## cuatro guardianes de la escalinata hacen de "líder de Lucha": 4 combates seguidos (26–29), sin curarse entre
## medias; si se pierde uno, se vuelve a empezar por el primero. Arriba, delante del templo, Gigantopitlán.
## En los juncos de la orilla, Wakaleo y Thylacoleo.

const BANDERA_GUARDIANES: StringName = &"guardianes_piramide_vencidos"
const GUARDIANES: Array = [
	[&"guardian_piramide_1", [[&"pachydomo", 26], [&"angusurus", 26]], {
		"reto": ["¡Alto! A Gigantopitlán no se sube así como así.", "Somos cuatro. Uno detrás de otro. Y sin curarse. ¿Listo?"],
		"vencido": "Bien. Pero yo era el primero.",
		"gana": "Vuelve cuando aguantes los cuatro.",
		"despues": "Sube. Él ya sabe que vienes.",
	}],
	[&"guardian_piramide_2", [[&"styleaf", 27], [&"phorusrhacos", 27]], {
		"reto": "¡Sin respirar! Me toca a mí.",
		"ultimo": "¡Phorusrhacos, como el águila!",
		"vencido": "Golpeas con el corazón. Como él.",
		"gana": "El águila no espera a que te levantes.",
		"despues": "Desde aquí arriba se ve todo el lago.",
	}],
	[&"guardian_piramide_3", [[&"glacitaurus", 28], [&"deprax", 27], [&"truenolobo", 28]], {
		"reto": "Ya vas cansado. Lo sé. Así lo quiere la pirámide.",
		"ultimo": "¡Truenolobo, que retumbe la piedra!",
		"vencido": "…Hace mucho que nadie llegaba hasta mí.",
		"gana": "Abajo. Otra vez desde el principio.",
		"despues": "Uno más. El último es el más duro.",
	}],
	[&"guardian_piramide_4", [[&"stygiferro", 28], [&"entherror", 29]], {
		"reto": ["Soy la última piedra del camino.", "Si me vences, verás al que protege esta casa."],
		"ultimo": "¡Entherror! ¡Por la pirámide!",
		"vencido": "…Pasa. Te lo has ganado.",
		"gana": "Bájalo todo y vuelve a subir. Así se aprende.",
		"despues": "Arriba, delante del templo. No le des la espalda.",
	}],
]
const TEXTO_VENCIDOS: Array = ["Los cuatro guardianes se apartan de la escalinata.", "Arriba, algo enorme respira despacio."]

## La escalinata: al pisarla sin haber vencido a los guardianes, salen al paso.
const ESCALINATA: Rect2i = Rect2i(14, 6, 2, 8)

const BANDERA_LEYENDA: StringName = &"leyenda_tonalli_oida"
const LEYENDA: Array = [
	"…Has cruzado el lago. Siéntate un momento.",
	"Cuando los humanos huían, nadie los protegía.",
	"Un gran simio se puso delante de la lava.",
	"Le construimos esta casa de piedra para darle las gracias.",
	"Él no la quería. Se quedó a cuidarla igual.",
]
const DESPUES: Array = ["Los guardianes no dejan subir a cualquiera.", "Cuatro combates, sin descanso. Prepara bien a tus dinos antes de pisar la escalinata."]
const DESPUES_ATRAPADO: String = "La pirámide sigue en pie. Ahora tú lo cuidas a él. …Hazlo bien."

const PIE_GIGANTOPITLAN: Vector2 = Vector2(240, 94)
const CASILLAS_GIGANTOPITLAN: Array[Vector2i] = [Vector2i(13, 5), Vector2i(14, 5), Vector2i(15, 5), Vector2i(16, 5)]
const PRESENTACION: Array = [
	"Delante del templo, un simio gigantesco está sentado sobre la piedra, con los brazos cruzados.",
	"Te mira sin moverse. Como si llevara siglos esperando a alguien.",
]

const TEXTO_ESTATUA: String = "Una estatua de piedra de un gran simio, con los puños apoyados en el suelo. Le han dejado flores."
const TEXTO_BRASERO: String = "Un brasero de piedra. El fuego no se apaga nunca."
const TEXTO_TEMPLO: String = "El templo de la cima. Dentro solo hay sombra… y un olor a fruta madura."

@onready var tonalli: Npc = $Entidades/Tonalli
var guardianes: Array[Npc] = []
var gigantopitlan: Legendario
var _en_reto: bool = false


func _ready() -> void:
	super()
	for i: int in 4:
		guardianes.append(get_node("Entidades/Guardian%d" % (i + 1)) as Npc)
	if not guardianes_vencidos():
		# Un reto a medias no cuenta: se vuelve a empezar por el primero.
		for datos: Array in GUARDIANES:
			EstadoJuego.poner_bandera(datos[0], false)
	for i: int in 4:
		var guardian: Npc = guardianes[i]
		var datos: Array = GUARDIANES[i]
		guardian.accion = func(_j: Node) -> void:
			if guardianes_vencidos():
				await guardian.decir(datos[2]["despues"])
			else:
				await reto_de_los_guardianes()
	tonalli.accion = func(_j: Node) -> void: await hablar_tonalli()
	for casilla: Vector2i in [Vector2i(11, 13), Vector2i(12, 13), Vector2i(17, 13), Vector2i(18, 13)]:
		poner_examinable(casilla, TEXTO_ESTATUA)
	poner_examinable(Vector2i(13, 12), TEXTO_BRASERO)
	poner_examinable(Vector2i(16, 12), TEXTO_BRASERO)
	gigantopitlan = Legendario.poner(self, &"gigantopitlan", PIE_GIGANTOPITLAN, CASILLAS_GIGANTOPITLAN, false, PRESENTACION)
	if gigantopitlan == null:
		for casilla: Vector2i in CASILLAS_GIGANTOPITLAN:
			poner_examinable(casilla, TEXTO_TEMPLO)


func _escenario_combate() -> String:
	return "piramide"


func guardianes_vencidos() -> bool:
	return EstadoJuego.bandera(BANDERA_GUARDIANES)


func _al_terminar_paso(casilla: Vector2i) -> void:
	if ESCALINATA.has_point(casilla) and not guardianes_vencidos() and not _en_reto and not jugador.bloqueado:
		await reto_de_los_guardianes()
		return
	await super(casilla)


## Los cuatro, uno detrás de otro, sin curarse. Si se pierde, luchar_entrenador manda a curarse y el reto
## vuelve a empezar desde el primero.
func reto_de_los_guardianes() -> void:
	if _en_reto:
		return
	_en_reto = true
	jugador.bloqueado = true
	for i: int in 4:
		var guardian: Npc = guardianes[i]
		var datos: Array = GUARDIANES[i]
		guardian.mirar(_hacia(guardian.casilla, jugador.casilla))
		var gano: bool = await luchar_entrenador(guardian, datos[0], datos[1], datos[2])
		if not gano:
			for otros: Array in GUARDIANES:
				EstadoJuego.poner_bandera(otros[0], false)
			_en_reto = false
			return
	EstadoJuego.poner_bandera(BANDERA_GUARDIANES)
	await Dialogo.decir(TEXTO_VENCIDOS)
	_en_reto = false
	jugador.bloqueado = false


static func _hacia(desde: Vector2i, hasta: Vector2i) -> Vector2i:
	var d: Vector2i = hasta - desde
	if absi(d.x) > absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y)) if d.y != 0 else Vector2i.DOWN


func hablar_tonalli() -> void:
	if not EstadoJuego.bandera(BANDERA_LEYENDA):
		await tonalli.decir(LEYENDA)
		EstadoJuego.poner_bandera(BANDERA_LEYENDA)
	elif EstadoJuego.bandera(Legendario.bandera_de(&"gigantopitlan")):
		await tonalli.decir(DESPUES_ATRAPADO)
	else:
		await tonalli.decir(DESPUES)
