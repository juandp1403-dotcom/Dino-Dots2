extends NivelRio
## Boca del Gran Lago (entre el Río Grande y el Pantano Relámpago): el río baja del Río Grande y se abre en un
## remanso. A la derecha, el canal del manglar sigue hacia el pantano. A la izquierda, el Gran Lago y, lejos, la
## pirámide de Gigantopitlán: los guardianes cierran la boca con dos canoas y cuerdas entre postes, y no dejan
## pasar a nadie hasta que se vence al 6.º líder (mundo.md 5: «Los guardianes no dejan pasar hasta el 6.º líder»).
## Entonces quitan la cuerda del medio (10,11) y se puede ir en dino de Agua hasta la pirámide.

const BANDERA_SANTUARIOS: StringName = &"santuarios_abiertos"
const RUTA_ABIERTO: String = "res://assets/sprites/mapas/boca_gran_lago_abierto.png"

## La cuerda del medio, entre las dos canoas: la única casilla por la que se pasa al lago.
const CASILLA_PUERTA: Vector2i = Vector2i(10, 11)
## Las puntas de las canoas y los postes que dan al remanso: desde ahí se habla con los guardianes.
const CASILLAS_BARRERA: Array[Vector2i] = [Vector2i(10, 9), Vector2i(10, 10), Vector2i(10, 12), Vector2i(10, 13)]

const TEXTO_CERRADO: Array = [
	"¡Agua clara! Alto ahí.",
	"Más allá está la pirámide de Gigantopitlán. Nadie cruza si no ha demostrado que es fuerte de verdad.",
	"Vuelve cuando hayas vencido a seis líderes.",
]
const TEXTO_ABRIR: Array = [
	"¡Agua clara! …Seis líderes. Se nota en cómo te miran tus dinos.",
	"Los guardianes de la pirámide ya saben que vienes. Pasa.",
]
const TEXTO_JAGUAR: String = "En la pirámide te esperan cuatro guardianes, uno detrás de otro. Y no hay tiempo para curarse entre medias."
const TEXTO_AGUILA: String = "El Gran Lago es hondo. Si se te cansa el dino, vuelve al pantano a descansar."

const TEXTO_LETRERO: String = "Norte: Río Grande · Este: Pantano Relámpago · Oeste: Gran Lago (paso de los guardianes)"
const TEXTO_PIRAMIDE: String = "A lo lejos, en medio del Gran Lago, una pirámide de piedra escalonada."
const TEXTO_CANOA: String = "Canoas largas de madera, amarradas a los postes. Las antorchas no se apagan nunca."

@onready var guardian_norte: Npc = $Entidades/GuardianNorte
@onready var guardian_sur: Npc = $Entidades/GuardianSur


func _ready() -> void:
	super()
	poner_examinable(Vector2i(13, 16), TEXTO_LETRERO)
	poner_examinable(Vector2i(13, 17), TEXTO_LETRERO)
	poner_examinable(Vector2i(1, 3), TEXTO_PIRAMIDE)
	# Las canoas se miran desde el agua de entre ellas (cuando ya se puede pasar).
	poner_examinable(Vector2i(6, 10), TEXTO_CANOA)
	poner_examinable(Vector2i(6, 12), TEXTO_CANOA)
	guardian_norte.accion = func(_j: Node) -> void: await guardian_norte.decir(TEXTO_JAGUAR if abierto() else TEXTO_CERRADO)
	guardian_sur.accion = func(_j: Node) -> void: await guardian_sur.decir(TEXTO_AGUILA if abierto() else TEXTO_CERRADO)
	# La cuerda del medio solo se revisa mientras está puesta: abierta, un Interactuable ahí taparía el paso.
	for casilla: Vector2i in CASILLAS_BARRERA + ([] if abierto() else [CASILLA_PUERTA]):
		var barrera: Interactuable = _interactuable_en(casilla, "Barrera_%d_%d" % [casilla.x, casilla.y])
		barrera.accion = func(_j: Node) -> void: await hablar_en_la_barrera()
	if abierto():
		_abrir_paso()
	else:
		_cerrar_paso()


func abierto() -> bool:
	return EstadoJuego.bandera(BANDERA_SANTUARIOS)


## Antes del 6.º líder, la cuerda del medio es un muro; después, agua libre y el fondo sin la cuerda.
func _cerrar_paso() -> void:
	var obstaculos: TileMapLayer = $Obstaculos as TileMapLayer
	var muro: Vector2i = Vector2i.ZERO
	obstaculos.set_cell(CASILLA_PUERTA, obstaculos.get_cell_source_id(muro), obstaculos.get_cell_atlas_coords(muro))


func _abrir_paso() -> void:
	($Obstaculos as TileMapLayer).erase_cell(CASILLA_PUERTA)
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo != null:
		fondo.texture = TexturaHD.cargar(RUTA_ABIERTO)
		TexturaHD.filtrar(fondo)


func paso_abierto() -> bool:
	return ($Obstaculos as TileMapLayer).get_cell_source_id(CASILLA_PUERTA) == -1 \
			and not has_node("Entidades/Barrera_%d_%d" % [CASILLA_PUERTA.x, CASILLA_PUERTA.y])


func hablar_en_la_barrera() -> void:
	await guardian_norte.decir(TEXTO_ABRIR if abierto() else TEXTO_CERRADO)
