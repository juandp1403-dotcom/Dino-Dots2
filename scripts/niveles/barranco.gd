extends NivelDD2
## Mapa 3 · Barranco Humeante (mundo.md 8; historia.md, escena 7). Un barranco entre paredes de roca
## con una columna de humo negro: la guarida de los Tizones, que amontonan la leña de toda la tundra
## alrededor de una hoguera enorme que nadie usa. Chispa y Hollín vigilan el camino; Brasa, delante del
## fuego, solo lucha cuando sus dos Tizones han caído, y al perder entrega la Leña de la tribu (objeto
## clave, para el campamento de Colmillo Blanco). Un pastor de mamuts, de paso, junto a la hierba.

const TEXTO_PASTOR_DE_MAMUTS: String = "Los mamuts sienten el frío antes que nosotros. Esta semana están inquietos."

## Entrenadores (mundo.md 8): [bandera, equipo, textos].
const PASTOR_DE_MAMUTS: Array = [&"entrenador_barranco_pastor", [[&"mamuthus", 6]], {
	"reto": "¡Eh! Mi Mamuthus no deja pasar a nadie sin probarlo.",
	"vencido": "Tranquilo, grandullón. Ya pasó.",
	"despues": TEXTO_PASTOR_DE_MAMUTS,
	"gana": "Un mamut no se mueve si no quiere.",
}]
const CHISPA: Array = [&"entrenador_barranco_chispa", [[&"voltardilla", 7]], {
	"reto": "¡El fuego es nuestro! ¡Fuera!",
	"vencido": "¡Ay, ay, ay! ¡Me quemé yo sola!",
	"despues": "¡No le digas a Brasa que perdí! …Bueno, ya lo sabe.",
	"gana": "¡Fuera, fuera! ¡El fuego es nuestro!",
}]
const HOLLIN: Array = [&"entrenador_barranco_hollin", [[&"mamuthus", 7]], {
	"reto": "…sí.",
	"vencido": "…vaya.",
	"despues": "…Brasa sabe lo que hace. Creo.",
	"gana": "…sí.",
}]
const BRASA: Array = [&"entrenador_barranco_brasa", [[&"pachydomo", 8], [&"criolophus", 8]], {
	"reto": "¡Si tenemos todo el fuego, nadie nos dejará fuera!",
	"ultimo": [
		"¡¿Qué?! ¡Mi hoguera no se apaga así como así!",
		"¡Criolophus! …Ya sé que eres de hielo. ¡Pero lucha igual!",
	],
	"vencido": "Mi hoguera…",
	"despues": "Si sobra fuego… que lo use la tribu. Ya lo sé.",
	"gana": "¡Esta hoguera es de los Tizones!",
}]
const TEXTO_BRASA_ESPERA: String = "¿Quieres llegar a mi hoguera? Primero, mis Tizones. ¡Chispa! ¡Hollín!"
const TEXTOS_BRASA_ENTREGA: Array[String] = [
	"…¿Compartir? Nadie nos enseñó eso.",
	"Tomad. Llevadla al campamento.",
]
const TEXTO_RECIBE_LENA: String = "¡Recibiste la LEÑA DE LA TRIBU!"
## Ya se recibió la leña (aunque después se entregue en Colmillo Blanco y salga de la mochila).
const BANDERA_LENA_RECIBIDA: StringName = &"lena_tribu_recibida"

## La hoguera de los Tizones, en píxeles del mapa (el dibujo: llamas en 14-16 × 4-7).
const BOCA_HOGUERA: Vector2 = Vector2(240, 104)
const ALTO_LLAMAS: float = 36.0

@onready var chispa: Npc = $Entidades/Chispa
@onready var hollin: Npc = $Entidades/Hollin
@onready var brasa: Npc = $Entidades/Brasa


func _ready() -> void:
	super()
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.TUNDRA, Rect2(Vector2.ZERO, Vector2(480, 320)))
	atmosfera.agregar_luz_fuego(BOCA_HOGUERA - Vector2(0, ALTO_LLAMAS * 0.4), 44.0)
	_hoguera()
	_entrenador($Entidades/PastorDeMamuts as Npc, PASTOR_DE_MAMUTS)
	_entrenador(chispa, CHISPA)
	_entrenador(hollin, HOLLIN)
	brasa.accion = _hablar_brasa


func _escenario_combate() -> String:
	return "barranco"


func _entrenador(npc: Npc, datos: Array) -> void:
	npc.accion = func(_j: Node) -> void: await luchar_entrenador(npc, datos[0], datos[1], datos[2])
	vigilar(npc, datos[0])


## True si el jugador ya venció a Chispa y a Hollín.
static func tizones_vencidos() -> bool:
	return EstadoJuego.bandera(CHISPA[0]) and EstadoJuego.bandera(HOLLIN[0])


## Brasa no lucha hasta que caen sus dos Tizones. Al perder entrega la Leña de la tribu.
func _hablar_brasa(_jugador: Node) -> void:
	if not EstadoJuego.bandera(BRASA[0]) and not tizones_vencidos():
		await brasa.mostrar_emote(&"!", 0.6)
		await brasa.decir(TEXTO_BRASA_ESPERA)
		return
	if not EstadoJuego.bandera(BANDERA_LENA_RECIBIDA) and EstadoJuego.bandera(BRASA[0]):
		await entregar_lena()   # ganó, pero la entrega se cortó (p. ej., se cerró el juego)
		return
	if await luchar_entrenador(brasa, BRASA[0], BRASA[1], BRASA[2]) and not EstadoJuego.bandera(BANDERA_LENA_RECIBIDA):
		await entregar_lena()


func entregar_lena() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await brasa.decir(TEXTOS_BRASA_ENTREGA)
	EstadoJuego.agregar_objeto(Objetos.LENA_TRIBU)
	EstadoJuego.poner_bandera(BANDERA_LENA_RECIBIDA)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_LENA)
	jugador.bloqueado = false


# ------------------------------------------------------------------ LA HOGUERA

## La hoguera del dibujo cobra vida: humo negro que sube por el barranco y se abre arriba, brasas que
## saltan y chisporrotean, y la luz cálida que tiembla (AtmosferaNivel).
func _hoguera() -> void:
	var humo: CPUParticles2D = _particulas(BOCA_HOGUERA - Vector2(0, ALTO_LLAMAS * 0.55), 40, 4.6, Vector2(9, 16))
	humo.texture = EscenaViva.textura_humo()
	humo.emission_rect_extents = Vector2(7, 3)
	humo.spread = 10.0
	humo.gravity = Vector2(2.5, -2.0)
	humo.angle_min = 0.0
	humo.angle_max = 360.0
	humo.angular_velocity_min = -12.0
	humo.angular_velocity_max = 12.0
	humo.scale_amount_min = 0.45
	humo.scale_amount_max = 0.8
	var crece: Curve = Curve.new()
	crece.add_point(Vector2(0.0, 0.5))
	crece.add_point(Vector2(1.0, 1.6))
	humo.scale_amount_curve = crece
	var gris: Gradient = Gradient.new()
	gris.set_color(0, Color(0.42, 0.3, 0.26, 0.0))
	gris.add_point(0.1, Color(0.2, 0.18, 0.18, 0.7))
	gris.add_point(0.6, Color(0.2, 0.19, 0.2, 0.5))
	gris.set_color(gris.get_point_count() - 1, Color(0.3, 0.29, 0.3, 0.0))
	humo.color_ramp = gris
	humo.z_index = 2

	var brasas: CPUParticles2D = _particulas(BOCA_HOGUERA - Vector2(0, 8), 30, 1.6, Vector2(16, 34))
	brasas.emission_rect_extents = Vector2(12, 3)
	brasas.spread = 26.0
	brasas.gravity = Vector2(4, -6)
	brasas.scale_amount_min = 0.2
	brasas.scale_amount_max = 0.34
	brasas.color_ramp = _degradado(Color(1.8, 1.2, 0.5), Color(0.9, 0.25, 0.1, 0.0))
	brasas.z_index = 2
	var aditivo: CanvasItemMaterial = CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	brasas.material = aditivo


func _particulas(sitio: Vector2, cuantas: int, vida: float, velocidad: Vector2) -> CPUParticles2D:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.texture = EscenaViva.textura_punto()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.position = sitio
	p.amount = cuantas
	p.lifetime = vida
	p.preprocess = vida
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.direction = Vector2.UP
	p.initial_velocity_min = velocidad.x
	p.initial_velocity_max = velocidad.y
	add_child(p)
	return p


static func _degradado(desde: Color, hasta: Color) -> Gradient:
	var g: Gradient = Gradient.new()
	g.set_color(0, desde)
	g.set_color(1, hasta)
	return g
