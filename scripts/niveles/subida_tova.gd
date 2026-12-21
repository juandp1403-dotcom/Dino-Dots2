extends NivelVolcan
## Subida a Tova (mundo.md 12, mapa 5; historia.md, capítulo 5, escena 8): el camino opcional desde Ciudad Ceniza
## hasta el cráter, en zigzag entre ríos de lava y bajo un cielo rojo; no es un pueblo. Vigilan dos guardianes de
## la lava y un explorador. En el último refugio, arriba a la derecha, vive Ceniza Vieja, la sabia de Tova, que
## cuenta la leyenda de Lavasuchus (historia.md, leyendas de los sabios). Arriba, entre dos rocas, se sale al cráter.

const BANDERA_LLEGADA: StringName = &"tova_alcanzada"

## Entrenadores de la subida (mundo.md 12, mapa 5): [bandera, equipo, textos].
const GUARDIAN_1: Array = [&"tova_guardian_1", [[&"dracobeast", 28], [&"pyrobeast", 29]], {
	"reto": "Nadie sube a Tova sin que la tribu lo vea. Y yo soy la tribu.",
	"ultimo": "¡Pyrobeast, que arda el camino!",
	"vencido": "Pasa. Pero no digas que no te avisé.",
	"despues": "Más arriba el suelo quema a través de las sandalias. Pisa donde pisan los demás.",
	"gana": "Baja y piénsalo bien. Tova no tiene prisa.",
}]
const GUARDIAN_2: Array = [&"tova_guardian_2", [[&"arctodus", 28], [&"angusurus", 29]], {
	"reto": "¿Oyes eso? Es Tova respirando. Y ahora me vas a oír a mí.",
	"ultimo": "¡Angusurus, aguanta como aguanta la roca!",
	"vencido": "Tienes los pies firmes. Eso aquí vale más que un trofeo.",
	"despues": "La parte de hierba gris es buena para los dinos de fuego. Les gusta la ceniza caliente.",
	"gana": "La roca siempre gana. Vuelve cuando seas roca.",
}]
const EXPLORADOR: Array = [&"tova_explorador", [[&"carnopress", 29], [&"meganflow", 29]], {
	"reto": "¡Llevo tres días intentando llegar al cráter! Necesito desahogarme.",
	"ultimo": "¡Meganflow, como una ola de lava!",
	"vencido": "Ni subir ni ganar. Hoy no es mi día.",
	"despues": "Dicen que en el cráter algo nada en la lava. Yo no lo he visto. Todavía.",
	"gana": "¡Ja! Algo me sale bien en esta montaña.",
}]

## Ceniza Vieja (historia.md, leyendas de los sabios; personajes.md, sabia de Tova).
const BANDERA_LEYENDA: StringName = &"leyenda_ceniza_vieja_oida"
const LEYENDA: Array = [
	"…No te asustes de la máscara. Asústate de lo que refleja.",
	"Tova no está muerta. Duerme.",
	"Abajo, en su corazón, nada un cocodrilo de fuego.",
	"Mientras él nade, Tova sueña.",
	"Si un día deja de nadar… correremos todos.",
]
const DESPUES: Array = [
	"El cráter está ahí arriba, entre las dos rocas.",
	"Si lo despiertas, que sea porque sabes lo que haces.",
]
const DESPUES_ATRAPADO: String = "Ya no nada. Va contigo. …Más te vale cuidarlo: lleva un volcán dormido dentro."

const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(23, 6): "La fogata de Ceniza Vieja. Arde sin leña: le basta el calor que sube de la roca.",
	Vector2i(24, 5): "El refugio de piedra negra, con techo de pieles. Dentro solo hay una estera y muchas máscaras.",
	Vector2i(21, 6): "Cajas de madera llenas de piedras de obsidiana pulida.",
	Vector2i(25, 6): "Cántaros de barro. Uno huele a hierbas; otro, a azufre.",
	Vector2i(25, 7): "Una caja de madera. Tiene grabado un cocodrilo.",
	Vector2i(16, 3): "Una antorcha clavada en la roca. Marca el camino al cráter.",
	Vector2i(19, 9): "Una antorcha clavada en la roca. Marca el camino al refugio.",
	Vector2i(11, 14): "Una antorcha clavada en la roca. La llama se inclina hacia la cima.",
	Vector2i(8, 11): "Una antorcha clavada en la roca. La llama se inclina hacia la cima.",
}
const TEXTO_SALIDA_CRATER: String = "Entre las dos rocas, el aire tiembla de calor: ahí empieza el cráter."

## Grietas y ríos de lava que laten (píxeles del mapa de 480×320) y las bocas que echan humo.
const LAVA: Array[Vector2] = [
	Vector2(60, 120), Vector2(170, 160), Vector2(250, 135), Vector2(330, 120), Vector2(380, 265), Vector2(250, 300),
]
const BOCAS: Array[Vector2] = [Vector2(78, 18), Vector2(392, 18), Vector2(236, 22)]

@onready var guardian_1: Npc = $Entidades/Guardian1
@onready var guardian_2: Npc = $Entidades/Guardian2
@onready var explorador: Npc = $Entidades/Explorador
@onready var ceniza_vieja: Npc = $Entidades/CenizaVieja


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	preparar_entrenador(guardian_1, GUARDIAN_1)
	preparar_entrenador(guardian_2, GUARDIAN_2)
	preparar_entrenador(explorador, EXPLORADOR)
	ceniza_vieja.accion = func(_j: Node) -> void: await hablar_ceniza_vieja()
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	poner_lava(LAVA)
	poner_fumarolas(BOCAS)


func hablar_ceniza_vieja() -> void:
	if not EstadoJuego.bandera(BANDERA_LEYENDA):
		await ceniza_vieja.decir(LEYENDA)
		EstadoJuego.poner_bandera(BANDERA_LEYENDA)
	elif EstadoJuego.bandera(Legendario.bandera_de(&"lavasuchus")):
		await ceniza_vieja.decir(DESPUES_ATRAPADO)
	else:
		await ceniza_vieja.decir(DESPUES)
