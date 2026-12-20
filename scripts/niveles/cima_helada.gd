extends NivelCumbre
## Cima helada (mundo.md 5 y 16; historia.md, leyenda de Nevisca): la montaña que se ve desde todas partes. El
## sendero sube del Lago de la Cumbre hasta la explanada de hielo de arriba, donde Yutyrano, el rey de los
## tiranos que se tragó el último invierno, duerme guardándolo. Al hablarle despierta y lucha a nivel 30.

## Yutyrano ocupa la explanada (13-17,4-6): se le habla desde abajo o desde los lados.
const PIE_YUTYRANO: Vector2 = Vector2(248, 110)
const CASILLAS_YUTYRANO: Array[Vector2i] = [
	Vector2i(13, 6), Vector2i(14, 6), Vector2i(15, 6), Vector2i(16, 6), Vector2i(17, 6),
	Vector2i(13, 5), Vector2i(17, 5), Vector2i(13, 4), Vector2i(17, 4),
]
const PRESENTACION: Array = [
	"Sobre el hielo duerme un tiranosaurio enorme, blanco de escarcha.",
	"Cada vez que respira, el aire se congela delante de su boca.",
]
const TEXTO_VACIA: String = "La explanada de hielo está vacía. El viento ya no sopla tan frío."

var yutyrano: Legendario


func _ready() -> void:
	super()
	yutyrano = Legendario.poner(self, &"yutyrano", PIE_YUTYRANO, CASILLAS_YUTYRANO, false, PRESENTACION)
	if yutyrano == null:
		for casilla: Vector2i in CASILLAS_YUTYRANO:
			poner_examinable(casilla, TEXTO_VACIA)
