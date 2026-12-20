extends NivelVolcan
## Risco de las Fumarolas (mundo.md 12, mapa 3; historia.md, capítulo 5, escena 4): subida en terrazas entre
## columnas de vapor; no es un pueblo. Las fumarolas lanzan aire caliente hacia arriba y los dinos voladores
## juegan en esas corrientes. Por el camino vigilan el Domador del viento, el Vigía de las fumarolas y una
## Bañista. Arriba de todo, en la meseta de las banderas, Céfira, la domadora del viento, lucha si se lo pides y
## regala una Raíz vigorosa. Abajo a la izquierda se baja a las Termas; arriba a la derecha, a Ciudad Ceniza.

## Al llegar se apunta para la guía del mapa de mamá.
const BANDERA_LLEGADA: StringName = &"risco_alcanzado"
const TEXTO_SALIDA_NORTE: String = "La escalera sigue subiendo hacia Ciudad Ceniza. (Próximamente)"

## Entrenadores del risco (mundo.md 12, mapa 3): [bandera, equipo, textos].
const DOMADOR: Array = [&"risco_domador", [[&"argelenken", 27]], {
	"reto": "¡Quieto! Estoy esperando la corriente buena. …Bah, ya se fue. Luchemos.",
	"vencido": "Me tumbaste sin viento a favor. Eso es nivel.",
	"despues": "Si saltas justo cuando sopla la fumarola, subes un palmo. Lo tengo medido.",
	"gana": "El viento estaba conmigo. Siempre lo está.",
}]
const VIGIA: Array = [&"risco_vigia", [[&"hieratorei", 26], [&"titanis", 27]], {
	"reto": "Llevo treinta años mirando estas fumarolas. Tú eres más fácil de leer.",
	"ultimo": "Titanis, sopla el vapor del norte. Ya sabes qué hacer.",
	"vencido": "Hum. Ese no lo vi venir. Y yo lo veo venir todo.",
	"despues": "Cuando el vapor sale negro, Tova está de mal humor. Hoy sale blanco. Buena señal.",
	"gana": "Lo vi venir. Desde la primera fumarola.",
}]
const BANISTA: Array = [&"risco_banista", [[&"arctodus", 27]], {
	"reto": "Aquí arriba el vapor es gratis y no hay cola. ¡No me lo estropees!",
	"vencido": "Ay, ya me sudó la pintura de la cara.",
	"despues": "Abajo hay pozas, sí. Pero aquí tienes vistas y vapor. Lo mejor de los dos mundos.",
	"gana": "¡Ja! Ahora, a secarme al aire caliente.",
}]

## Céfira, la domadora del viento (historia.md, capítulo 5, escena 4): combate opcional en el aire.
const NOMBRE_CEFIRA: String = "Céfira"
const BANDERA_CEFIRA: StringName = &"risco_cefira_vencida"
const BANDERA_RAIZ: StringName = &"risco_cefira_raiz"
const CEFIRA_EQUIPO: Array = [[&"hieratorei", 28], [&"argelenken", 29]]
const CEFIRA_SALUDO: Array[String] = [
	"¿Ves cómo suben? El aire caliente los lleva. Solo hay que dejarse llevar.",
	"Ya sabes volar, ¿eh? A ver si sabes luchar en el aire.",
]
const CEFIRA_PREGUNTA: String = "¿Luchamos aquí arriba?"
const CEFIRA_NO: String = "Cuando quieras. El viento no tiene prisa."
const CEFIRA_TEXTOS: Dictionary = {
	"reto": "¡Pues arriba! Que no te tiemblen las rodillas.",
	"ultimo": "¡Argelenken, a la corriente! ¡Sube y cae!",
	"vencido": "Vaya. Vuelas mejor de lo que pensaba.",
	"gana": "No mires abajo… bueno, ya da igual. Otra vez será.",
}
const CEFIRA_REGALO: String = "No mires abajo. O sí, que es bonito. Toma, para el camino."
const TEXTO_RECIBE_RAIZ: String = "¡Recibiste una RAÍZ VIGOROSA!"
const CEFIRA_DESPUES: String = "Desde aquí se ve todo: el mar de ceniza, Tova… y, muy lejos, la montaña helada."
const SI_NO: PackedStringArray = ["SÍ", "NO"]

const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(9, 3): "Un círculo de piedra en el suelo. Desde aquí, Céfira mira cómo planean sus dinos.",
	Vector2i(12, 3): "Banderas de tela teñida. Se agitan aunque no sople el viento: es el aire de las fumarolas.",
	Vector2i(7, 3): "Banderas de tela teñida. Se agitan aunque no sople el viento: es el aire de las fumarolas.",
	Vector2i(17, 8): "Un árbol seco. El vapor le quitó las hojas hace años, pero sigue en pie.",
	Vector2i(19, 7): "Un árbol seco. El vapor le quitó las hojas hace años, pero sigue en pie.",
	Vector2i(14, 17): "Un pedrusco de obsidiana. Brilla como un espejo negro.",
	Vector2i(23, 18): "Un pedrusco de obsidiana. Refleja el vapor de la fumarola.",
	Vector2i(11, 18): "Una fumarola. Sale un aire tan caliente que se ven temblar las rocas detrás.",
	Vector2i(17, 5): "Una fumarola. Si te acercas mucho, el aire te empuja hacia arriba.",
	Vector2i(23, 16): "Una fumarola. Huele a huevo podrido… y a aventura.",
}

## Vapor que sube de cada fumarola (píxeles del mapa de 480×320).
const BOCAS_FUMAROLAS: Array[Vector2] = [
	Vector2(67, 90), Vector2(120, 177), Vector2(261, 98), Vector2(170, 280), Vector2(385, 257),
]
## Los voladores que juegan en la corriente: [boca de la fumarola, especie]. Suben con el aire caliente, se
## dejan caer planeando en círculo y vuelven a subir.
const VOLADORES: Array = [
	[Vector2(261, 98), "hieratorei"], [Vector2(67, 90), "hieratorei"], [Vector2(385, 257), "argelenken"],
]
const RUTA_DINO: String = "res://assets/sprites/dinos/%s.png"
const ESCALA_VOLADOR: float = 0.32
const ALTURA_CORRIENTE: float = 70.0

@onready var domador: Npc = $Entidades/Domador
@onready var vigia: Npc = $Entidades/Vigia
@onready var banista: Npc = $Entidades/Banista
@onready var cefira: Npc = $Entidades/Cefira

var voladores: Array[Sprite2D] = []


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	preparar_entrenador(domador, DOMADOR)
	preparar_entrenador(vigia, VIGIA)
	preparar_entrenador(banista, BANISTA)
	cefira.accion = func(_j: Node) -> void: await hablar_cefira()
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	for nombre: String in ["SalidaNorte", "SalidaNorte2"]:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = TEXTO_SALIDA_NORTE
		salida.activa = false
	poner_fumarolas(BOCAS_FUMAROLAS)
	_poner_voladores()


func _escenario_combate() -> String:
	return "fumarolas"


# ------------------------------------------------------------------ CÉFIRA

func hablar_cefira() -> void:
	if EstadoJuego.bandera(BANDERA_CEFIRA):
		if not EstadoJuego.bandera(BANDERA_RAIZ):   # la partida se cortó antes del regalo
			await _regalar_raiz()
			return
		await cefira.decir(CEFIRA_DESPUES)
		return
	await cefira.decir(Array(CEFIRA_SALUDO))
	if await Dialogo.preguntar(CEFIRA_PREGUNTA, SI_NO) != 0:
		await cefira.decir(CEFIRA_NO)
		return
	if await luchar_entrenador(cefira, BANDERA_CEFIRA, CEFIRA_EQUIPO, CEFIRA_TEXTOS):
		await _regalar_raiz()


func _regalar_raiz() -> void:
	jugador.bloqueado = true
	await cefira.decir(CEFIRA_REGALO)
	EstadoJuego.agregar_objeto(Objetos.RAIZ_VIGOROSA)
	EstadoJuego.poner_bandera(BANDERA_RAIZ)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_RAIZ)
	await cefira.decir(CEFIRA_DESPUES)
	jugador.bloqueado = false


# ------------------------------------------------------------------ LOS VOLADORES

## Cada volador sube en la columna de vapor, se deja caer planeando hacia un lado y vuelve a la corriente.
func _poner_voladores() -> void:
	for i: int in VOLADORES.size():
		var boca: Vector2 = VOLADORES[i][0]
		var dino: Sprite2D = Sprite2D.new()
		dino.texture = TexturaHD.cargar(RUTA_DINO % VOLADORES[i][1])
		TexturaHD.filtrar(dino)
		dino.scale = Vector2.ONE * ESCALA_VOLADOR
		dino.z_index = 3
		dino.modulate = Color(1, 1, 1, 0.95)
		dino.position = boca + Vector2(0, -20)
		add_child(dino)
		voladores.append(dino)
		_planear(dino, boca, i)


func _planear(dino: Sprite2D, boca: Vector2, i: int) -> void:
	var lado: float = -1.0 if i % 2 == 0 else 1.0
	var arriba: Vector2 = boca + Vector2(0, -ALTURA_CORRIENTE)
	var fuera: Vector2 = boca + Vector2(36.0 * lado, -ALTURA_CORRIENTE * 0.45)
	var tween: Tween = create_tween().set_loops()
	tween.tween_interval(0.4 * i)
	# Sube con el aire caliente, meciéndose.
	tween.tween_property(dino, "position", arriba, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(dino, "rotation", 0.12 * lado, 1.2).set_trans(Tween.TRANS_SINE)
	# Se deja caer planeando hacia un lado…
	tween.tween_callback(func() -> void: dino.flip_h = lado > 0.0)
	tween.tween_property(dino, "position", fuera, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(dino, "rotation", 0.3 * lado, 1.8).set_trans(Tween.TRANS_SINE)
	# …y vuelve a la columna de vapor.
	tween.tween_callback(func() -> void: dino.flip_h = lado < 0.0)
	tween.tween_property(dino, "position", boca + Vector2(0, -20), 1.6).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(dino, "rotation", 0.0, 1.6)
