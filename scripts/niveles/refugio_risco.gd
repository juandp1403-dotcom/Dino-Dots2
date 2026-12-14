extends NivelLadera
## Refugio del Risco (mundo.md 9, mapa 2; historia.md, escena 4): el pueblo de la tribu del Cielo, en la pared
## de la montaña. Cuevas con cortinas de lana, puentes de cuerda y, arriba, las repisas de los nidos tapadas por
## los huertos de las Terrazas. Rufina y Harry (versión ladera) en sus tiendas de lana. A la derecha se ve por
## primera vez la montaña de la cima helada. La escalera de la pared sube a lo alto del Risco (Terrón y Aira);
## la de la derecha baja hacia el Bosque Hondo (se abre al vencer a Aira).

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"

const PRESENTACION_RUFINA: String = "Aquí arriba el aire es fino, criatura. Siéntate, que tus dinos respiren."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Lana caliente, un caldo de hierbas…",
	"¡Listo! Con el viento de aquí, se recuperan volando.",
]
const TEXTO_RUFINA_ADIOS: String = "Cuidado con el borde, que aquí sopla fuerte."
const PRESENTACION_HARRY: String = "¡Hasta aquí he subido la mercancía! A lomos de Brontopress, eso sí."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "¡Que el viento te empuje cuesta arriba!"
## objetos.md, la tienda de Harry antes del 3.er líder (lo que ya existe en el juego).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

## Bandera de risco_cima.gd: las Terrazas y las Raíces ya plantan la Semilla juntas y los nidos están libres.
const BANDERA_SEMILLA_JUNTOS: StringName = &"semilla_juntos"
const TEXTO_NINO_NIDOS: String = "Los Pterocatcher no pueden aterrizar. ¡Han plantado coles en su nido!"
const TEXTO_NINO_LIBRES: String = "¡Han quitado las coles! ¡Los Pterocatcher ya vuelven a sus nidos!"
const TEXTOS_TEJEDORA: Array[String] = [
	"Los puentes de cuerda los tejo yo. Aguantan hasta a un Mamuthus… creo.",
	"Aira dice que para volar primero hay que saber caer. Yo prefiero mis cuerdas.",
]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry


const TEXTO_HONDO_CERRADO: String = "Los escalones bajan hacia un bosque muy oscuro. Primero, la tribu del Cielo: Aira espera arriba."


func _ready() -> void:
	super()
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	var libres: bool = EstadoJuego.bandera(BANDERA_SEMILLA_JUNTOS)
	($Entidades/Nino as Npc).textos = PackedStringArray([TEXTO_NINO_LIBRES if libres else TEXTO_NINO_NIDOS])
	($Entidades/Tejedora as Npc).textos = PackedStringArray(TEXTOS_TEJEDORA)
	# Al Bosque Hondo se baja después de vencer a Aira (ella misma lo señala al dar la Pluma de viento).
	var hondo: Salida = $Salidas/SalidaEste
	hondo.activa = EstadoJuego.bandera(&"lider_aira_vencida")
	hondo.mensaje_bloqueada = TEXTO_HONDO_CERRADO
	recibir_derrotado(rufina)
