extends CasaDD2
## La cabaña del Abuelo Remo, el barquero más viejo de Puerto Junco (historia.md, capítulo 3, escena 1;
## mundo.md 3.6): junto a un nido de juncos con huevos de dino, regala una cría de uno de los dos iniciales que
## el jugador no tiene, a nivel 10. Si el equipo está lleno, la cría va al corral.

const BANDERA_REGALO: StringName = &"regalo_abuelo_remo"
const NIVEL_REGALO: int = 10
const TEXTOS_REGALO: Array[String] = [
	"¡Agua clara, %s! Un dino de tu pueblo me salvó en una crecida.",
	"Llévate uno de estos. Ya están por romper el cascarón.",
]
const TEXTO_SE_UNE: String = "¡%s se une a tu equipo!"
const TEXTO_AL_CORRAL: String = "Tu equipo está lleno: %s se va al corral."
const TEXTO_DESPUES: String = "Cuídalo. Los dinos de la montaña nadan mejor de lo que creen."
const TEXTO_NIDO: String = "Un nido de juncos con huevos de dino. Uno se mueve un poquito."
const TEXTO_NIDO_DESPUES: String = "Quedan huevos en el nido. El Abuelo Remo los vigila de reojo."

const ESCENA_ELEGIR: PackedScene = preload("res://scenes/ui/elegir_inicial.tscn")

@onready var remo: Npc = $Entidades/Remo


func _zona() -> String:
	return "rios"


func _ready() -> void:
	super()
	remo.accion = func(_j: Node) -> void: await hablar_con_remo()
	poner_examinable(Vector2i(7, 3), TEXTO_NIDO_DESPUES if EstadoJuego.bandera(BANDERA_REGALO) else TEXTO_NIDO)


## Los dos iniciales que el jugador no eligió.
static func iniciales_para_regalar() -> Array[StringName]:
	var propio: StringName = EstadoJuego.inicial_del_jugador()
	var otros: Array[StringName] = []
	for id: StringName in EstadoJuego.INICIALES_DD2:
		if id != propio:
			otros.append(id)
	return otros


func hablar_con_remo() -> void:
	if EstadoJuego.bandera(BANDERA_REGALO):
		await remo.decir(TEXTO_DESPUES)
		return
	var trato: String = "chaval" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "chavala"
	await remo.decir([TEXTOS_REGALO[0] % trato, TEXTOS_REGALO[1]])
	var pantalla: ElegirInicial = ESCENA_ELEGIR.instantiate()
	add_child(pantalla)
	var id: StringName = await pantalla.elegir(iniciales_para_regalar())
	pantalla.queue_free()
	var nombre: String = Catalogo.obtener_especie(id).nombre.to_upper()
	var al_corral: bool = dar_cria(id)
	Sonido.efecto(&"se_une")
	await Dialogo.decir(TEXTO_AL_CORRAL % nombre if al_corral else TEXTO_SE_UNE % nombre)
	await remo.decir(TEXTO_DESPUES)


## Da la cría a nivel 10 (al equipo o, si está lleno, al corral). Devuelve true si fue al corral.
static func dar_cria(id: StringName) -> bool:
	EstadoJuego.poner_bandera(BANDERA_REGALO)
	var dino: DinoInstancia = EstadoJuego.crear_dino(id, NIVEL_REGALO)
	EstadoJuego.anotar_capturado(id)
	if EstadoJuego.equipo_lleno():
		EstadoJuego.guardar_en_corral(dino)
		return true
	EstadoJuego.equipo.append(dino)
	return false
