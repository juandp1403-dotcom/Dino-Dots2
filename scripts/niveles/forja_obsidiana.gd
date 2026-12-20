extends NivelDesierto
## La Forja de Obsidiana (mundo.md 11, mapa 4; historia.md, capítulo 4, escenas 6-7): un pueblo excavado en
## roca negra, con cuatro hornos enormes. Los hornos están fríos: los Buitres se llevaron a los dinos de Fuego
## que los mantenían encendidos. Abiertas las jaulas del cañón, los dinos vuelven y los hornos se encienden uno
## a uno. Un aprendiz reta de paso; los 2 guerreros de la Forja luchan antes que Óxido, líder 7 (Metal). Al
## perder, llega su melliza Ocre con agua del oasis: hacen las paces, Óxido da la Red metálica y el Martillo de
## obsidiana, y la tribu entrega el último de los iniciales que el jugador no tiene. Más allá, los Campos de Ceniza.

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"
const PRESENTACION_RUFINA: String = "¡Criatura, qué calor! Aquí hasta las piedras sudan. Pasa, que te curo a los dinos."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Agua fresca del cántaro y un paño mojado en la frente…",
	"¡Listo! Fríos como el hierro recién templado.",
]
const TEXTO_RUFINA_ADIOS: String = "No toques nada que brille rojo, criatura. Aquí lo que brilla, quema."
const PRESENTACION_HARRY: String = "¡Que los huesos te guíen! Aquí venden martillos; yo vendo todo lo demás."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que el hollín no te pinte la cara como a ellos."
## objetos.md: la tienda de Harry en el desierto; en la Forja, también la Red de hueso de la Cazadora y, desde
## el 7.º líder, la Megapoción.
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.SUPERPOCION, "precio": Balance.PRECIO_SUPERPOCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.RED_CUERO, "precio": Balance.PRECIO_RED_CUERO},
	{"id": Objetos.RED_HUESO, "precio": Balance.PRECIO_RED_HUESO},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.RAIZ_VIGOROSA, "precio": Balance.PRECIO_RAIZ_VIGOROSA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]
const ARTICULO_MEGAPOCION: Dictionary = {"id": Objetos.MEGAPOCION, "precio": Balance.PRECIO_MEGAPOCION}
const TEXTO_CAMBALACHE_ADIOS: String = "Aquí todos cambian hierro por agua. Yo cambio dinos por dinos. Vuelve cuando quieras."

## Al llegar se apunta para la guía del mapa de mamá.
const BANDERA_LLEGADA: StringName = &"forja_alcanzada"
## Las jaulas del cañón: abiertas, los dinos de Fuego vuelven a la Forja.
const BANDERA_JAULAS: StringName = &"canon_jaulas_abiertas"
const BANDERA_HORNOS: StringName = &"forja_hornos_encendidos"
const RUTA_FUEGO: String = "res://assets/sprites/mapas/forja_obsidiana_fuego.png"
## La boca de cada horno en el dibujo (de izquierda a derecha), donde nace el fuego.
const BOCAS_HORNOS: Array[Vector2] = [Vector2(186, 76), Vector2(222, 70), Vector2(258, 71), Vector2(294, 78)]
## Hasta dónde llega el fuego de cada horno al encenderse (el resplandor sobre las piedras de delante).
const RADIO_HORNO: float = 34.0
## La cámara mira los hornos mientras se encienden.
const VISTA_HORNOS: Vector2 = Vector2(240, 84)
const SHADER_APARECE: String = """
shader_type canvas_item;
uniform vec2 centros[4];
uniform float radios[4];
varying vec2 local;
void vertex() { local = VERTEX; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float a = 0.0;
	for (int i = 0; i < 4; i++) {
		a = max(a, 1.0 - smoothstep(radios[i] - 14.0, radios[i], distance(local, centros[i])));
	}
	c.a *= a;
	COLOR = c;
}
"""
const TEXTO_HORNOS_FRIOS: String = "Los hornos de la Forja, fríos y negros. Dentro solo hay ceniza vieja."
const TEXTO_VUELVEN: String = "Los dinos de Fuego liberados en el cañón llegan corriendo a la Forja…"
const TEXTO_ENCIENDEN: String = "…y los hornos se encienden uno a uno."
const TEXTO_HORNOS: String = "Los hornos arden. El aire tiembla de calor delante de las bocas."
const TEXTOS_HERRERO_FRIO: Array[String] = [
	"Sin dinos de Fuego, los hornos no arden. Y sin hornos, esto es una cueva con martillos.",
	"Los Buitres se los llevaron al cañón. Nadie aquí sabe pelear contra tantos.",
]
const TEXTOS_HERRERO_FUEGO: Array[String] = ["El fuego ha vuelto. ¿Fuiste tú? …Hm. Gracias. Supongo."]
const TEXTOS_HERRERO_LUEGO: Array[String] = ["El metal se trabaja caliente. Las personas, también. Hasta Óxido."]
const BANDERA_HERRERO: StringName = &"forja_herrero_gracias"

## El aprendiz de la forja: reta de paso (Metal).
const APRENDIZ: Array = [&"entrenador_forja_aprendiz", [[&"minmetal", 24], [&"stygiferro", 25]], {
	"reto": "¡Óxido dice que el hierro se prueba a golpes! A ver qué tan duro eres.",
	"vencido": "Me falta fuego… y martillo. Y brazo.",
	"despues": "Cuando sea guerrero, vas a ver.",
	"gana": "¡Je! ¡Duro como el yunque!",
}]
## Los 2 guerreros de la Forja: luchan antes que Óxido.
const GUERRERO: Array = [&"entrenador_forja_guerrero", [[&"minmetal", 25], [&"ferroboa", 25]], {
	"reto": "Nadie llega al horno grande sin pasar por aquí.",
	"vencido": "…Pasa.",
	"despues": "Óxido no habla mucho. Pega.",
	"gana": "El hierro manda.",
}]
const GUERRERA: Array = [&"entrenador_forja_guerrera", [[&"stygiferro", 25], [&"carnivex", 26]], {
	"reto": "Los Buitres nos dejaron sin fuego. Tú no nos vas a dejar sin orgullo.",
	"ultimo": "¡Carnivex! ¡Que se note que el fuego volvió!",
	"vencido": "Golpeas como un martillo pilón.",
	"despues": "Óxido te espera junto al yunque.",
	"gana": "Templado y afilado. Así se lucha.",
}]
## Óxido, líder 7 (Metal), mellizo de Ocre (personajes.md).
const OXIDO: Array = [&"lider_oxido_vencido",
		[[&"stygiferro", 25], [&"xiphaudax", 25], [&"tormentoboa", 26], [&"ankylomaza", 26], [&"argelenken", 27]], {
	"reto": "Mis hornos arden otra vez. No me gusta deber nada. Vamos a dejarlo en paz: lucha conmigo.",
	"ultimo": "¡Argelenken! ¡Como el hierro al rojo!",
	"vencido": "Ni el hierro se dobla así. Bien.",
	"despues": "Ni el hierro se dobla así. Bien.",
	"gana": "Vuelve cuando seas más duro.",
}]
const NOMBRE_OXIDO: String = "Óxido"
const TEXTO_OXIDO_FRIO: String = "Los Buitres se llevaron mis dinos de Fuego. Sin hornos no hay Forja. Y sin Forja, yo no lucho."
const TEXTO_OXIDO_GUERREROS: String = "Primero, mis guerreros. Si no puedes con ellos, no me hagas perder el tiempo."
const TEXTO_OXIDO_LUEGO: String = "Un martillo sirve para construir o para romper. Tú decides."
## El trofeo y la Red metálica (escena 7).
const BANDERA_TROFEO: StringName = &"trofeo_martillo_obsidiana"
const BANDERA_MELLIZOS: StringName = &"forja_mellizos"
const TEXTO_LLEGA_OCRE: String = "Por el camino del cañón llega Ocre, cargando cántaros de agua del oasis."
const MELLIZOS: Array = [
	["ocre", "…Óxido."],
	["oxido", "…Ocre."],
	["ocre", "El forastero devolvió el agua. Y tus dinos."],
	["oxido", "Mis hornos necesitan agua para templar el metal."],
	["ocre", "Y mi tribu, tus herramientas."],
	["oxido", "…Como cuando éramos niños."],
	["ocre", "Como cuando éramos niños."],
]
const TEXTO_OXIDO_RED: String = "Toma. Solo la forjamos aquí. No falla nunca."
const TEXTO_RECIBE_RED: String = "¡Recibiste una RED METÁLICA!"
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste el MARTILLO DE OBSIDIANA, el trofeo de la tribu!"
const TEXTO_OXIDO_PIEDRA: Array[String] = [
	"La piedra va en el mango, como manda la costumbre. Mi abuelo decía que un martillo sirve para construir o para romper. Depende de la mano que lo lleve.",
	"En el fondo de la Forja hay un molde viejísimo, de una piedra como esta pero enorme. No lo hicimos nosotros.",
	"Dicen que lo trajeron de un pueblo escondido entre los volcanes, donde la gente se viste de gemas y habla de un espejismo en la cima.",
]
const TEXTO_OCRE_LUEGO: String = "El agua templa el hierro. Y el hierro guarda el agua. Así era antes."
## Dónde se ponen todos cuando llega Ocre.
const SITIO_JUGADOR_MELLIZOS: Vector2i = Vector2i(17, 6)
const SITIO_OCRE_LLEGA: Vector2i = Vector2i(15, 11)
const RUTA_OCRE: Array[Vector2i] = [Vector2i.UP, Vector2i.UP, Vector2i.UP, Vector2i.RIGHT, Vector2i.UP]
## Después, Ocre se queda al lado de su hermano.
const SITIO_OCRE_LUEGO: Vector2i = Vector2i(15, 7)
## La tribu regala el último inicial que falta (como el Abuelo Remo, a nivel de cría).
const BANDERA_INICIAL: StringName = &"forja_regalo_inicial"
const NIVEL_INICIAL: int = 10
const TEXTO_INICIAL_UNO: String = "La tribu guardaba un huevo de los valles, junto al horno grande, para que no pasara frío. Se rompió con el fuego nuevo."
const TEXTO_INICIAL_DOS: String = "La tribu guardaba dos huevos de los valles junto al horno grande. Con el fuego nuevo, se rompieron los dos. Elige uno."
const TEXTO_INICIAL_DA: String = "Llévatelo. Aquí no sabríamos qué darle de comer más que hierro."
const TEXTO_SE_UNE: String = "¡%s se une a tu equipo!"
const TEXTO_AL_CORRAL: String = "Tu equipo está lleno: %s se va al corral."
const ESCENA_ELEGIR: PackedScene = preload("res://scenes/ui/elegir_inicial.tscn")

## Al este, los Campos de Ceniza: la tribu no deja pasar a quien no haya probado el hierro de Óxido.
const TEXTO_SALIDA_ESTE: String = "Más allá de la Forja, el cielo se vuelve gris de ceniza. Al fondo, Tova. La tribu no deja pasar a nadie que no haya vencido a Óxido."
## Lo que se mira en el dibujo.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(15, 6): "El yunque de Óxido, negro y gastado en el centro de tanto golpe.",
	Vector2i(14, 6): "El yunque de Óxido, negro y gastado en el centro de tanto golpe.",
	Vector2i(17, 11): "Un pozo de piedra. El agua está tan lejos que el cubo tarda en sonar.",
	Vector2i(17, 15): "Un carro cargado de piedras blancas. Mineral para los hornos.",
	Vector2i(11, 9): "Martillos, tenazas y limas colgados en orden. Ninguno brilla: los usan todos los días.",
	Vector2i(4, 6): "Una cortina de cuero tapa la entrada de una casa-cueva. Dentro se oye a alguien roncar.",
	Vector2i(7, 4): "Una cortina de cuero tapa la entrada de una casa-cueva. Huele a pan y a hollín.",
	Vector2i(22, 4): "Una cortina de cuero tapa la entrada de una casa-cueva. Alguien martillea dentro.",
	Vector2i(25, 6): "Una cortina de cuero tapa la entrada de una casa-cueva. No contesta nadie.",
}
const CASILLAS_HORNOS: Array[Vector2i] = [Vector2i(11, 5), Vector2i(12, 5), Vector2i(17, 5), Vector2i(19, 5)]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var herrero: Npc = $Entidades/Herrero
@onready var aprendiz: Npc = $Entidades/Aprendiz
@onready var cambalache: Npc = $Entidades/Cambalache
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera
@onready var oxido: Npc = $Entidades/Oxido
@onready var ocre: Npc = $Entidades/Ocre

## Los letreros de los hornos (cambian al encenderse) y los resplandores que tiemblan en sus bocas.
var _letreros_hornos: Array[Interactuable] = []
var _resplandores: Array[Sprite2D] = []


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, articulos_harry())
	cambalache.accion = func(_j: Node) -> void:
		await DonCambalache.atender(self, cambalache, TEXTO_CAMBALACHE_ADIOS)
	herrero.accion = _hablar_herrero
	preparar_entrenador(aprendiz, APRENDIZ)
	oxido.accion = _hablar_oxido
	for datos: Array in [[guerrero, GUERRERO], [guerrera, GUERRERA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void: await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	_cerrar_este(not oxido_vencido())
	if EstadoJuego.bandera(BANDERA_MELLIZOS):
		ocre.colocar(SITIO_OCRE_LUEGO, Vector2i.RIGHT)
		ocre.accion = func(_j: Node) -> void: await ocre.decir(TEXTO_OCRE_LUEGO)
	else:
		_ocultar(ocre)
	if hornos_encendidos():
		_poner_fuego()
	else:
		_poner_frio()
		if EstadoJuego.bandera(BANDERA_JAULAS):
			_encender_al_llegar.call_deferred()
	recibir_derrotado(rufina)


func _escenario_combate() -> String:
	return "oxido"


func _cerrar_este(cerrada: bool) -> void:
	for nombre: String in ["SalidaEste", "SalidaEste2", "SalidaEste3"]:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = TEXTO_SALIDA_ESTE
		salida.activa = not cerrada


func hornos_encendidos() -> bool:
	return EstadoJuego.bandera(BANDERA_HORNOS)


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


func oxido_vencido() -> bool:
	return EstadoJuego.bandera(OXIDO[0])


## La Megapoción se vende desde el 7.º líder (objetos.md).
func articulos_harry() -> Array[Dictionary]:
	var lista: Array[Dictionary] = ARTICULOS_HARRY.duplicate()
	if oxido_vencido():
		lista.append(ARTICULO_MEGAPOCION)
	return lista


func _ocultar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


# ------------------------------------------------------------------ LOS HORNOS

## Hornos fríos: los guerreros no luchan (no tienen con qué templar) y el herrero se queja.
func _poner_frio() -> void:
	herrero.textos = TEXTOS_HERRERO_FRIO
	for casilla: Vector2i in CASILLAS_HORNOS:
		_letreros_hornos.append(poner_examinable(casilla, TEXTO_HORNOS_FRIOS))


func _poner_fuego() -> void:
	for letrero: Interactuable in _letreros_hornos:
		letrero.name += "_viejo"
		letrero.queue_free()
	_letreros_hornos.clear()
	for casilla: Vector2i in CASILLAS_HORNOS:
		poner_examinable(casilla, TEXTO_HORNOS)
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo != null:
		fondo.texture = TexturaHD.cargar(RUTA_FUEGO)
		TexturaHD.filtrar(fondo)
	herrero.textos = TEXTOS_HERRERO_LUEGO if EstadoJuego.bandera(BANDERA_HERRERO) else TEXTOS_HERRERO_FUEGO
	vigilar(guerrero, GUERRERO[0])
	vigilar(guerrera, GUERRERA[0])
	_poner_resplandores()


## Un resplandor que tiembla en la boca de cada horno: el fuego no se queda quieto.
func _poner_resplandores() -> void:
	if not _resplandores.is_empty():
		return
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color(1.0, 0.62, 0.22, 0.55))
	degradado.set_color(1, Color(1.0, 0.35, 0.08, 0.0))
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 48
	textura.height = 32
	var mezcla: CanvasItemMaterial = CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var fondo: Node2D = get_node_or_null(^"Fondo") as Node2D
	for i: int in BOCAS_HORNOS.size():
		var luz: Sprite2D = Sprite2D.new()
		luz.texture = textura
		luz.material = mezcla
		luz.position = BOCAS_HORNOS[i] + Vector2(0, 6)
		if fondo != null:
			luz.z_index = fondo.z_index
			fondo.add_sibling(luz)
		else:
			add_child(luz)
		_resplandores.append(luz)
		var tiembla: Tween = create_tween().set_loops()
		for paso: int in 4:
			var fuerza: float = rng.randf_range(0.65, 1.0)
			var duracion: float = rng.randf_range(0.12, 0.3)
			tiembla.tween_property(luz, "modulate:a", fuerza, duracion)
			tiembla.parallel().tween_property(luz, "scale", Vector2.ONE * (0.9 + fuerza * 0.15), duracion)


func _encender_al_llegar() -> void:
	await encender_hornos()


## Escena 6: los dinos de Fuego vuelven y los hornos se encienden uno a uno; la cámara los mira.
func encender_hornos() -> void:
	if hornos_encendidos():
		return
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await Dialogo.decir(TEXTO_VUELVEN)
	var camara: Camera2D = jugador.camara
	var mira: Tween = create_tween()
	mira.tween_property(camara, "offset", VISTA_HORNOS - jugador.global_position, 1.2) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await mira.finished
	var fondo: Sprite2D = $Fondo as Sprite2D
	var capa: Sprite2D = Sprite2D.new()
	capa.texture = TexturaHD.cargar(RUTA_FUEGO)
	capa.centered = fondo.centered
	capa.position = fondo.position
	capa.z_index = fondo.z_index
	var shader: Shader = Shader.new()
	shader.code = SHADER_APARECE
	var material_capa: ShaderMaterial = ShaderMaterial.new()
	material_capa.shader = shader
	var centros: PackedVector2Array = PackedVector2Array()
	var radios: Array[float] = []
	var origen: Vector2 = fondo.position - (fondo.texture.get_size() / 2.0 if fondo.centered else Vector2.ZERO)
	for boca: Vector2 in BOCAS_HORNOS:
		centros.append(boca - origen - (capa.texture.get_size() / 2.0 if capa.centered else Vector2.ZERO))
		radios.append(0.0)
	material_capa.set_shader_parameter(&"centros", centros)
	material_capa.set_shader_parameter(&"radios", PackedFloat32Array(radios))
	capa.material = material_capa
	fondo.add_sibling(capa)
	TexturaHD.filtrar(capa)
	for i: int in BOCAS_HORNOS.size():
		Sonido.suceso(&"fuego", 1.2)
		var enciende: Tween = create_tween()
		enciende.tween_method(func(r: float) -> void:
			radios[i] = r
			material_capa.set_shader_parameter(&"radios", PackedFloat32Array(radios)), 0.0, RADIO_HORNO, 0.7) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await enciende.finished
		await get_tree().create_timer(0.25).timeout
	await Dialogo.decir(TEXTO_ENCIENDEN)
	# Del resplandor de las bocas a todo el dibujo con fuego.
	var todo: Tween = create_tween()
	todo.tween_method(func(r: float) -> void:
		for i: int in radios.size():
			radios[i] = r
		material_capa.set_shader_parameter(&"radios", PackedFloat32Array(radios)), RADIO_HORNO, 600.0, 1.2)
	await todo.finished
	EstadoJuego.poner_bandera(BANDERA_HORNOS)
	_poner_fuego()
	capa.queue_free()
	var vuelve: Tween = create_tween()
	vuelve.tween_property(camara, "offset", Vector2.ZERO, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await vuelve.finished
	await herrero.decir(TEXTOS_HERRERO_FUEGO)
	EstadoJuego.poner_bandera(BANDERA_HERRERO)
	herrero.textos = TEXTOS_HERRERO_LUEGO
	jugador.bloqueado = false


func _hablar_herrero(_j: Node) -> void:
	await herrero.decir(Array(herrero.textos))
	if hornos_encendidos() and not EstadoJuego.bandera(BANDERA_HERRERO):
		EstadoJuego.poner_bandera(BANDERA_HERRERO)
		herrero.textos = TEXTOS_HERRERO_LUEGO


# ------------------------------------------------------------------ ÓXIDO

func _hablar_oxido(_j: Node) -> void:
	if await revancha_lider(oxido, OXIDO):
		return
	if oxido_vencido():
		if not EstadoJuego.bandera(BANDERA_MELLIZOS) or not EstadoJuego.bandera(BANDERA_TROFEO):
			await escena_mellizos()   # ganó, pero la escena se cortó
		elif not EstadoJuego.bandera(BANDERA_INICIAL):
			await regalar_inicial()
		else:
			await oxido.decir(TEXTO_OXIDO_LUEGO)
		return
	if not hornos_encendidos():
		await oxido.decir(TEXTO_OXIDO_FRIO)
		return
	if not guerreros_vencidos():
		await oxido.decir(TEXTO_OXIDO_GUERREROS)
		return
	if await luchar_entrenador(oxido, OXIDO[0], OXIDO[1], OXIDO[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_OXIDO
		_cerrar_este(false)
		await escena_mellizos()


## Escena 7: llega Ocre con agua del oasis; los mellizos hacen las paces. Óxido da la Red metálica y el
## Martillo de obsidiana, y la tribu entrega el último inicial.
func escena_mellizos() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	if not EstadoJuego.bandera(BANDERA_MELLIZOS):
		await Transicion.a_negro()
		jugador.colocar(SITIO_JUGADOR_MELLIZOS, Vector2i.LEFT)
		oxido.mirar(Vector2i.DOWN)
		ocre.colocar(SITIO_OCRE_LLEGA, Vector2i.UP)
		ocre.visible = true
		ocre.process_mode = Node.PROCESS_MODE_INHERIT
		await Transicion.desde_negro()
		await Dialogo.decir(TEXTO_LLEGA_OCRE)
		await ocre.seguir_ruta(RUTA_OCRE)
		ocre.mirar(Vector2i.UP)
		var quien: Dictionary[String, Npc] = {"ocre": ocre, "oxido": oxido}
		for linea: Array in MELLIZOS:
			await quien[linea[0]].decir(linea[1])
		EstadoJuego.poner_bandera(BANDERA_MELLIZOS)
		await ocre.seguir_ruta([Vector2i.LEFT])
		ocre.mirar(Vector2i.RIGHT)
		ocre.accion = func(_j: Node) -> void: await ocre.decir(TEXTO_OCRE_LUEGO)
		oxido.mirar(Vector2i.RIGHT)
	if not EstadoJuego.bandera(BANDERA_TROFEO):
		await oxido.decir(TEXTO_OXIDO_RED)
		EstadoJuego.agregar_objeto(Objetos.RED_METALICA)
		Sonido.efecto(&"objeto")
		await Dialogo.decir(TEXTO_RECIBE_RED)
		EstadoJuego.agregar_objeto(Objetos.MARTILLO_OBSIDIANA)
		EstadoJuego.poner_bandera(BANDERA_TROFEO)
		Sonido.efecto(&"objeto")
		await Dialogo.decir(TEXTO_RECIBE_TROFEO)
		await oxido.decir(TEXTO_OXIDO_PIEDRA)
	await regalar_inicial()
	jugador.bloqueado = false


## Los iniciales que el jugador todavía no tiene.
static func iniciales_que_faltan() -> Array[StringName]:
	var faltan: Array[StringName] = []
	for id: StringName in EstadoJuego.INICIALES_DD2:
		if not EstadoJuego.dino_capturado(id):
			faltan.append(id)
	return faltan


func regalar_inicial() -> void:
	if EstadoJuego.bandera(BANDERA_INICIAL):
		return
	var faltan: Array[StringName] = iniciales_que_faltan()
	if faltan.is_empty():
		EstadoJuego.poner_bandera(BANDERA_INICIAL)
		return
	jugador.bloqueado = true
	var id: StringName = faltan[0]
	if faltan.size() == 1:
		await oxido.decir(TEXTO_INICIAL_UNO)
	else:
		await oxido.decir(TEXTO_INICIAL_DOS)
		var pantalla: ElegirInicial = ESCENA_ELEGIR.instantiate()
		add_child(pantalla)
		id = await pantalla.elegir(faltan)
		pantalla.queue_free()
	var nombre: String = Catalogo.obtener_especie(id).nombre.to_upper()
	var al_corral: bool = dar_inicial(id)
	Sonido.efecto(&"se_une")
	await Dialogo.decir(TEXTO_AL_CORRAL % nombre if al_corral else TEXTO_SE_UNE % nombre)
	await oxido.decir(TEXTO_INICIAL_DA)
	jugador.bloqueado = false


## Da la cría a nivel 10 (al equipo o, si está lleno, al corral). Devuelve true si fue al corral.
static func dar_inicial(id: StringName) -> bool:
	EstadoJuego.poner_bandera(BANDERA_INICIAL)
	var dino: DinoInstancia = EstadoJuego.crear_dino(id, NIVEL_INICIAL)
	EstadoJuego.anotar_capturado(id)
	if EstadoJuego.equipo_lleno():
		EstadoJuego.guardar_en_corral(dino)
		return true
	EstadoJuego.equipo.append(dino)
	return false
