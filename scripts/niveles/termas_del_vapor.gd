extends NivelVolcan
## Termas del Vapor (mundo.md 12, mapa 2; historia.md, capítulo 5, escenas 2-3): pueblo-balneario de pozas
## humeantes escalonadas en la ladera, con toldos y hamacas en vez de tiendas. Rufina cura bajo su toldo rojo y
## blanco y Harry vende bajo el verde. Los Vapores han tapado las pozas con tablones y toallas y se quedan la Gran
## Terma: Toalla y Rodaja vigilan el camino y Bruma se baña arriba. Lumbre, la líder del Fuego, no lucha "sin su
## baño". Greda cambia dinos por dinos de Tierra en su poza de barro. Vencida Bruma, las pozas se destapan y desde
## entonces bañarse en cualquiera cura al equipo. Arriba a la derecha, la escalera sube al Risco de las Fumarolas.

## Al llegar se apunta para la guía del mapa de mamá.
const BANDERA_LLEGADA: StringName = &"termas_alcanzadas"
const BANDERA_TERMAS: StringName = &"termas_abiertas"
const RUTA_ABIERTAS: String = "res://assets/sprites/mapas/termas_del_vapor_abiertas.png"
const RUTA_GREDA: String = "res://assets/sprites/personajes/greda_poza.png"

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"
const PRESENTACION_RUFINA: String = "Uf, criatura, aquí ni la hoguera hace falta. Ven, que te curo a la sombra."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Un trago de agua fresca y aire con la hoja de palma…",
	"¡Listo! Frescos como el agua del cántaro.",
]
const TEXTO_RUFINA_ADIOS: String = "Ponte a la sombra, criatura, que este sol no perdona."
const PRESENTACION_HARRY: String = "Pociones, redes… y crema para el sol. No, eso no lo vendo. Todavía."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que el vapor no te arrugue."
## objetos.md: la tienda de Harry de la Forja, ya con la Megapoción (después del 7.º líder).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.SUPERPOCION, "precio": Balance.PRECIO_SUPERPOCION},
	{"id": Objetos.MEGAPOCION, "precio": Balance.PRECIO_MEGAPOCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.RED_CUERO, "precio": Balance.PRECIO_RED_CUERO},
	{"id": Objetos.RED_HUESO, "precio": Balance.PRECIO_RED_HUESO},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

## Los Vapores (personajes.md): Toalla y Rodaja vigilan el camino; Bruma solo lucha tras ellos.
const TOALLA: Array = [&"vapor_toalla", [[&"arctodus", 26]], {
	"reto": "¡Eh! ¡Ni se te ocurra salpicar! Llevo cuatro horas en remojo.",
	"vencido": "¡Me has mojado la toalla seca!",
	"despues": "Bruma dice que el agua se gasta. …¿Se gasta?",
	"gana": "Y ahora, a remojo otra vez.",
}]
const RODAJA: Array = [&"vapor_rodaja", [[&"dracobeast", 26], [&"carnivex", 26]], {
	"reto": "¿Tú sabes lo que cuesta estar así de guapo? ¡Pues esto!",
	"vencido": "Se me cayó una rodaja. …Ahora te veo la mitad de bien.",
	"despues": "Con una rodaja sola, todo el mundo parece medio guapo.",
	"gana": "Guapo y ganador. Qué cansancio.",
}]
const BRUMA: Array = [&"vapor_bruma_vencida", [[&"carnopress", 27], [&"angusurus", 28]], {
	"reto": ["Esta agua es nuestra. Si la comparten… se gasta.", "Y nosotros envejecemos."],
	"ultimo": ["¡Me estás haciendo sudar! ¡Y el sudor da arrugas!", "¡Angusurus, rápido, que se me corre la mascarilla!"],
	"vencido": "…Llevamos años bañándonos aquí. Y seguimos cumpliendo años.",
	"despues": "Se está mejor con gente. Quién lo iba a decir.",
	"gana": "Y ahora, fuera de mi terma, que me arrugas el agua.",
}]
const TEXTO_BRUMA_ESPERA: String = "¿Subir a la Gran Terma? Primero tendrás que pasar por mis Vapores."
const BRUMA_FINAL: Array = [
	"¿Y si las termas no rejuvenecen? ¿Y si solo… sientan bien?",
	"Entonces mejor bañarse todos juntos. Por lo menos nos reímos.",
]
const TEXTO_SE_ABREN: String = "Los Vapores quitan las piedras y las toallas. Las pozas vuelven a echar vapor y todo el pueblo corre a bañarse."

const VECINO_ANTES: String = "Tres días sin baño. Mírame. ¡Parezco una pasa!"
const VECINO_DESPUES: String = "¡Ahhh! …¿Ves? Ya me quité diez años."
const SENORA_ANTES: String = "Esa arruga no estaba ayer. Es culpa de los Vapores."
const SENORA_DESPUES: String = "¿Lo ves? Ni una arruga. …Bueno, una. Pero ahora brilla."
const LUMBRE_ANTES: Array = [
	"¿Luchar? ¿Sin mi baño de la mañana? Ni hablar. No estoy presentable.",
	"Si me devuelves mis termas… te espero en Ciudad Ceniza.",
]
const LUMBRE_DESPUES: String = "Mi baño. Por fin. Ve a Ciudad Ceniza: allí te espero, radiante."

## Las pozas: antes, tapadas; después, bañarse cura al equipo (historia.md, escena 3). Se miran desde el camino.
const POZAS: Array[Vector2i] = [
	Vector2i(7, 10), Vector2i(8, 10), Vector2i(9, 10), Vector2i(10, 10),
	Vector2i(13, 10), Vector2i(14, 10), Vector2i(15, 10), Vector2i(16, 10), Vector2i(17, 10),
	Vector2i(20, 11), Vector2i(21, 11), Vector2i(22, 11), Vector2i(23, 11),
	Vector2i(13, 15), Vector2i(14, 15), Vector2i(15, 15), Vector2i(16, 15),
]
## La orilla de la Gran Terma (Bruma está en el medio, en 14,6).
const GRAN_TERMA: Array[Vector2i] = [Vector2i(13, 6), Vector2i(15, 6), Vector2i(16, 6)]
const TEXTO_POZA_TAPADA: String = "Una poza tapada con tablones y una toalla. Debajo se oye hervir el agua."
const TEXTO_GRAN_TERMA: String = "La Gran Terma. El vapor no deja ver el fondo… ni a nadie más que a los Vapores."
const TEXTO_BANO_PREGUNTA: String = "El agua humea. ¿Te das un baño con tus dinos?"
const TEXTOS_BANO: Array[String] = ["Te metes despacio en el agua caliente…", "¡Ahhh! Tus dinos salen como nuevos."]
const SI_NO: PackedStringArray = ["SÍ", "NO"]

## La poza de barro de Greda (se le habla desde el camino de arriba) y dónde asoma ella (píxeles del mapa).
const BARRO: Array[Vector2i] = [Vector2i(7, 16), Vector2i(8, 16), Vector2i(9, 16)]
const PIE_GREDA: Vector2 = Vector2(138, 286)

const TEXTO_SALIDA_NORTE: String = "La escalera sube entre columnas de vapor hacia el Risco de las Fumarolas. (Próximamente)"
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(9, 8): "Una fogata. Con este calor, solo se acercan a ella para asar algo.",
	Vector2i(10, 8): "Una fogata. Con este calor, solo se acercan a ella para asar algo.",
	Vector2i(11, 7): "Un banco de madera, tibio de sol.",
	Vector2i(12, 7): "Un banco de madera, tibio de sol.",
	Vector2i(22, 8): "Cántaros de barro con agua fresca. Son de Harry: no se tocan.",
	Vector2i(22, 16): "Cántaros de aceite para la piel. Huele a flores… y a humo.",
	Vector2i(23, 16): "Cántaros de aceite para la piel. Huele a flores… y a humo.",
	Vector2i(17, 17): "Un banco para secarse al sol después del baño.",
	Vector2i(18, 17): "Un banco para secarse al sol después del baño.",
	Vector2i(19, 17): "Un banco para secarse al sol después del baño.",
	Vector2i(16, 18): "Leña apilada para calentar las pozas en las noches frías.",
	Vector2i(17, 18): "Leña apilada para calentar las pozas en las noches frías.",
	Vector2i(18, 10): "Leña apilada junto a la poza.",
	Vector2i(19, 10): "Leña apilada junto a la poza.",
}
## Vapor de las fumarolas de verdad y, abiertas las termas, de cada poza (píxeles del mapa de 480×320).
const BOCAS_FUMAROLAS: Array[Vector2] = [Vector2(81, 59), Vector2(70, 245), Vector2(188, 292), Vector2(399, 279)]
const VAPOR_POZAS: Array[Vector2] = [Vector2(139, 172), Vector2(248, 166), Vector2(333, 196), Vector2(229, 228), Vector2(240, 70)]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var toalla: Npc = $Entidades/Toalla
@onready var rodaja: Npc = $Entidades/Rodaja
@onready var bruma: Npc = $Entidades/Bruma
@onready var vecino: Npc = $Entidades/Vecino
@onready var senora: Npc = $Entidades/Senora
@onready var lumbre: Npc = $Entidades/Lumbre

## Lo que se mira en las pozas tapadas (se cambia por el baño al abrirlas) y Greda en su barro.
var _tapas: Array[Interactuable] = []
var greda: Sprite2D


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	preparar_entrenador(toalla, TOALLA)
	preparar_entrenador(rodaja, RODAJA)
	bruma.accion = func(_j: Node) -> void: await hablar_bruma()
	vecino.accion = func(_j: Node) -> void: await vecino.decir(VECINO_DESPUES if termas_abiertas() else VECINO_ANTES)
	senora.accion = func(_j: Node) -> void: await senora.decir(SENORA_DESPUES if termas_abiertas() else SENORA_ANTES)
	lumbre.accion = func(_j: Node) -> void: await lumbre.decir(LUMBRE_DESPUES if termas_abiertas() else LUMBRE_ANTES)
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	for nombre: String in ["SalidaNorte", "SalidaNorte2"]:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = TEXTO_SALIDA_NORTE
		salida.activa = false
	_poner_greda()
	poner_fumarolas(BOCAS_FUMAROLAS)
	if termas_abiertas():
		_cambiar_fondo()
		_poner_banos()
	else:
		_poner_tapas()
	recibir_derrotado(rufina)


func _escenario_combate() -> String:
	return "termas"


func termas_abiertas() -> bool:
	return EstadoJuego.bandera(BANDERA_TERMAS)


func vapores_vencidos() -> bool:
	return EstadoJuego.bandera(TOALLA[0]) and EstadoJuego.bandera(RODAJA[0])


# ------------------------------------------------------------------ LOS VAPORES

func hablar_bruma() -> void:
	if termas_abiertas():
		await bruma.decir(BRUMA[2]["despues"])
		return
	if EstadoJuego.bandera(BRUMA[0]):   # vencida, pero la partida se cortó antes de abrir las pozas
		await abrir_termas()
		return
	if not vapores_vencidos():
		await bruma.decir(TEXTO_BRUMA_ESPERA)
		return
	if await luchar_entrenador(bruma, BRUMA[0], BRUMA[1], BRUMA[2]):
		await abrir_termas()


## Bruma entiende que las termas no rejuvenecen: los Vapores destapan las pozas, vuelve el vapor y el pueblo
## corre a bañarse. Desde entonces, cada poza cura al equipo.
func abrir_termas() -> void:
	jugador.bloqueado = true
	await bruma.decir(BRUMA_FINAL)
	EstadoJuego.poner_bandera(BANDERA_TERMAS)
	await _fundir_a_abiertas()
	await Dialogo.decir(TEXTO_SE_ABREN)
	await vecino.decir(VECINO_DESPUES)
	await lumbre.decir(LUMBRE_DESPUES)
	jugador.bloqueado = false


## El dibujo con las pozas destapadas aparece poco a poco sobre el de las tapadas, mientras sube el vapor.
func _fundir_a_abiertas() -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	_poner_banos()
	if fondo == null:
		return
	var encima: Sprite2D = Sprite2D.new()
	encima.texture = TexturaHD.cargar(RUTA_ABIERTAS)
	encima.centered = fondo.centered
	encima.offset = fondo.offset
	encima.transform = fondo.transform
	TexturaHD.filtrar(encima)
	encima.modulate.a = 0.0
	fondo.add_sibling(encima)
	var funde: Tween = create_tween()
	funde.tween_property(encima, "modulate:a", 1.0, 1.6).set_trans(Tween.TRANS_SINE)
	await funde.finished
	_cambiar_fondo()
	encima.queue_free()


func _cambiar_fondo() -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo != null:
		fondo.texture = TexturaHD.cargar(RUTA_ABIERTAS)
		TexturaHD.filtrar(fondo)


# ------------------------------------------------------------------ LAS POZAS

func _poner_tapas() -> void:
	for casilla: Vector2i in POZAS:
		_tapas.append(poner_examinable(casilla, TEXTO_POZA_TAPADA))
	for casilla: Vector2i in GRAN_TERMA:
		_tapas.append(poner_examinable(casilla, TEXTO_GRAN_TERMA))


## Cada poza (y la Gran Terma) cura al equipo, como Rufina; el vapor sube de todas.
func _poner_banos() -> void:
	for tapa: Interactuable in _tapas:
		tapa.name += "_vieja"
		tapa.queue_free()
	_tapas.clear()
	for casilla: Vector2i in POZAS + GRAN_TERMA:
		var bano: Interactuable = _interactuable_en(casilla, "Bano_%d_%d" % [casilla.x, casilla.y])
		bano.accion = func(_j: Node) -> void: await banarse()
	poner_fumarolas(VAPOR_POZAS)


func banarse() -> void:
	if await Dialogo.preguntar(TEXTO_BANO_PREGUNTA, SI_NO) != 0:
		return
	await Dialogo.decir(TEXTOS_BANO[0])
	var curacion: Curacion = Curacion.new()
	add_child(curacion)
	await curacion.curar()
	curacion.queue_free()
	await Dialogo.decir(TEXTOS_BANO[1])


# ------------------------------------------------------------------ GREDA

## Greda asoma de su poza de barro y respira despacio; se le habla desde el camino.
func _poner_greda() -> void:
	greda = Sprite2D.new()
	greda.name = "Greda"
	greda.texture = TexturaHD.cargar(RUTA_GREDA)
	greda.centered = false
	greda.offset = Vector2(-greda.texture.get_width() / 2.0, -greda.texture.get_height())
	greda.position = PIE_GREDA
	TexturaHD.filtrar(greda)
	_sobre_el_fondo(greda)
	var respira: Tween = greda.create_tween().set_loops()
	respira.tween_property(greda, "scale", Vector2(1.0, 1.03), 1.2).set_trans(Tween.TRANS_SINE)
	respira.tween_property(greda, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE)
	for casilla: Vector2i in BARRO:
		var barro: Interactuable = _interactuable_en(casilla, "Greda_%d_%d" % [casilla.x, casilla.y])
		barro.accion = func(_j: Node) -> void: await Greda.atender(self)
