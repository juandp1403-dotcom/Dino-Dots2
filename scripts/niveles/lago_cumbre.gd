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
## La choza de Nevisca (sus casillas de abajo, las que se tocan) y la fogata, en el mapa de 45×30.
const CHOZA: Array[Vector2i] = [Vector2i(17, 14), Vector2i(18, 14), Vector2i(19, 14), Vector2i(20, 13)]
const FOGATA: Vector2i = Vector2i(21, 15)
## El alud que tapa el sendero del sur (la primera fila de nieve y rocas).
const ALUD_FILA: int = 26
const TEXTO_FOGATA: String = "La fogata de Nevisca. No se apaga nunca: él dice que es lo único caliente de la montaña."

@onready var nevisca: Npc = $Entidades/Nevisca


func _ready() -> void:
	super()
	for x: int in range(20, 26):
		poner_examinable(Vector2i(x, ALUD_FILA), TEXTO_ALUD)
	for casilla: Vector2i in CHOZA:
		poner_examinable(casilla, TEXTO_CHOZA)
	poner_examinable(FOGATA, TEXTO_FOGATA)
	nevisca.accion = func(_j: Node) -> void: await hablar_nevisca()


func hablar_nevisca() -> void:
	if not EstadoJuego.bandera(BANDERA_LEYENDA):
		await nevisca.decir(LEYENDA)
		EstadoJuego.poner_bandera(BANDERA_LEYENDA)
	elif EstadoJuego.bandera(Legendario.bandera_de(&"yutyrano")):
		await nevisca.decir(DESPUES_ATRAPADO)
	else:
		await nevisca.decir(DESPUES)
