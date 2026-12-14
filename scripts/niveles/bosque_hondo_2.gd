extends NivelHondo
## El Bosque Hondo y la niebla (historia.md, escena 7): helechos hasta la cintura a los dos lados del camino y,
## a la derecha, el río que se pierde en una niebla blanca y espesa (la entrada al Bosque encantado, cerrada
## hasta el 6.º líder). La niebla se mueve despacio sobre el agua. Abajo, el ruido del agua: los ríos
## (capítulo 3). Dos entrenadoras: la Niña del bosque junto al camino y la Recolectora junto a la niebla.

const NINA: Array = [&"entrenador_hondo_nina", [[&"veloraz", 14]], {
	"reto": "¡Alto ahí! Este es MI camino. Bueno, de todos. ¡Pero hoy es mío!",
	"vencido": "¡Ay! Mi Veloraz nunca había perdido. Bueno… dos veces. Tres.",
	"despues": "Cuando sea grande voy a cruzar la niebla. ¡Seguro que del otro lado hay dinos que nadie ha visto!",
	"gana": "¡Gané! ¡Gané! Voy a contárselo a todo el bosque.",
}]
const RECOLECTORA: Array = [&"entrenador_hondo_recolectora", [[&"parasiphon", 12], [&"parasiphon", 12]], {
	"reto": "Vengo por setas y me encuentro un forastero. Tendré que luchar por la cesta.",
	"ultimo": "Toca la trompeta, Parasiphon. ¡Que nos oigan!",
	"vencido": "Bueno, las setas no se van a ir a ningún lado.",
	"despues": "Detrás de la niebla dicen que hay un bosque que camina. Nadie entra. Nadie sale.",
	"gana": "Las setas buenas son para quien gana.",
}]
const TEXTO_NIEBLA: String = "Una niebla blanca y espesa tapa el río. No se ve nada al otro lado… y algo cruje, muy lejos."
## La niebla del dibujo (bosque_hondo_2.png), en píxeles del juego: encima, jirones que se mueven despacio.
const NIEBLA: Rect2 = Rect2(372, 70, 120, 160)
const CASILLA_NIEBLA: Vector2i = Vector2i(24, 12)

@onready var nina: Npc = $Entidades/Nina
@onready var recolectora: Npc = $Entidades/Recolectora


func _ready() -> void:
	super()
	preparar_entrenador(nina, NINA)
	preparar_entrenador(recolectora, RECOLECTORA)
	poner_examinable(CASILLA_NIEBLA, TEXTO_NIEBLA)
	_poner_niebla()


## Jirones de niebla blanca (la textura suave de las nubes de AtmosferaNivel) que van y vienen sobre el río y la
## niebla del dibujo, por encima de todo: la entrada al Bosque encantado respira.
func _poner_niebla() -> void:
	var capa: Node2D = Node2D.new()
	capa.name = "Niebla"
	capa.z_index = 6
	add_child(capa)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in 7:
		var jiron: Sprite2D = Sprite2D.new()
		jiron.texture = AtmosferaNivel._obtener_textura_nube(i % AtmosferaNivel.FORMAS_NUBE)
		jiron.modulate = Color(0.94, 0.97, 0.98, rng.randf_range(0.35, 0.55))
		jiron.scale = Vector2(rng.randf_range(0.8, 1.3), rng.randf_range(0.5, 0.8))
		var inicio: Vector2 = Vector2(rng.randf_range(NIEBLA.position.x, NIEBLA.end.x),
			rng.randf_range(NIEBLA.position.y, NIEBLA.end.y))
		jiron.position = inicio
		capa.add_child(jiron)
		var deriva: Vector2 = Vector2(rng.randf_range(-26.0, -14.0), rng.randf_range(-6.0, 6.0))
		var tiempo: float = rng.randf_range(5.0, 8.0)
		var tween: Tween = create_tween().set_loops()
		tween.tween_property(jiron, "position", inicio + deriva, tiempo).set_trans(Tween.TRANS_SINE)
		tween.parallel().tween_property(jiron, "modulate:a", jiron.modulate.a * 0.5, tiempo).set_trans(Tween.TRANS_SINE)
		tween.tween_property(jiron, "position", inicio, tiempo).set_trans(Tween.TRANS_SINE)
		tween.parallel().tween_property(jiron, "modulate:a", jiron.modulate.a, tiempo).set_trans(Tween.TRANS_SINE)
