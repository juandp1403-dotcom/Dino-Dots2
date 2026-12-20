extends NivelHondo
## Bosque encantado (mundo.md 5; personajes.md e historia.md, Madre Musgo): río arriba desde el Bosque Hondo, tras
## la niebla que se levanta después del 6.º líder. Se llega en dino de Agua al remanso; en la orilla, junto a su
## choza, Madre Musgo cuenta la leyenda de Silvatherium, que duerme en el claro del centro. Tres recolectores
## buscan setas y savia entre los helechos, donde salen Lambeaurorus, Diploquake y Mirambique (y, más raros,
## Komodo y Megalania).

const RECOLECTORA: Array = [&"entrenador_encantado_recolectora", [[&"lambeaurorus", 27], [&"komodo", 26]], {
	"reto": "¡Shh! Que lo despiertas. …Bueno, ya que estás aquí, luchemos bajito.",
	"ultimo": "¡Komodo, muerde sin hacer ruido!",
	"vencido": "Ganaste. Pero sin gritar, ¿eh?",
	"despues": "Las setas azules solo brillan donde él ha pisado.",
	"gana": "Silencio. El bosque te está mirando.",
}]
const RECOLECTOR: Array = [&"entrenador_encantado_recolector", [[&"diploquake", 27], [&"mirambique", 27]], {
	"reto": "Mi cesta está casi llena. ¡Una última pelea y me voy!",
	"ultimo": "¡Mirambique, échale chispas!",
	"vencido": "Se me cayeron todas las setas. …Ya las recogeré.",
	"despues": "Dicen que la bestia del claro es el lomo de todo el bosque. Por eso aquí todo crece tan rápido.",
	"gana": "Ja. Una seta más para la cesta.",
}]
const RECOLECTORA_SAVIA: Array = [&"entrenador_encantado_savia", [[&"komodo", 27], [&"lambeaurorus", 28], [&"diploquake", 28]], {
	"reto": ["Vengo por la savia morada del claro.", "Cura casi todo… y quema si la tocas mal. ¡Como yo!"],
	"ultimo": "¡Diploquake, que tiemble el suelo!",
	"vencido": "Vaya. Me has dejado sin savia y sin ganas.",
	"despues": "No toques la savia con las manos. Muerde.",
	"gana": "¿Ves? Quema.",
}]

const BANDERA_LEYENDA: StringName = &"leyenda_musgo_oida"
const LEYENDA: Array = [
	"…Has subido por el río. El bosque te dejó pasar.",
	"Después de la ceniza no quedó ni una hoja.",
	"Una bestia enorme caminó sobre el polvo… y a cada paso brotaba algo.",
	"El bosque es su lomo. Por eso está vivo.",
	"Pero su savia también muerde. No lo olvides.",
]
const DESPUES: Array = ["Duerme en el claro, siguiendo el sendero de piedras.", "Habla con él despacio. Como se le habla a un árbol viejo."]
const DESPUES_ATRAPADO: String = "El bosque sigue creciendo. Ahora crece también a tu lado."

const PIE_SILVATHERIUM: Vector2 = Vector2(336, 176)
const CASILLAS_SILVATHERIUM: Array[Vector2i] = [
	Vector2i(19, 10), Vector2i(20, 10), Vector2i(21, 10), Vector2i(22, 10), Vector2i(19, 9), Vector2i(22, 9),
]
const PRESENTACION: Array = [
	"En el claro duerme una bestia enorme. Le crecen helechos y flores en el lomo.",
	"Cuando respira, la hierba de alrededor se mueve con ella.",
]
const TEXTO_VACIO: String = "El claro está vacío. Donde dormía, la hierba ha crecido el doble."
const TEXTO_CHOZA: String = "La choza de Madre Musgo: ramas trenzadas y un tejado de musgo vivo. Huele a lluvia."

@onready var musgo: Npc = $Entidades/Musgo
var silvatherium: Legendario


func _ready() -> void:
	super()
	preparar_entrenador($Entidades/Recolectora as Npc, RECOLECTORA)
	preparar_entrenador($Entidades/Recolector as Npc, RECOLECTOR)
	preparar_entrenador($Entidades/Recolectora2 as Npc, RECOLECTORA_SAVIA)
	musgo.accion = func(_j: Node) -> void: await hablar_musgo()
	for casilla: Vector2i in [Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8), Vector2i(8, 8), Vector2i(9, 8)]:
		poner_examinable(casilla, TEXTO_CHOZA)
	silvatherium = Legendario.poner(self, &"silvatherium", PIE_SILVATHERIUM, CASILLAS_SILVATHERIUM, false, PRESENTACION)
	if silvatherium == null:
		for casilla: Vector2i in CASILLAS_SILVATHERIUM:
			poner_examinable(casilla, TEXTO_VACIO)


func hablar_musgo() -> void:
	if not EstadoJuego.bandera(BANDERA_LEYENDA):
		await musgo.decir(LEYENDA)
		EstadoJuego.poner_bandera(BANDERA_LEYENDA)
	elif EstadoJuego.bandera(Legendario.bandera_de(&"silvatherium")):
		await musgo.decir(DESPUES_ATRAPADO)
	else:
		await musgo.decir(DESPUES)


func _escenario_combate() -> String:
	return "encantado"
