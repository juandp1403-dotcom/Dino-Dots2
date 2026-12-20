extends NivelDD2
## La cueva del jugador en Velecium (mundo.md 8.1; historia.md, escena 5). La partida empieza aquí,
## junto a la cama. La madre cura al equipo y es el sitio al que se vuelve al perder, hasta conocer a
## Rufina. La primera vez que el jugador vuelve con su dino, le da el Mapa.

const TEXTO_ANTES: String = "Buenos días. El profesor Farmsworth te espera en su tienda grande, junto a la hoguera."
const TEXTOS_MAPA_CHICO: Array[String] = [
	"Vaya, sí que estás entusiasmado.",
	"Toma, mi campeón.",
	"Con esto sabrás en qué parte del mundo estás. Cuídalo.",
]
const TEXTOS_MAPA_CHICA: Array[String] = [
	"Vaya, sí que estás entusiasmada.",
	"Toma, mi campeona.",
	"Con esto sabrás en qué parte del mundo estás. Cuídalo.",
]
const TEXTO_RECIBE_MAPA: String = "¡Recibiste el MAPA!"
const TEXTO_SIGUIENTES: String = "Los Tizones… Ten cuidado ahí fuera. Y vuelve antes de que se apague el fuego."
## Después de la vuelta a casa (Hito 28; historia.md, capítulo 5, escena 7).
const TEXTO_ESPEJISMO: String = "Pueblo Espejismo está entre los volcanes, tras la cueva de los cristales de Ciudad Ceniza. Lleva los premios de todos los líderes."
const PUNTO_JUNTO_MADRE: StringName = &"JuntoMadre"
const CASILLA_FOGATA: Vector2 = Vector2(10, 5)

## Postgame: el mundo es libre; los líderes esperan revancha y Sekita, si ganó, sigue en la cima.
const TEXTOS_POSTGAME: Array[String] = ["Me gusta cómo te queda la ropa de Espejismo. Pareces de allí.",
		"Dicen que los líderes andan buscándote. Que quieren la revancha… con todo.",
		"Ve, pero vuelve a cenar. Descansa un poco antes."]

@onready var madre: Npc = $Entidades/Madre


func _ready() -> void:
	super()
	Sonido.ambiente(&"")   # dentro de la cueva no se oye el viento
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	atmosfera.sombras_nubes = false
	atmosfera.particulas_activas = false
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.TUNDRA, Rect2(Vector2.ZERO, Vector2(240, 160)))
	atmosfera.agregar_luz_fuego(CASILLA_FOGATA * Jugador.TAM_CASILLA, 18.0)
	madre.accion = _hablar_madre
	if EstadoJuego.traje_espejismo():
		madre.textura = load("res://assets/sprites/personajes/madre_espejismo.png")
		madre.sprite.texture = madre.textura
		TexturaHD.usar_hd(madre.sprite)
	# Mientras llama con señales de humo, la madre está fuera, en la hoguera del pueblo (velecium.gd).
	if EstadoJuego.bandera(&"senales_de_humo_vistas") and not EstadoJuego.bandera(&"vuelta_a_casa"):
		madre.visible = false
		madre.process_mode = Node.PROCESS_MODE_DISABLED
		madre.colocar(Vector2i(-4, -4), Vector2i.DOWN)
	recibir_derrotado(madre)


func _hablar_madre(_jugador: Node) -> void:
	if EstadoJuego.equipo.is_empty():
		await madre.decir(TEXTO_ANTES)
		return
	if not EstadoJuego.bandera(EstadoJuego.BANDERA_MAPA_DE_MADRE):
		var textos: Array[String] = TEXTOS_MAPA_CHICO if EstadoJuego.personaje_visible() == EstadoJuego.PERSONAJE_HOMBRE else TEXTOS_MAPA_CHICA
		await madre.mostrar_emote(&"corazon", 0.8)
		await madre.decir(textos.slice(0, 2))
		EstadoJuego.poner_bandera(EstadoJuego.BANDERA_MAPA_DE_MADRE)
		EstadoJuego.agregar_objeto(Objetos.MAPA)
		Sonido.efecto(&"objeto")
		await Dialogo.decir(TEXTO_RECIBE_MAPA)
		await madre.decir(textos[2])
	elif EstadoJuego.traje_espejismo():
		await madre.decir(TEXTOS_POSTGAME)
	elif EstadoJuego.bandera(&"vuelta_a_casa"):
		await madre.decir(TEXTO_ESPEJISMO)
	else:
		await madre.decir(TEXTO_SIGUIENTES)
	await curar()


## La madre deja descansar al equipo: queda apuntado como sitio de curación.
func curar() -> void:
	var curacion: Curacion = Curacion.new()
	add_child(curacion)
	await curacion.curar()
	curacion.queue_free()
	apuntar_curacion(PUNTO_JUNTO_MADRE)
