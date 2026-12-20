extends NivelRio
## Pantano Relámpago (mundo.md 10, mapa 4; historia.md, capítulo 3, escenas 5-7): un pueblo de cabañas sobre las
## raíces de un manglar, bajo un cielo de tormenta. Solo se llega por agua. Los Estruendo han arrancado los hongos
## luminosos que marcan los caminos para iluminar su escenario: todo está a oscuras (el jugador ve solo a su
## alrededor) y únicamente brilla el escenario. Matraca y Pandero abren; vencido Bombo, entienden que sin luz nadie
## encuentra el camino hasta ellos y replantan los hongos: la luz se extiende desde el escenario por todo el
## pantano. Entonces vigilan los 2 guerreros de la Tormenta y, vencidos, Centella, líder 5 (Eléctrico), da el
## Rayo de ámbar. Al final, el concierto: todo el pantano baila delante del escenario.

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"

const PRESENTACION_RUFINA: String = "¡Agua clara, criatura! Aquí estoy, a oscuras como todos. Pasa, que a tus dinos los curo a tientas."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Agua de lluvia del pantano. Hace cosquillas…",
	"¡Listo! Con más chispa que una tormenta.",
]
const TEXTO_RUFINA_ADIOS: String = "Cuidado con las raíces: de noche muerden los tobillos."
const PRESENTACION_HARRY: String = "¡Agua clara! Mi capa de hojas enceradas aguanta hasta esta tormenta. Lo que no se moja, se vende."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que no te caiga un rayo."
## objetos.md, la tienda de Harry en los ríos (la misma que en Tres Ríos).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.SUPERPOCION, "precio": Balance.PRECIO_SUPERPOCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.RED_CUERO, "precio": Balance.PRECIO_RED_CUERO},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

## La vecina perdida (personajes.md), en el muelle donde se desembarca.
const TEXTOS_VECINA: PackedStringArray = ["¡Agua clara! …¿Dónde estoy? Sin hongos no se ve ni el agua."]
const TEXTOS_VECINA_LUZ: PackedStringArray = ["¡Ya veo el camino! Mi casa estaba aquí al lado. Qué vergüenza."]
## El de paso (mundo.md 10, mapa 4): [bandera, equipo, textos]. Lleva luciérnagas: es lo único que alumbra.
const CAZADOR: Array = [&"entrenador_pantano_cazador", [[&"voltardilla", 19], [&"voltardilla", 19]], {
	"reto": ["¡Agua clara! Cuando hay tormenta, los Voltardilla se suben a los árboles. Listos.",
		"Los míos, no. ¡Los míos luchan!"],
	"vencido": "Se me escaparon las luciérnagas. Y el combate.",
	"despues": "Mis luciérnagas alumbran poco, pero alumbran. Por eso no las suelto.",
	"gana": "¡Atrapado! Como una luciérnaga.",
}]

## Los Estruendo (personajes.md), con sus miembros nuevos: [bandera, equipo, textos].
const MATRACA: Array = [&"entrenador_estruendo_matraca", [[&"voltardilla", 19]], {
	"reto": "¡¡Más luz, más fama!!",
	"vencido": "¡¡Se me apagó la fama!!",
	"despues": "Bombo dice que con luz viene la gente. …¿Dónde está la gente?",
	"gana": "¡¡Más fama para mí!!",
}]
const PANDERO: Array = [&"entrenador_estruendo_pandero", [[&"ferroboa", 19], [&"spirokraken", 19]], {
	"reto": ["¡Este concierto lo verá todo el pantano!", "…Cuando llegue alguien. ¡Mientras, lucha!"],
	"ultimo": "¡Spirokraken, al ritmo!",
	"vencido": "Me he salido del compás.",
	"despues": "Bombo toca el último. Siempre toca el último.",
	"gana": "¡Pam-pam-PAM! ¡Bis!",
}]
const BOMBO: Array = [&"entrenador_estruendo_bombo_pantano", [[&"ictiorey", 19], [&"ferroboa", 20]], {
	"reto": "¡¡TÚ OTRA VEZ!! ¡Esta vez el escenario es más grande!",
	"ultimo": ["¡¡QUE SE APAGUEN LAS LUCES!!", "…No, espera, que no se apaguen. ¡¡FERROBOA, AL ESCENARIO!!"],
	"vencido": "…¿Otra vez se acabó el concierto?",
	"despues": "¡Los hongos ya están en los caminos! ¡Que venga TODO el pantano!",
	"gana": "¡¡BUM!! ¡Más luz, más público!",
}]
const TEXTO_BOMBO_TELONEROS: String = "¡Eh, eh! ¡Matraca y Pandero abren el concierto! Las estrellas tocan al final."
## Vencido Bombo (historia.md, escena 5).
const TEXTOS_BOMBO_LUZ: Array[String] = [
	"…El escenario brilla. Pero no ha venido nadie.",
	"Claro. Si nos llevamos la luz… nadie encuentra el camino hasta nosotros.",
	"¡¡Estruendo!! ¡Los hongos, a los caminos! ¡Que venga TODO el pantano!",
]
const TEXTO_REPLANTAN: String = "Los Estruendo replantan los hongos por los caminos…"
const TEXTO_SE_ILUMINA: String = "…y el pantano se ilumina de verde y azul."
const BANDERA_LUZ: StringName = &"pantano_hongos_replantados"
## Platillo y Cascabel tocan en el escenario, pero ya no luchan.
const TEXTOS_PLATILLO: PackedStringArray = ["¡¡CRASH!! Uy. Con tan poca luz me choco con todo."]
const TEXTOS_PLATILLO_LUZ: PackedStringArray = ["¡La gente viene! ¡Que venga TODA!"]
const TEXTOS_CASCABEL: PackedStringArray = ["Chin-chin… Desde aquí arriba se ve todo. Ahí abajo, nada."]
const TEXTOS_CASCABEL_LUZ: PackedStringArray = ["¡Chin-chin! Con los hongos, el pantano parece un cielo de noche."]

## Guerreros de la tribu de la Tormenta: [bandera, equipo, textos].
const GUERRERO: Array = [&"entrenador_tormenta_guerrero", [[&"voltardilla", 20], [&"ferroboa", 20]], {
	"reto": "Aquí se lucha con la tormenta encima. Si te cae un rayo, mala suerte.",
	"ultimo": "¡Ferroboa, que corra la chispa!",
	"vencido": "Me cayó el rayo a mí. Mala suerte.",
	"despues": "Centella te espera en su cabaña. Sube por los tablones.",
	"gana": "¡Fulminado!",
}]
const GUERRERA: Array = [&"entrenador_tormenta_guerrera", [[&"gigactopus", 20]], {
	"reto": "Mi Gigactopus tiene ocho brazos y en cada uno, una chispa.",
	"vencido": "Ocho brazos y ni uno sirvió.",
	"despues": "Ahora sí se ve el pantano. Así da gusto luchar.",
	"gana": "¡Ocho chispas! ¿Las contaste?",
}]
## Centella, líder 5 (mundo.md 4.1): Fulgopetauro 19, Gigactopus 20, Uthabite 20 y su as, Tormentoboa 21.
const CENTELLA: Array = [&"lider_centella_vencida",
		[[&"fulgopetauro", 19], [&"gigactopus", 20], [&"uthabite", 20], [&"tormentoboa", 21]], {
	"reto": "¡Agua clara! Ya se ve. Y aquí, cuando hay tormenta… se lucha.",
	"ultimo": "¡Tormentoboa! ¡Que retumbe el pantano!",
	"vencido": "¡Y corriente! Has caído como un rayo.",
	"despues": "Más allá del pantano, el agua se acaba. Empieza la arena.",
	"gana": "La tormenta siempre gana. Vuelve cuando seas un rayo.",
}]
const NOMBRE_CENTELLA: String = "Centella"
const BANDERA_TROFEO: StringName = &"trofeo_rayo_ambar"
const TEXTO_CENTELLA_OSCURO: String = "¡Agua clara! Con el pantano a oscuras nadie llega a mi cabaña. Ni tú."
const TEXTO_CENTELLA_GUERREROS: String = "Primero, mis guerreros. Bajo la tormenta se lucha en orden."
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste el RAYO DE ÁMBAR, el trofeo de la tribu!"
## La piedrita roja del premio: otra pista de los cristales de Sekita (historia.md, capítulo 3, escena 6).
const TEXTO_CENTELLA_PIEDRA: Array[String] = [
	"¿Oyes eso? La piedrita zumba. Y con las otras, zumba más. Yo sé de ritmos… y ese no me gusta.",
	"No es el ritmo de una tormenta. Es como un corazón que late solo, sin cuerpo. Como si alguien, muy lejos, estuviera esperando.",
]
## Delante de la cabaña de Centella se lucha con los relámpagos de fondo.
const ZONA_CENTELLA: Rect2i = Rect2i(18, 6, 6, 4)

## El concierto (historia.md, escena 7).
const BANDERA_CONCIERTO: StringName = &"pantano_concierto_visto"
const TEXTOS_CONCIERTO: Array[String] = ["¡¡FORASTERO!! ¡Esta canción va por ti!"]
const TEXTO_SALUDO_BOMBO: String = "Bombo te hace el saludo del río, con la mano como un pez."
const TEXTO_AGUA_CLARA: String = "¡Agua clara!"
const TEXTO_DEVUELVES: String = "Le devuelves el saludo, con la mano como un pez: \"¡Y corriente!\""
const TEXTO_BAILAN: String = "Todo el pantano baila al ritmo de los Estruendo hasta que amanece."
## Dónde se pone cada uno en el concierto: los Estruendo en el escenario y el pueblo delante, en las pasarelas.
const SITIOS_CONCIERTO: Dictionary[String, Array] = {
	"Bombo": [Vector2i(23, 14), Vector2i.LEFT], "Matraca": [Vector2i(21, 15), Vector2i.LEFT],
	"Pandero": [Vector2i(25, 14), Vector2i.LEFT], "Platillo": [Vector2i(24, 16), Vector2i.LEFT],
	"Cascabel": [Vector2i(22, 16), Vector2i.LEFT],
	"Rufina": [Vector2i(17, 12), Vector2i.RIGHT], "Harry": [Vector2i(16, 12), Vector2i.RIGHT],
	"Vecina": [Vector2i(18, 12), Vector2i.DOWN], "Cazador": [Vector2i(15, 12), Vector2i.RIGHT],
	"Guerrero": [Vector2i(14, 12), Vector2i.RIGHT], "Guerrera": [Vector2i(13, 12), Vector2i.RIGHT],
	"Centella": [Vector2i(18, 13), Vector2i.RIGHT],
}
const SITIO_JUGADOR_CONCIERTO: Vector2i = Vector2i(19, 14)
const SEGUNDOS_COMPAS: float = 0.42

## Lo que se mira en el dibujo.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(21, 5): "La cabaña de Centella. Junto a la puerta cuelga un bastón quemado por un rayo.",
	Vector2i(15, 5): "Una cesta de juncos tejida bien apretada: no le entra ni una gota.",
	Vector2i(16, 7): "Redes de pesca puestas a secar. Con esta humedad, no se secan nunca.",
	Vector2i(17, 7): "Redes de pesca puestas a secar. Con esta humedad, no se secan nunca.",
	Vector2i(10, 13): "Una canoa amarrada a las raíces. Tiene un charco dentro.",
}
## Los tambores del escenario, al fondo (fila 13): se pasa por delante de ellos. Los de 21 y 24 quedan detrás de
## Matraca y Bombo, que no se mueven de ahí: se examinan los tres que dan a la pasarela libre.
const CASILLAS_TAMBORES: Array[Vector2i] = [Vector2i(22, 13), Vector2i(23, 13), Vector2i(25, 13)]
const TEXTO_TAMBOR: String = "Un tambor enorme de piel de Mamuthus, con hongos luminosos pegados. ¡BUM!"

## La oscuridad y la luz.
const RUTA_LUZ: String = "res://assets/sprites/mapas/pantano_relampago_luz.png"
const RUTA_HONGOS: String = "res://assets/sprites/mapas/pantano_relampago_hongos.png"
const COLOR_OSCURO: Color = Color(0.16, 0.18, 0.30)
const COLOR_NOCHE: Color = Color(0.80, 0.85, 0.97)
const COLOR_RELAMPAGO: Color = Color(0.92, 0.94, 1.0)
const CENTRO_ESCENARIO: Vector2 = Vector2(376, 232)
const RADIO_FINAL: float = 640.0
const SHADER_APARECE: String = """
shader_type canvas_item;
uniform vec2 centro;
uniform float radio = 4000.0;
varying vec2 local;
void vertex() { local = VERTEX; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.a *= 1.0 - smoothstep(radio - 56.0, radio, distance(local, centro));
	COLOR = c;
}
"""
## Los hongos brillan con una onda lenta que recorre el pantano.
const SHADER_HONGOS: String = """
shader_type canvas_item;
render_mode blend_add;
uniform vec2 centro;
uniform float radio = 4000.0;
varying vec2 local;
void vertex() { local = VERTEX; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float onda = 0.45 + 0.4 * sin(TIME * 1.7 + local.x * 0.045 + local.y * 0.03);
	float visible = 1.0 - smoothstep(radio - 56.0, radio, distance(local, centro));
	COLOR = vec4(c.rgb, c.a * onda * visible);
}
"""

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var vecina: Npc = $Entidades/Vecina
@onready var cazador: Npc = $Entidades/Cazador
@onready var matraca: Npc = $Entidades/Matraca
@onready var pandero: Npc = $Entidades/Pandero
@onready var bombo: Npc = $Entidades/Bombo
@onready var platillo: Npc = $Entidades/Platillo
@onready var cascabel: Npc = $Entidades/Cascabel
@onready var centella: Npc = $Entidades/Centella
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera

var oscuridad: CanvasModulate
var luz_jugador: PointLight2D
var luces: Array[PointLight2D] = []
var hongos: Sprite2D
var tormenta: Timer
var ritmo: Timer
var _compas: int = 0


func _ready() -> void:
	super()
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	preparar_entrenador(cazador, CAZADOR)
	preparar_entrenador(matraca, MATRACA)
	preparar_entrenador(pandero, PANDERO)
	bombo.accion = _hablar_bombo
	for datos: Array in [[guerrero, GUERRERO], [guerrera, GUERRERA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void: await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
	centella.accion = _hablar_centella
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	for casilla: Vector2i in CASILLAS_TAMBORES:
		poner_examinable(casilla, TEXTO_TAMBOR)
	oscuridad = CanvasModulate.new()
	oscuridad.name = "Oscuridad"
	add_child(oscuridad)
	if hay_luz():
		_poner_luz()
	else:
		_poner_oscuridad()
	_empezar_tormenta()
	recibir_derrotado(rufina)


func _escenario_combate() -> String:
	if jugador != null and ZONA_CENTELLA.has_point(jugador.casilla):
		return "centella"
	return "pantano"


func hay_luz() -> bool:
	return EstadoJuego.bandera(BANDERA_LUZ)


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


func centella_vencida() -> bool:
	return EstadoJuego.bandera(CENTELLA[0])


func _ocultar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


# ------------------------------------------------------------------ OSCURIDAD Y LUZ

## A oscuras: el jugador ve un poco a su alrededor, el cazador lleva sus luciérnagas y el escenario brilla.
func _poner_oscuridad() -> void:
	oscuridad.color = COLOR_OSCURO
	vecina.textos = TEXTOS_VECINA
	platillo.textos = TEXTOS_PLATILLO
	cascabel.textos = TEXTOS_CASCABEL
	_ocultar(guerrero)
	_ocultar(guerrera)
	luz_jugador = _luz(Color(0.80, 0.88, 1.0), 46.0, 0.85)
	jugador.add_child(luz_jugador)
	var luciernagas: PointLight2D = _luz(Color(0.70, 1.0, 0.45), 26.0, 0.7)
	luciernagas.position = Vector2(0, -12)
	cazador.add_child(luciernagas)
	_latir(luciernagas, 0.35, 0.8, 0.6)
	# El escenario: dos focos de colores que laten a destiempo y una luz blanca encima.
	for datos: Array in [[Vector2(-40, -8), Color(1.0, 0.55, 0.75), 0.0], [Vector2(40, -8), Color(1.0, 0.85, 0.40), 0.45],
			[Vector2(0, -24), Color(0.85, 0.95, 1.0), 0.2]]:
		var foco: PointLight2D = _luz(datos[1], 92.0, 1.1)
		foco.position = CENTRO_ESCENARIO + datos[0]
		add_child(foco)
		luces.append(foco)
		_latir(foco, 0.7, 1.25, 0.9, datos[2])


## Con los hongos replantados: el dibujo con luz, los hongos que brillan y una noche suave.
func _poner_luz() -> void:
	oscuridad.color = COLOR_NOCHE
	vecina.textos = TEXTOS_VECINA_LUZ
	platillo.textos = TEXTOS_PLATILLO_LUZ
	cascabel.textos = TEXTOS_CASCABEL_LUZ
	_cambiar_fondo()
	hongos = _capa(RUTA_HONGOS, SHADER_HONGOS, RADIO_FINAL * 4.0)
	vigilar(guerrero, GUERRERO[0])
	vigilar(guerrera, GUERRERA[0])


func _cambiar_fondo() -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo != null:
		fondo.texture = TexturaHD.cargar(RUTA_LUZ)
		TexturaHD.filtrar(fondo)


## Una capa del tamaño del mapa encima del fondo (debajo de la gente), con el shader que la hace aparecer.
func _capa(ruta: String, codigo: String, radio: float) -> Sprite2D:
	var fondo: Sprite2D = get_node(^"Fondo") as Sprite2D
	var capa: Sprite2D = Sprite2D.new()
	capa.texture = TexturaHD.cargar(ruta)
	capa.centered = false
	capa.position = fondo.position
	capa.z_index = fondo.z_index
	var shader: Shader = Shader.new()
	shader.code = codigo
	var material_capa: ShaderMaterial = ShaderMaterial.new()
	material_capa.shader = shader
	material_capa.set_shader_parameter(&"centro", CENTRO_ESCENARIO - fondo.position)
	material_capa.set_shader_parameter(&"radio", radio)
	capa.material = material_capa
	fondo.add_sibling(capa)
	TexturaHD.filtrar(capa)
	return capa


func _luz(color: Color, radio: float, energia: float) -> PointLight2D:
	var luz: PointLight2D = PointLight2D.new()
	luz.texture = AtmosferaNivel._obtener_textura_luz()
	luz.texture_scale = radio / 32.0
	luz.color = color
	luz.energy = energia
	return luz


func _latir(luz: PointLight2D, minimo: float, maximo: float, segundos: float, retraso: float = 0.0) -> void:
	var tween: Tween = luz.create_tween().set_loops()
	if retraso > 0.0:
		luz.energy = minimo
		tween.tween_interval(retraso)
	tween.tween_property(luz, "energy", maximo, segundos).set_trans(Tween.TRANS_SINE)
	tween.tween_property(luz, "energy", minimo, segundos).set_trans(Tween.TRANS_SINE)


## Relámpagos de vez en cuando: el pantano se ilumina un instante y, poco después, truena.
func _empezar_tormenta() -> void:
	tormenta = Timer.new()
	tormenta.name = "Tormenta"
	tormenta.one_shot = true
	add_child(tormenta)
	tormenta.timeout.connect(_relampago)
	tormenta.start(rng.randf_range(4.0, 9.0))


func _relampago() -> void:
	tormenta.start(rng.randf_range(9.0, 18.0))
	if jugador == null or jugador.bloqueado or get_node_or_null(^"PantallaCombate") != null:
		return
	var base: Color = oscuridad.color
	var destello: Tween = create_tween()
	destello.tween_property(oscuridad, "color", COLOR_RELAMPAGO, 0.05)
	destello.tween_property(oscuridad, "color", base, 0.12)
	destello.tween_property(oscuridad, "color", COLOR_RELAMPAGO, 0.04)
	destello.tween_property(oscuridad, "color", base, 0.6)
	destello.tween_interval(0.5)
	destello.tween_callback(Sonido.suceso.bind(&"trueno", 2.5))


# ------------------------------------------------------------------ LOS ESTRUENDO

func _hablar_bombo(_j: Node) -> void:
	if EstadoJuego.bandera(BOMBO[0]):
		if not hay_luz():
			await replantar_hongos()   # ganó, pero la escena se cortó
		else:
			await bombo.decir(BOMBO[2]["despues"])
		return
	if not (EstadoJuego.bandera(MATRACA[0]) and EstadoJuego.bandera(PANDERO[0])):
		await bombo.decir(TEXTO_BOMBO_TELONEROS)
		return
	if await luchar_entrenador(bombo, BOMBO[0], BOMBO[1], BOMBO[2]):
		await replantar_hongos()


## Escena 5: Bombo entiende por qué no viene nadie y los Estruendo replantan los hongos. La luz sale del
## escenario y se extiende por los caminos hasta cubrir el pantano; luego aparecen los guerreros de Centella.
func replantar_hongos() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	for linea: String in TEXTOS_BOMBO_LUZ:
		await bombo.decir(linea)
	for npc: Npc in [matraca, pandero, bombo, platillo, cascabel]:
		npc.saltar()
	Sonido.suceso(&"tambor_piel", 1.5)
	await Dialogo.decir(TEXTO_REPLANTAN)
	var fondo_luz: Sprite2D = _capa(RUTA_LUZ, SHADER_APARECE, 0.0)
	hongos = _capa(RUTA_HONGOS, SHADER_HONGOS, 0.0)
	Sonido.suceso(&"destello", 3.0)
	var luz: Tween = create_tween().set_parallel()
	for capa: Sprite2D in [fondo_luz, hongos]:
		luz.tween_property(capa.material, "shader_parameter/radio", RADIO_FINAL, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	luz.tween_property(oscuridad, "color", COLOR_NOCHE, 3.6)
	if luz_jugador != null:
		luz.tween_property(luz_jugador, "energy", 0.0, 2.0)
	for foco: PointLight2D in luces:
		foco.create_tween().tween_property(foco, "energy", 0.0, 3.0)
	await luz.finished
	_cambiar_fondo()
	fondo_luz.queue_free()
	(hongos.material as ShaderMaterial).set_shader_parameter(&"radio", RADIO_FINAL * 4.0)
	for foco: PointLight2D in luces:
		foco.queue_free()
	luces.clear()
	if luz_jugador != null:
		luz_jugador.queue_free()
		luz_jugador = null
	EstadoJuego.poner_bandera(BANDERA_LUZ)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_SE_ILUMINA)
	vecina.textos = TEXTOS_VECINA_LUZ
	platillo.textos = TEXTOS_PLATILLO_LUZ
	cascabel.textos = TEXTOS_CASCABEL_LUZ
	var llegan: Tween = create_tween().set_parallel()
	for datos: Array in [[guerrero, Vector2i(16, 8), Vector2i.RIGHT], [guerrera, Vector2i(20, 9), Vector2i.LEFT]]:
		var npc: Npc = datos[0]
		npc.colocar(datos[1], datos[2])
		npc.modulate.a = 0.0
		npc.visible = true
		npc.process_mode = Node.PROCESS_MODE_INHERIT
		llegan.tween_property(npc, "modulate:a", 1.0, 0.5)
	await llegan.finished
	vigilar(guerrero, GUERRERO[0])
	vigilar(guerrera, GUERRERA[0])
	jugador.bloqueado = false


# ------------------------------------------------------------------ CENTELLA

func _hablar_centella(_j: Node) -> void:
	if await revancha_lider(centella, CENTELLA):
		return
	if centella_vencida():
		if not EstadoJuego.bandera(BANDERA_TROFEO):
			await dar_trofeo()   # ganó, pero la entrega se cortó
		elif not EstadoJuego.bandera(BANDERA_CONCIERTO):
			await concierto()
		else:
			await centella.decir(CENTELLA[2]["despues"])
		return
	if not hay_luz():
		await centella.decir(TEXTO_CENTELLA_OSCURO)
		return
	if not guerreros_vencidos():
		await centella.decir(TEXTO_CENTELLA_GUERREROS)
		return
	centella.set_meta(&"ya_te_vio", true)
	if await luchar_entrenador(centella, CENTELLA[0], CENTELLA[1], CENTELLA[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_CENTELLA
		await dar_trofeo()


## Escena 6: el Rayo de ámbar, la piedrita que zumba y, después, el concierto.
func dar_trofeo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await centella.decir(CENTELLA[2]["despues"])
	EstadoJuego.agregar_objeto(Objetos.RAYO_AMBAR)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	await centella.decir(TEXTO_CENTELLA_PIEDRA)
	await concierto()


## Escena 7: todo el pantano delante del escenario. Los Estruendo tocan, la gente baila, Bombo saluda al jugador
## y él le devuelve el saludo. Al acabar, cada uno vuelve a su sitio.
func concierto() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await Transicion.a_negro()
	var antes: Dictionary[Npc, Array] = {}
	var bailan: Array[Npc] = []
	for nombre: String in SITIOS_CONCIERTO:
		var npc: Npc = get_node("Entidades/" + nombre) as Npc
		antes[npc] = [npc.casilla, npc.direccion, npc.visible]
		npc.visible = true
		npc.modulate.a = 1.0
		npc.colocar(SITIOS_CONCIERTO[nombre][0], SITIOS_CONCIERTO[nombre][1])
		bailan.append(npc)
	var antes_jugador: Array = [jugador.casilla, jugador.direccion]
	jugador.colocar(SITIO_JUGADOR_CONCIERTO, Vector2i.RIGHT)
	_empezar_ritmo(bailan)
	await Transicion.desde_negro()
	await bombo.decir(TEXTOS_CONCIERTO)
	await Dialogo.decir(TEXTO_SALUDO_BOMBO)
	bombo.saltar()
	await bombo.decir(TEXTO_AGUA_CLARA)
	await Dialogo.decir(TEXTO_DEVUELVES)
	await jugador.celebrar()
	await Dialogo.decir(TEXTO_BAILAN)
	EstadoJuego.poner_bandera(BANDERA_CONCIERTO)
	await Transicion.a_negro()
	ritmo.queue_free()
	ritmo = null
	for npc: Npc in antes:
		npc.colocar(antes[npc][0], antes[npc][1])
		npc.visible = antes[npc][2]
	jugador.colocar(antes_jugador[0], antes_jugador[1])
	await Transicion.desde_negro()
	jugador.bloqueado = false


## Los tambores marcan el compás y la gente salta a destiempo, unos en un golpe y otros en el siguiente.
func _empezar_ritmo(bailan: Array[Npc]) -> void:
	ritmo = Timer.new()
	ritmo.name = "Ritmo"
	ritmo.wait_time = SEGUNDOS_COMPAS
	add_child(ritmo)
	ritmo.timeout.connect(func() -> void:
		_compas += 1
		if _compas % 2 == 0:
			Sonido.suceso(&"tambor_piel", 0.5)
		for i: int in bailan.size():
			if (i + _compas) % 2 == 0 and is_instance_valid(bailan[i]):
				bailan[i].saltar())
	ritmo.start()
