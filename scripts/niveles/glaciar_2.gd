extends PasoGlaciar
## Paso del Glaciar 2 · Sala de los cráneos (mundo.md 8.3; historia.md, escena 9): las ruinas de un refugio de
## la época volcánica y, en la pared, pinturas de humanos y dinos huyendo de la lava (sin texto: solo se ven).
## Los 4 cráneos del dibujo guardan curas de estado y una Hierba Med. Un explorador estudia la sala.

## Los cráneos que ya están en el dibujo del mapa: vacíos, se quedan.
const CRANEOS: Array = [
	[Vector2i(4, 11), Objetos.UNGUENTO, &"craneo_glaciar_2_unguento", true],
	[Vector2i(13, 9), Objetos.HOJA_CALMANTE, &"craneo_glaciar_2_hoja", true],
	[Vector2i(19, 6), Objetos.ANTIDOTO, &"craneo_glaciar_2_antidoto", true],
	[Vector2i(25, 13), Objetos.HIERBA, &"craneo_glaciar_2_hierba", true],
]

## Explorador (mundo.md 8.3): Criolophus 9, Minmetal 9.
const EXPLORADOR: Array = [&"entrenador_glaciar_explorador", [[&"criolophus", 9], [&"minmetal", 9]], {
	"reto": "¡Shh! Estoy estudiando esta sala. …Bueno, un combate rápido.",
	"ultimo": "¡Minmetal! Esto es como picar piedra.",
	"vencido": "Tus dinos conocen el frío mejor que los míos.",
	"despues": "Aquí vivió gente hace muchísimo. Nadie sabe quién.",
	"gana": "Vuelve cuando quieras. Esta sala no se va a ir.",
}]

@onready var explorador: Npc = $Entidades/Explorador


func _ready() -> void:
	super()
	explorador.accion = func(_j: Node) -> void:
		await luchar_entrenador(explorador, EXPLORADOR[0], EXPLORADOR[1], EXPLORADOR[2])
	vigilar(explorador, EXPLORADOR[0])


func _craneos() -> Array:
	return CRANEOS
