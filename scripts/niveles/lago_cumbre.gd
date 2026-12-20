extends NivelCumbre
## Lago de la Cumbre (mundo.md 16; personajes.md y historia.md, Abuelo Nevisca): un lago medio helado al pie de
## la cima, entre paredes de hielo. Solo se llega volando, tras el 6.º líder. Junto a la fogata de su choza vive
## el Abuelo Nevisca, que cuenta la leyenda de Yutyrano. En el agua honda del lago nadan Shastatitan y
## Quetzalodon y, muy de vez en cuando, Elasmodraco. El sendero sube a la cima; el que baja, lo tapó un alud.

const BANDERA_LEYENDA: StringName = &"leyenda_nevisca_oida"
const LEYENDA: Array = [
	"…Ah. Alguien ha subido.",
	"Cuando Tova escupió el fuego… el frío vino después.",
	"Un rey de los tiranos se subió a la montaña.",
	"Se tragó el último invierno… para que no volviera.",
	"Sigue arriba. Guardándolo.",
]
const DESPUES: Array = [
	"Arriba. Siguiendo el sendero.",
	"No le grites. Lleva mucho tiempo callado.",
]
const DESPUES_ATRAPADO: String = "Ya no hace tanto frío ahí arriba. …Cuídalo bien. Lleva un invierno dentro."

const TEXTO_ALUD: String = "El sendero baja por la montaña… pero un alud lo tapó hace mucho. De aquí solo se sale volando."
const TEXTO_CHOZA: String = "Una choza de pieles blancas cosidas con tendones. Dentro huele a humo y a pescado."
const TEXTO_FOGATA: String = "La fogata de Nevisca. No se apaga nunca: él dice que es lo único caliente de la montaña."

@onready var nevisca: Npc = $Entidades/Nevisca


func _ready() -> void:
	super()
	var alud: Salida = $Salidas/SalidaSur as Salida
	alud.mensaje_bloqueada = TEXTO_ALUD
	alud.activa = false
	for casilla: Vector2i in [Vector2i(11, 9), Vector2i(12, 9), Vector2i(13, 9), Vector2i(13, 8)]:
		poner_examinable(casilla, TEXTO_CHOZA)
	poner_examinable(Vector2i(14, 10), TEXTO_FOGATA)
	nevisca.accion = func(_j: Node) -> void: await hablar_nevisca()


func hablar_nevisca() -> void:
	if not EstadoJuego.bandera(BANDERA_LEYENDA):
		await nevisca.decir(LEYENDA)
		EstadoJuego.poner_bandera(BANDERA_LEYENDA)
	elif EstadoJuego.bandera(Legendario.bandera_de(&"yutyrano")):
		await nevisca.decir(DESPUES_ATRAPADO)
	else:
		await nevisca.decir(DESPUES)
