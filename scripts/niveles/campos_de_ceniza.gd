extends NivelVolcan
## Campos de Ceniza (mundo.md 12, mapa 1; historia.md, capítulo 5, escena 1): a la salida de la Forja la tierra
## se vuelve gris. Llueve ceniza fina, hay fumarolas por todas partes y hace un calor que pega. No es un pueblo:
## gente con poca ropa y la piel brillante de aceite va camino de las termas. Tres entrenadores retan de paso:
## el Bañista, la Excursionista y el Guardián de la lava. Tres parches de hierba de ceniza; en el escondido, tras
## las rocas de la izquierda, sale Angusurus, raro. Al fondo, Tova. Al este, las Termas del Vapor.

## Al llegar se apunta para la guía del mapa de mamá.
const BANDERA_LLEGADA: StringName = &"campos_ceniza_alcanzado"
const BANISTA: Array = [&"entrenador_campos_banista", [[&"dracobeast", 25]], {
	"reto": [
		"¡Uf, qué calor! ¿Vienes a las termas? Yo voy tres veces al día.",
		"¿A que no me echas más de veinte años? …Luchemos, que se me pasa el aceite.",
	],
	"vencido": "¡Me has despeinado! Esto me echa cinco años encima.",
	"despues": "Tres baños al día, te digo. Por eso tengo esta piel.",
	"gana": "¿Ves? Juventud pura.",
}]
const EXCURSIONISTA: Array = [&"entrenador_campos_excursionista", [[&"carnivex", 25], [&"arctodus", 26]], {
	"reto": [
		"Dicen que las termas te quitan diez años. Yo llevo dos semanas y ya parezco un niño.",
		"…¿No? A ver si así me ves más joven.",
	],
	"vencido": "Vale, vale. Una arruguita más. Solo una.",
	"despues": "Si ves a los Vapores, diles que dejen sitio en las pozas.",
	"gana": "¡Ja! Con estas piernas, ni la ceniza me alcanza.",
}]
const GUARDIAN: Array = [&"entrenador_campos_guardian", [[&"carnopress", 26]], {
	"reto": "Vigilo las grietas para que nadie se caiga en la lava. Y para que nadie pase sin luchar.",
	"vencido": "Bien. La lava no perdona; yo sí.",
	"despues": "No pises lo que brilla rojo. Aquí abajo, la tierra respira fuego.",
	"gana": "Vuelve cuando tus dinos aguanten el calor.",
}]

const TEXTO_SALIDA_ESTE: String = "El camino sigue hacia las Termas del Vapor: se ve el humo de las pozas. (Próximamente)"
const TEXTO_LETRERO: String = "← Forja de Obsidiana · Termas del Vapor →\nDebajo, alguien escribió: \"¡Rejuvenece!\""
const TEXTO_FUMAROLA: String = "Una fumarola. Sale vapor caliente que huele a huevo podrido."
const TEXTO_GRIETA: String = "Una grieta en el suelo. Abajo, la lava brilla y late como un corazón."
const TEXTO_ARBOL: String = "Un árbol seco, gris de ceniza. No le queda ni una hoja."
const TEXTO_ROCA: String = "Roca volcánica, negra y llena de agujeritos. Todavía está tibia."
## Lo que se mira en el dibujo.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(7, 7): TEXTO_LETRERO,
	Vector2i(4, 6): TEXTO_FUMAROLA,
	Vector2i(5, 6): TEXTO_FUMAROLA,
	Vector2i(16, 5): TEXTO_FUMAROLA,
	Vector2i(17, 5): TEXTO_FUMAROLA,
	Vector2i(23, 8): TEXTO_FUMAROLA,
	Vector2i(24, 8): TEXTO_FUMAROLA,
	Vector2i(8, 17): TEXTO_FUMAROLA,
	Vector2i(9, 17): TEXTO_FUMAROLA,
	Vector2i(19, 7): TEXTO_GRIETA,
	Vector2i(13, 15): TEXTO_GRIETA,
	Vector2i(14, 15): TEXTO_GRIETA,
	Vector2i(9, 5): TEXTO_ARBOL,
	Vector2i(24, 17): TEXTO_ARBOL,
	Vector2i(16, 9): TEXTO_ROCA,
	Vector2i(17, 17): TEXTO_ROCA,
}
## Donde nace el vapor de cada fumarola y donde late cada grieta (píxeles del mapa de 480×320).
const BOCAS_FUMAROLAS: Array[Vector2] = [Vector2(77, 92), Vector2(271, 88), Vector2(383, 128), Vector2(147, 266)]
const GRIETAS_LAVA: Array[Vector2] = [Vector2(323, 118), Vector2(222, 246)]

@onready var banista: Npc = $Entidades/Banista
@onready var excursionista: Npc = $Entidades/Excursionista
@onready var guardian: Npc = $Entidades/Guardian


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	preparar_entrenador(banista, BANISTA)
	preparar_entrenador(excursionista, EXCURSIONISTA)
	preparar_entrenador(guardian, GUARDIAN)
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	for nombre: String in ["SalidaEste", "SalidaEste2"]:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = TEXTO_SALIDA_ESTE
		salida.activa = false
	poner_fumarolas(BOCAS_FUMAROLAS)
	poner_lava(GRIETAS_LAVA)
