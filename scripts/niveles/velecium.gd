extends NivelDD2
## Mapa 1 · Pueblo Velecium, la ladera nevada (mundo.md 8.1; historia.md, escenas 1 y 5).
## El tipo raro espera al jugador a la salida de su cueva. El vecino no deja bajar a la tundra sin un
## dino. La hoguera del pueblo está casi apagada: los Tizones se llevaron la leña.

const TEXTOS_TIPO_RARO_CHICO: Array[String] = [
	"¡Venga, tonto! ¿A que hasta ahora sales?",
	"Jajajaja, yo ya tengo 3 dinos. Espabila.",
	"Ve a buscar al profesor Farmsworth, él te enseñará lo que necesitas.",
]
const TEXTOS_TIPO_RARO_CHICA: Array[String] = [
	"¡Venga, tonta! ¿A que hasta ahora sales?",
	"Jajajaja, yo ya tengo 3 dinos. Espabila.",
	"Ve a buscar al profesor Farmsworth, él te enseñará lo que necesitas.",
]
## personajes.md, NPC de la tundra. La vecina cambia de frase cuando el jugador ya tiene su dino
## (historia.md, escena 5: "Velecium sin fuego").
const TEXTO_VECINA_ANTES: String = "La hoguera apenas da calor. Ve a ver al profesor, criatura, que te espera."
const TEXTO_VECINA: String = "Se llevaron la leña otra vez. Esta noche toca frío."
const TEXTO_NINO: String = "¡Cuando sea mayor tendré cien dinos!"
const TEXTO_VECINO_BLOQUEA: String = "¡No bajes sin un dino, la tundra es peligrosa!"
const TEXTO_VECINO_DESPUES: String = "Ya tienes dino. Abajo está el Deshielo: cuidado con la hierba alta."
const TEXTO_SALIDA_BLOQUEADA: String = "El vecino no te deja pasar: «¡No bajes sin un dino, la tundra es peligrosa!»"
## La tienda del profesor tiene la puerta en (20-21,12); el tipo raro se va por el camino del sur.
const RUTA_TIPO_RARO: Array[Vector2i] = [Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN,
		Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN]
const CASILLA_HOGUERA: Vector2 = Vector2(15, 11)
const CASILLA_VECINO_APARTADO: Vector2i = Vector2i(16, 18)

@onready var tipo_raro: Npc = $Entidades/TipoRaro
@onready var vecina: Npc = $Entidades/VecinaTejedora
@onready var nino: Npc = $Entidades/NinoConMocos
@onready var vecino: Npc = $Entidades/VecinoSalida


func _ready() -> void:
	super()
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.TUNDRA, Rect2(Vector2.ZERO, Vector2(480, 320)))
	# La hoguera casi apagada: una luz pequeña y débil.
	atmosfera.agregar_luz_fuego(CASILLA_HOGUERA * Jugador.TAM_CASILLA, 14.0)
	nino.textos = PackedStringArray([TEXTO_NINO])
	vecina.accion = _hablar_vecina
	vecino.accion = _hablar_vecino
	tipo_raro.accion = func(_j: Node) -> void: await tipo_raro.decir(_textos_tipo_raro().slice(1))
	_actualizar()
	if not EstadoJuego.bandera(EstadoJuego.BANDERA_TIPO_RARO_VELECIUM):
		_escena_tipo_raro()
	else:
		_quitar(tipo_raro)


func _actualizar() -> void:
	var con_dino: bool = EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO)
	for nombre: String in ["SalidaSur", "SalidaSur2"]:
		var salida: Salida = $Salidas.get_node(nombre) as Salida
		salida.activa = con_dino
		salida.mensaje_bloqueada = TEXTO_SALIDA_BLOQUEADA
	if con_dino:
		vecino.colocar(CASILLA_VECINO_APARTADO, Vector2i.LEFT)


## Escena 1: el jugador sale de su cueva y el tipo raro se burla de él.
func _escena_tipo_raro() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await tipo_raro.mostrar_emote(&"!", 0.7)
	await tipo_raro.decir(_textos_tipo_raro())
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_TIPO_RARO_VELECIUM)
	await tipo_raro.seguir_ruta(RUTA_TIPO_RARO, true)
	_quitar(tipo_raro)
	jugador.bloqueado = false


func _textos_tipo_raro() -> Array[String]:
	return TEXTOS_TIPO_RARO_CHICO if EstadoJuego.personaje_visible() == EstadoJuego.PERSONAJE_HOMBRE else TEXTOS_TIPO_RARO_CHICA


func _hablar_vecina(_jugador: Node) -> void:
	await vecina.decir(TEXTO_VECINA if EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO) else TEXTO_VECINA_ANTES)


func _hablar_vecino(_jugador: Node) -> void:
	await vecino.decir(TEXTO_VECINO_DESPUES if EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO) else TEXTO_VECINO_BLOQUEA)


## Saca al NPC del mapa (sin colisión ni dibujo).
func _quitar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)
