extends NivelVolcan
## Cráter de Tova (mundo.md 5 y 12; historia.md, escena 8 y leyenda de Ceniza Vieja): en lo alto del volcán, un lago
## de lava entre paredes de roca negra. Una calzada lleva a la isla de las piedras talladas. En la lava del oeste nada
## Lavasuchus, el cocodrilo de fuego que mantiene dormido a Tova: se le ve medio hundido, respirando. Al hablarle
## despierta y lucha a nivel 30 (Legendario).

## Los pies de Lavasuchus en la lava (píxeles del mapa) y las casillas desde las que se le habla (la orilla oeste de
## la isla mira a ellas).
const PIE_LAVASUCHUS: Vector2 = Vector2(100, 150)
const CASILLAS_LAVASUCHUS: Array[Vector2i] = [Vector2i(9, 7), Vector2i(9, 8), Vector2i(9, 9)]
## Lo que queda bajo la lava: se ve solo el lomo y la cabeza.
const HUNDIDO: float = 14.0
const PRESENTACION: Array = [
	"En la lava, junto a la isla, flota algo que parece una roca… y respira.",
	"Un cocodrilo enorme, rojo por dentro, nada despacio en el fuego.",
]
const TEXTO_VACIO: String = "La lava burbujea tranquila. Ya no nada nada en ella… Tova sigue dormida."
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(13, 6): "Una piedra tallada con dibujos de un cocodrilo que nada entre llamas.",
	Vector2i(16, 6): "Una piedra tallada. Alguien dejó a sus pies un collar de dientes.",
	Vector2i(11, 6): "Una piedra tallada, negra y lisa. Está caliente.",
	Vector2i(18, 7): "Una piedra tallada. Tiene grabada una montaña que escupe fuego.",
	Vector2i(17, 8): "Una piedra tallada, más baja que las otras. La lava la ha ido comiendo.",
	Vector2i(12, 8): "Una piedra tallada. Las marcas parecen olas.",
}
const LAVA: Array[Vector2] = [
	Vector2(80, 120), Vector2(140, 70), Vector2(330, 60), Vector2(390, 130), Vector2(150, 190), Vector2(330, 190),
]
const BOCAS: Array[Vector2] = [Vector2(98, 196), Vector2(150, 60), Vector2(355, 75), Vector2(392, 175)]

var lavasuchus: Legendario


func _ready() -> void:
	super()
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	poner_lava(LAVA)
	poner_fumarolas(BOCAS)
	lavasuchus = Legendario.poner(self, &"lavasuchus", PIE_LAVASUCHUS, CASILLAS_LAVASUCHUS, true, PRESENTACION)
	if lavasuchus == null:
		for casilla: Vector2i in CASILLAS_LAVASUCHUS:
			poner_examinable(casilla, TEXTO_VACIO)
		return
	if lavasuchus.pose == null:   # sin el dibujo sumergido: el de combate, recortado
		_nadar()


func _escenario_combate() -> String:
	return "crater"


## Medio hundido en la lava: se recorta la parte de abajo y se mece despacio, de un lado a otro.
func _nadar() -> void:
	var cuerpo: Sprite2D = lavasuchus.cuerpo
	var tamano: Vector2 = cuerpo.texture.get_size()
	cuerpo.region_enabled = true
	cuerpo.region_rect = Rect2(0, 0, tamano.x, tamano.y - HUNDIDO)
	cuerpo.offset.y = -(tamano.y - HUNDIDO)
	var mece: Tween = lavasuchus.create_tween().set_loops()
	mece.tween_property(lavasuchus, "position:x", PIE_LAVASUCHUS.x + 3.0, 2.2).set_trans(Tween.TRANS_SINE)
	mece.tween_property(lavasuchus, "position:x", PIE_LAVASUCHUS.x - 3.0, 2.2).set_trans(Tween.TRANS_SINE)
