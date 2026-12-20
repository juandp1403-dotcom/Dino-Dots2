extends NivelEspejismo
## Camino alto (mundo.md 13, mapa 2; historia.md, capítulo 6, escena 3): la senda que sube por dentro de la cueva de
## Pueblo Espejismo, entre cristales cada vez más grandes. Se entra por el túnel de abajo a la izquierda y se sale
## arriba en el centro, a la cima de las gemas. Las gemas brillan más a cada paso que se sube y, cerca de la cima,
## se oye un eco: «…caerán en caos…». Dos Guardianes de las gemas vigilan el camino; en los parches de cristales
## salen Ankylomaza, Stygiferro, Glacitaurus y Argelenken.

const BANDERA_LLEGADA: StringName = &"camino_alto_alcanzado"
const BANDERA_ECO: StringName = &"eco_del_espejismo_oido"
## Desde esta fila hacia arriba se oye el eco (la última subida, junto al parche de arriba).
const FILA_ECO: int = 6
const TEXTOS_ECO: Array[String] = [
	"(Un eco baja por la cueva, de muy arriba…)",
	"«…caerán… en caos…»",
]
const TEXTO_CIMA_CERRADA: String = "Arriba se ve el cielo, y una luz roja que tiembla. (Próximamente)"

const GUARDIAN: Array = [&"guardian_gemas", [[&"ankylomaza", 29], [&"stygiferro", 29]], {
	"reto": "Ocho premios en una mochila… Las piedras no mienten. Pero yo tengo que ver si tú tampoco.",
	"vencido": "No mientes. Sube.",
	"despues": "Más arriba, las gemas ya no se apagan nunca. Ni de día.",
	"gana": "Baja, descansa y vuelve. Las gemas esperan; llevan miles de años esperando.",
}]
const GUARDIANA: Array = [&"guardiana_gemas", [[&"glacitaurus", 29], [&"argelenken", 30]], {
	"reto": "Nadie sube desde hace mucho. Si quieres ser el primero, pasa primero por mí.",
	"vencido": "Tus dinos brillan como las gemas de arriba.",
	"despues": "Si oyes la voz, no le contestes. Solo sigue subiendo.",
	"gana": "Las gemas no se dejan ver por cualquiera. Vuelve más fuerte.",
}]

const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(8, 4): "Un cristal rojo más alto que una casa. Por dentro parece que corre sangre… o lava.",
	Vector2i(12, 4): "Un cristal azul enorme. Al tocarlo suena como una campana, muy lejos.",
	Vector2i(12, 6): "Un cristal verde pequeño. Le han atado una cinta de cuentas.",
	Vector2i(15, 14): "Un racimo de cristales morados. Brillan más cuando te acercas.",
	Vector2i(10, 5): "Un cristal rojo pequeño entre las flores de piedra.",
	Vector2i(6, 15): "Un farol de aceite. Alguien lo enciende cada día, aunque nadie suba.",
	Vector2i(13, 17): "Un cristal morado, frío como el hielo.",
}

## Las gemas grandes (píxeles del mapa de 480×320) y su color; su brillo crece cuanto más arriba está el jugador.
const GEMAS: Array[Array] = [
	[Vector2(131, 60), ROJO], [Vector2(192, 60), AZUL], [Vector2(296, 60), MORADO], [Vector2(384, 85), VERDE],
	[Vector2(104, 80), VERDE], [Vector2(42, 110), ROJO], [Vector2(31, 145), MORADO], [Vector2(318, 160), AZUL],
	[Vector2(208, 166), ROJO], [Vector2(354, 180), MORADO], [Vector2(384, 195), VERDE], [Vector2(240, 228), MORADO],
	[Vector2(192, 248), AZUL], [Vector2(408, 243), MORADO], [Vector2(445, 248), ROJO], [Vector2(45, 285), ROJO],
	[Vector2(312, 290), ROJO], [Vector2(450, 290), AZUL], [Vector2(230, 278), MORADO], [Vector2(338, 270), VERDE],
]
## El brillo de las gemas va de BRILLO_ABAJO (en el túnel) a BRILLO_ARRIBA (junto a la salida de la cima).
const BRILLO_ABAJO: float = 0.35
const BRILLO_ARRIBA: float = 1.0

@onready var guardian: Npc = $Entidades/Guardian
@onready var guardiana: Npc = $Entidades/Guardiana

var _gemas: Node2D


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	preparar_entrenador(guardian, GUARDIAN)
	preparar_entrenador(guardiana, GUARDIANA)
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	_gemas = Node2D.new()
	_gemas.name = "Gemas"
	_sobre_el_fondo(_gemas)
	poner_gemas(GEMAS, _gemas)
	var cima: Salida = get_node("Salidas/SalidaCima")
	cima.mensaje_bloqueada = TEXTO_CIMA_CERRADA
	cima.activa = false
	_avivar_gemas()


func _al_terminar_paso(casilla: Vector2i) -> void:
	_avivar_gemas()
	if casilla.y <= FILA_ECO and not EstadoJuego.bandera(BANDERA_ECO) and not jugador.bloqueado:
		EstadoJuego.poner_bandera(BANDERA_ECO)
		jugador.bloqueado = true
		await Dialogo.decir(TEXTOS_ECO)
		jugador.bloqueado = false
		return
	await super(casilla)


## Cuanto más arriba, más brillan las gemas: de la fila del túnel (abajo) a la de la cima (arriba).
func brillo_gemas() -> float:
	var arriba: float = 1.0 - clampf((float(jugador.casilla.y) - 2.0) / 14.0, 0.0, 1.0)
	return lerpf(BRILLO_ABAJO, BRILLO_ARRIBA, arriba)


func _avivar_gemas() -> void:
	if _gemas == null or jugador == null:
		return
	var tween: Tween = create_tween()
	tween.tween_property(_gemas, "modulate:a", brillo_gemas(), 0.4).set_trans(Tween.TRANS_SINE)
