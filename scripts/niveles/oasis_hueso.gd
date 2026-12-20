extends NivelDesierto
## Oasis Hueso (mundo.md 11, mapa 2; historia.md, capítulo 4, escenas 2-4): tiendas color arena alrededor de un
## oasis casi seco, bajo las costillas de un esqueleto gigante. Río arriba, los Buitres Polvo y Grava cierran el
## cauce con una presa de rocas y troncos. A la entrada espera el tipo raro, con sus seis dinos sin entrenar. La
## Abuela Arena cuenta, dibujando en la arena, lo que pasó en Dino-dots 1. Vencidos los dos Buitres, la presa se
## abre: el agua baja por el cauce y llena el oasis, la Aguadora regala una Megapoción y aparecen los 2 guerreros
## de la Arena. Vencidos, Ocre, líder 6 (Tierra), da el Sol de arena; Tova tiembla, la Abuela habla de las
## cuatro bestias antiguas y la tribu enseña a volar.

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"
const PRESENTACION_RUFINA: String = "¡Criatura! Hasta aquí he llegado, con la lengua como una suela. Pasa, que a tus dinos los curo a la sombra."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Un trago de agua del cántaro… la poca que queda.",
	"¡Listo! Frescos como una noche en el desierto.",
]
const TEXTO_RUFINA_ADIOS: String = "Bebe agua aunque no tengas sed. Aquí la sed llega tarde y llega de golpe."
const PRESENTACION_HARRY: String = "¡Que los huesos te guíen! Hasta en la arena hay quien compra. Y yo, que vendo."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que no te roben los Buitres lo que me compraste."
## objetos.md: la tienda de Harry en el desierto (la Megapoción se vende desde el 7.º líder).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.SUPERPOCION, "precio": Balance.PRECIO_SUPERPOCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.RED_CUERO, "precio": Balance.PRECIO_RED_CUERO},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.RAIZ_VIGOROSA, "precio": Balance.PRECIO_RAIZ_VIGOROSA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

## Al llegar se apunta para la guía del mapa de mamá.
const BANDERA_LLEGADA: StringName = &"oasis_alcanzado"

## El tipo raro (historia.md, escena 2): seis dinos de tipos distintos, más flojos que los del jugador.
const TIPO_RARO: Array = [&"entrenador_oasis_tipo_raro",
		[[&"voltardilla", 17], [&"criolophus", 17], [&"pterocatcher", 17], [&"brontopress", 18],
		[&"pachydomo", 18], [&"ictiorey", 18]], {
	"reto": [
		"¡Tú otra vez! No sé ni cómo llegué hasta aquí. Iba detrás de un dino y, cuando me di cuenta… arena.",
		"Pero mira: ya tengo un montón de dinos. De colores, con poderes… ¡de todo! Por eso me persiguen los Buitres.",
		"¿A ver quién tiene más?",
	],
	"vencido": "Ey, ey, ey, ey…",
	"despues": "…",
	"gana": "¡Seis! ¡Tengo seis! Cuenta, cuenta.",
}]
const TEXTOS_TIPO_RARO_ADIOS: Dictionary[String, Array] = {
	"hombre": ["Pero si tú eras el tonto…", "¿O el tonto seré yo?", "Espabila, pringao…"],
	"mujer": ["Pero si tú eras la tonta…", "¿O el tonto seré yo?", "Espabila, pringada…"],
}
const TEXTO_TIPO_RARO_SE_VA: String = "El tipo raro se va corriendo detrás de un dino, sudando a chorros bajo sus pieles."

## La Abuela Arena (personajes.md): cuenta Dino-dots 1 dibujando en la arena, y borra el dibujo al terminar.
const BANDERA_ABUELA: StringName = &"oasis_abuela_contado"
const TEXTO_ABUELA_EMPIEZA: String = "Siéntate. Te cuento lo que pasó antes de todo."
## [línea, dibujo que aparece con ella (0 volcán, 1 muchacho, 2 Sekita; -1 ninguno)].
const HISTORIA_ABUELA: Array = [
	["", 0],
	["Hace miles de años, {un} de un prado lejano subió a la cima de un volcán con sus dinos.", 1],
	["Arriba {lo} esperaba Sekita, un sabio que quería ser dueño del mundo. Tenía dos bestias que no eran dinos.", 2],
	["{El} luchó con todo lo que tenía… y cayó.", -1],
	["Sekita le quitó su bestia. Y con ella, rompió el mundo.", -1],
]
## Si el jugador es chica, la historia es de una muchacha (historia.md).
const QUIEN_ABUELA: Dictionary[String, Dictionary] = {
	"hombre": {"un": "un muchacho", "lo": "lo", "El": "El muchacho"},
	"mujer": {"un": "una muchacha", "lo": "la", "El": "La muchacha"},
}
const TEXTO_ABUELA_BORRA: String = "La Abuela Arena borra el dibujo con la mano."
const TEXTO_ABUELA_FIN: String = "Por eso aquí no confiamos en nadie. El último que confió… perdió."
const TEXTO_ABUELA_TOVA: String = "Tova despierta… Las cuatro bestias antiguas también. Lo cuentan los sabios: búscalos."
const RUTA_DIBUJOS: String = "res://assets/sprites/cinematica/dd2_dibujos_arena.png"
## La misma arena sin los surcos: los dibujos se trazan encima.
const RUTA_ARENA_LISA: String = "res://assets/sprites/cinematica/dd2_dibujos_arena_lisa.png"
## Dónde está cada dibujo en el de la arena (fracción del ancho): el volcán, el muchacho y Sekita.
const TROZOS_DIBUJO: Array[Vector2] = [Vector2(0.0, 0.36), Vector2(0.36, 0.62), Vector2(0.62, 1.0)]

## Los Buitres de la presa (personajes.md): Polvo, Phorusrhacos 21; Grava, Minmetal 21 y Carnivex 22.
const POLVO: Array = [&"buitre_presa_polvo", [[&"phorusrhacos", 21]], {
	"reto": "Esto es nuestro. Lárgate.",
	"vencido": "…Se me cayó la máscara. No mires.",
	"despues": "Grava. Grava, haz algo.",
	"gana": "Te dije que te largaras.",
}]
const GRAVA: Array = [&"buitre_presa_grava", [[&"minmetal", 21], [&"carnivex", 22]], {
	"reto": "Aquí manda el que tiene dinos. Y tú vas a tener menos.",
	"ultimo": "¡Carnivex! ¡Quémalo todo!",
	"vencido": "Hm. Hoy mandas tú.",
	"despues": "La jefa tiene todos los dinos en el cañón. A ver si te atreves.",
	"gana": "¿Ves? Ahora tienes menos.",
}]
const TEXTO_GRAVA_PRIMERO: String = "Primero Polvo. Que aprenda."
const TEXTO_GRAVA_HUYE: String = "La jefa tiene todos los dinos en el cañón. A ver si te atreves."
const TEXTO_HUYEN: String = "Polvo y Grava huyen hacia el cañón."
const TEXTO_PRESA: String = "Las rocas de la presa ceden… ¡y el agua baja por el cauce!"
const TEXTO_OASIS_LLENO: String = "El agua vuelve a Oasis Hueso."
const BANDERA_PRESA: StringName = &"oasis_presa_abierta"
## Cuando el agua llega, se oye el río; el agua sale de la presa y se extiende hasta llenar el oasis.
const RUTA_AGUA: String = "res://assets/sprites/mapas/oasis_hueso_agua.png"
const CENTRO_PRESA: Vector2 = Vector2(72, 56)
const RADIO_AGUA: float = 420.0
const SHADER_APARECE: String = """
shader_type canvas_item;
uniform vec2 centro;
uniform float radio = 4000.0;
varying vec2 local;
void vertex() { local = VERTEX; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.a *= 1.0 - smoothstep(radio - 40.0, radio, distance(local, centro));
	COLOR = c;
}
"""
## Las casillas que se llenan (el cauce y el oasis), sacadas del dibujo con agua.
const CASILLAS_AGUA: Array[Vector2i] = [
	Vector2i(5, 5), Vector2i(5, 6), Vector2i(6, 6), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7),
	Vector2i(8, 8), Vector2i(9, 8), Vector2i(10, 9), Vector2i(11, 9),
]
const OASIS_AGUA: Rect2i = Rect2i(10, 10, 9, 4)
## Del rectángulo del oasis, las esquinas que siguen siendo orilla en el dibujo.
const ORILLA_OASIS: Array[Vector2i] = [Vector2i(10, 10), Vector2i(18, 10), Vector2i(10, 13), Vector2i(11, 13), Vector2i(18, 13)]
## Desde aquí se ve bajar el agua; después, la Aguadora busca al jugador en la orilla del pueblo (el lado de la
## presa queda al otro lado del arroyo).
const SITIO_VISTA_PRESA: Vector2i = Vector2i(3, 7)
const SITIO_JUGADOR_PRESA: Vector2i = Vector2i(9, 11)
const SITIO_AGUADORA_LLEGA: Vector2i = Vector2i(9, 12)
## Con el oasis lleno, la Abuela se sienta en la orilla, junto a las costillas.
const SITIO_ABUELA_AGUA: Vector2i = Vector2i(18, 9)

## La Aguadora (personajes.md): al volver el agua, regala la Megapoción.
const BANDERA_AGUADORA: StringName = &"oasis_regalo_aguadora"
const TEXTOS_AGUADORA: PackedStringArray = ["El agua ya no llega. Y quien se queja, se queda sin dino."]
const TEXTO_AGUADORA_REGALO: String = "Tú nos devolviste el agua. Aquí el agua vale más que el oro."
const TEXTO_RECIBE_MEGAPOCION: String = "¡Recibiste una MEGAPOCIÓN!"
const TEXTOS_AGUADORA_LUEGO: PackedStringArray = ["Los cántaros pesan otra vez. Da gusto que pesen."]
const TEXTOS_NINO: PackedStringArray = ["Mi padre dice que los forasteros traen problemas. ¿Traes problemas?"]
const TEXTOS_NINO_AGUA: PackedStringArray = ["¡Agua! Sí que traías problemas… pero para los Buitres."]

## Guerreros de la Arena (Tierra): [bandera, equipo, textos].
const GUERRERO: Array = [&"entrenador_arena_guerrero", [[&"saberbeast", 22], [&"arctodus", 22]], {
	"reto": "Ocre no lucha con cualquiera. Primero, la arena.",
	"ultimo": "¡Arctodus! ¡Entiérralo!",
	"vencido": "La arena se me metió en los ojos. Eso digo yo.",
	"despues": "Ocre está junto al agua. Ahora sí, ve.",
	"gana": "La arena no perdona.",
}]
const GUERRERA: Array = [&"entrenador_arena_guerrera", [[&"mamuthus", 22], [&"carnopress", 23]], {
	"reto": "Me llamo como mi lanza: no tengo nombre. ¡En guardia!",
	"ultimo": "¡Carnopress! ¡Que tiemble el suelo!",
	"vencido": "…Buena tierra pisas.",
	"despues": "Ocre te espera. No la hagas esperar: no le gusta.",
	"gana": "Vuelve cuando pises más fuerte.",
}]
## Ocre, líder 6 (personajes.md): Tundruthus 22, Meganflow 22, Diploquake 23, Deltaspino 23 y su as, Titanis 24.
const OCRE: Array = [&"lider_ocre_vencida",
		[[&"tundruthus", 22], [&"meganflow", 22], [&"diploquake", 23], [&"deltaspino", 23], [&"titanis", 24]], {
	"reto": "…Has hecho lo que no hizo nadie. Te debo un combate.",
	"ultimo": "¡Titanis! ¡Que se abra la tierra!",
	"vencido": "Duro como la piedra. Está bien.",
	"despues": "Mi hermano está en la Forja. No nos hablamos. Pero si los Buitres llegaron aquí… allí también.",
	"gana": "La tierra no se mueve por cualquiera. Vuelve más pesado.",
}]
const NOMBRE_OCRE: String = "Ocre"
const TEXTO_OCRE_SECO: String = "No lucho con forasteros. Y menos ahora. Mi tribu no tiene ni agua ni dinos."
const TEXTO_OCRE_GUERREROS: String = "Primero, mis guerreros. Aquí se gana el derecho a pisar la arena."
const BANDERA_TROFEO: StringName = &"trofeo_sol_arena"
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste el SOL DE ARENA, el trofeo de la tribu!"
const TEXTO_OCRE_PIEDRA: Array[String] = [
	"Los Buitres lo querían todo: el agua, los dinos… y esta piedra. Se la escondí. No te vuelvas como ellos.",
	"¿Viste las jaulas del Cañón de los Huesos? No eran para cazar: eran para guardar. Alguien, hace mucho, quiso tener a todos los dinos para él solo.",
	"Los viejos dicen que el mismo que hizo las jaulas repartió estas piedras. Que en ellas dejó algo suyo, para no irse nunca del todo.",
]
const TEXTO_TIEMBLA: String = "El suelo tiembla. A lo lejos, el volcán Tova echa humo."
const TEXTO_OCRE_VOLAR: String = "Para llegar a donde viven, tendrás que volar. Mi tribu cruza el desierto por el aire: te enseñamos."
const TEXTO_APRENDE_VOLAR: String = "¡La tribu de la Arena te enseñó a VOLAR en un dino! Con un dino Volador en el equipo, elige VOLAR en el menú."
const BANDERA_SANTUARIOS: StringName = &"santuarios_abiertos"
## Delante de Ocre se lucha con su fondo.
const ZONA_OCRE: Rect2i = Rect2i(17, 8, 5, 7)

const TEXTO_SALIDA_SUR: String = "Al sur solo hay dunas, hasta donde alcanza la vista. Sin agua no se cruza."
## El camino al cañón lo guarda la tribu: solo se pasa con el permiso de Ocre (después de vencerla).
const TEXTO_SALIDA_ESTE: String = "Entre las rocas rojas, el camino baja al Cañón de los Huesos. Sin el permiso de Ocre, la tribu no deja pasar."

## Lo que se mira en el dibujo.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(15, 8): "Las costillas de un dino gigantesco. Dicen que ya estaba aquí antes que el oasis.",
	Vector2i(14, 8): "Las costillas de un dino gigantesco. Dicen que ya estaba aquí antes que el oasis.",
	Vector2i(18, 8): "Las costillas de un dino gigantesco. Dicen que ya estaba aquí antes que el oasis.",
	Vector2i(11, 14): "Los cántaros de la Aguadora, puestos en fila junto a la piedra.",
	Vector2i(12, 14): "Los cántaros de la Aguadora, puestos en fila junto a la piedra.",
	Vector2i(20, 12): "Una caja de Harry. Dentro, redes enrolladas y mucho polvo.",
}
const TEXTO_PRESA_CERRADA: String = "Rocas y troncos amontonados: los Buitres cerraron el cauce. Por las rendijas baja un hilo de agua."
const TEXTO_PRESA_ABIERTA: String = "La presa, abierta. El agua baja cantando por el cauce."
const CASILLA_PRESA: Vector2i = Vector2i(5, 4)
## Con el cauce lleno, la presa se mira desde la orilla de este lado.
const CASILLA_PRESA_ABIERTA: Vector2i = Vector2i(4, 4)
## Con agua, estas casillas quedan del otro lado del arroyo o al borde del agua: dejan de pisarse.
const CASILLAS_CORTADAS: Array[Vector2i] = [
	Vector2i(6, 4), Vector2i(6, 5), Vector2i(7, 3), Vector2i(7, 4), Vector2i(7, 5), Vector2i(7, 6),
	Vector2i(9, 7), Vector2i(10, 7), Vector2i(10, 8),
	Vector2i(12, 9), Vector2i(13, 9), Vector2i(14, 9), Vector2i(15, 9), Vector2i(17, 14),
]
const TEXTO_CHARCO: String = "Lo que queda del oasis: un charco de barro. Hasta los Phorusrhacos lo miran con pena."
const CASILLAS_CHARCO: Array[Vector2i] = [Vector2i(14, 12)]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var tipo_raro: Npc = $Entidades/TipoRaro
@onready var abuela: Npc = $Entidades/Abuela
@onready var aguadora: Npc = $Entidades/Aguadora
@onready var nino: Npc = $Entidades/Nino
@onready var polvo: Npc = $Entidades/Polvo
@onready var grava: Npc = $Entidades/Grava
@onready var ocre: Npc = $Entidades/Ocre
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera

## Dónde está cada uno en el mapa (para volver a ponerlo tras esconderlo).
var _sitios_guerreros: Dictionary[Npc, Array] = {}
## Los letreros que cambian al llegar el agua.
var _letreros: Array[Interactuable] = []


## La capa de agua se pone antes de que NivelDD2 la busque: el mapa seco solo tiene el charco.
func _enter_tree() -> void:
	if get_node_or_null(^"Agua") == null:
		var capa: TileMapLayer = TileMapLayer.new()
		capa.name = "Agua"
		capa.tile_set = ($Obstaculos as TileMapLayer).tile_set
		capa.collision_enabled = false
		capa.visible = false
		add_child(capa)


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	for npc: Npc in [guerrero, guerrera]:
		_sitios_guerreros[npc] = [npc.casilla, npc.direccion]
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	if EstadoJuego.bandera(TIPO_RARO[0]):
		_ocultar(tipo_raro)
	else:
		tipo_raro.accion = _luchar_tipo_raro
		vigilar(tipo_raro, TIPO_RARO[0])
	abuela.accion = _hablar_abuela
	aguadora.accion = _hablar_aguadora
	ocre.accion = _hablar_ocre
	for datos: Array in [[guerrero, GUERRERO], [guerrera, GUERRERA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void: await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	_salida_cerrada(["SalidaSur", "SalidaSur2"], TEXTO_SALIDA_SUR)
	if not ocre_vencida():
		_salida_cerrada(["SalidaEste", "SalidaEste2"], TEXTO_SALIDA_ESTE)
	if presa_abierta():
		_poner_agua()
	else:
		_poner_seco()
	recibir_derrotado(rufina)


func _escenario_combate() -> String:
	if jugador != null and ZONA_OCRE.has_point(jugador.casilla) and EstadoJuego.bandera(GUERRERO[0]) \
			and EstadoJuego.bandera(GUERRERA[0]):
		return "ocre"
	return "dunas"


func presa_abierta() -> bool:
	return EstadoJuego.bandera(BANDERA_PRESA)


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


func ocre_vencida() -> bool:
	return EstadoJuego.bandera(OCRE[0])


func _ocultar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


func _salida_cerrada(nombres: Array, texto: String) -> void:
	for nombre: String in nombres:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = texto
		salida.activa = false


static func _segun_genero(textos: Dictionary) -> Variant:
	return textos.get(EstadoJuego.personaje_visible(), textos["hombre"])


# ------------------------------------------------------------------ SECO Y CON AGUA

## El oasis seco: los Buitres en la presa y la tribu sin guerreros (están sin dinos).
func _poner_seco() -> void:
	aguadora.textos = TEXTOS_AGUADORA
	nino.textos = TEXTOS_NINO
	_ocultar(guerrero)
	_ocultar(guerrera)
	_letreros.append(poner_examinable(CASILLA_PRESA, TEXTO_PRESA_CERRADA))
	for casilla: Vector2i in CASILLAS_CHARCO:
		_letreros.append(poner_examinable(casilla, TEXTO_CHARCO))
	polvo.accion = _hablar_polvo
	grava.accion = _hablar_grava
	vigilar(polvo, POLVO[0])
	vigilar(grava, GRAVA[0])


## Con la presa abierta: el dibujo con agua, el cauce y el oasis de agua, los Buitres fuera y los guerreros.
func _poner_agua() -> void:
	aguadora.textos = TEXTOS_AGUADORA_LUEGO
	nino.textos = TEXTOS_NINO_AGUA
	_ocultar(polvo)
	_ocultar(grava)
	for letrero: Interactuable in _letreros:
		letrero.name += "_viejo"
		letrero.queue_free()
	_letreros.clear()
	poner_examinable(CASILLA_PRESA_ABIERTA, TEXTO_PRESA_ABIERTA)
	_cambiar_fondo()
	_llenar_casillas()
	abuela.colocar(SITIO_ABUELA_AGUA, Vector2i.LEFT)
	if ocre_vencida():
		_ocultar(guerrero)
		_ocultar(guerrera)
	else:
		for npc: Npc in [guerrero, guerrera]:
			if not npc.visible:
				npc.colocar(_sitios_guerreros[npc][0], _sitios_guerreros[npc][1])
				npc.visible = true
				npc.process_mode = Node.PROCESS_MODE_INHERIT
		vigilar(guerrero, GUERRERO[0])
		vigilar(guerrera, GUERRERA[0])


func _cambiar_fondo() -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo != null:
		fondo.texture = TexturaHD.cargar(RUTA_AGUA)
		TexturaHD.filtrar(fondo)


## Las casillas del cauce y del oasis pasan a ser agua (el charco deja de ser obstáculo: ahora es agua).
func _llenar_casillas() -> void:
	var suelo: TileMapLayer = $Suelo as TileMapLayer
	var obstaculos: TileMapLayer = $Obstaculos as TileMapLayer
	for casilla: Vector2i in casillas_de_agua():
		obstaculos.erase_cell(casilla)
		agua.set_cell(casilla, 0, suelo.get_cell_atlas_coords(casilla))
	var muro: Vector2i = Vector2i.ZERO
	for casilla: Vector2i in CASILLAS_CORTADAS:
		obstaculos.set_cell(casilla, obstaculos.get_cell_source_id(muro), obstaculos.get_cell_atlas_coords(muro))


static func casillas_de_agua() -> Array[Vector2i]:
	var todas: Array[Vector2i] = CASILLAS_AGUA.duplicate()
	for y: int in range(OASIS_AGUA.position.y, OASIS_AGUA.end.y):
		for x: int in range(OASIS_AGUA.position.x, OASIS_AGUA.end.x):
			if Vector2i(x, y) not in ORILLA_OASIS:
				todas.append(Vector2i(x, y))
	return todas


# ------------------------------------------------------------------ EL TIPO RARO

func _luchar_tipo_raro(_j: Node) -> void:
	if not await luchar_entrenador(tipo_raro, TIPO_RARO[0], TIPO_RARO[1], TIPO_RARO[2]):
		return
	for linea: String in _segun_genero(TEXTOS_TIPO_RARO_ADIOS):
		await tipo_raro.decir(linea)
	await Dialogo.decir(TEXTO_TIPO_RARO_SE_VA)
	# Se va corriendo por el camino del norte, por donde vino.
	var pasos: Array[Vector2i] = []
	for i: int in 3:
		pasos.append(Vector2i.UP)
	tipo_raro.mirar(Vector2i.UP)
	await tipo_raro.seguir_ruta(pasos, true)
	var irse: Tween = create_tween()
	irse.tween_property(tipo_raro, "modulate:a", 0.0, 0.3)
	await irse.finished
	_ocultar(tipo_raro)


# ------------------------------------------------------------------ LA ABUELA ARENA

func _hablar_abuela(_j: Node) -> void:
	if ocre_vencida():
		await abuela.decir(TEXTO_ABUELA_TOVA)
		return
	await contar_historia()


## Escena 2: cuenta Dino-dots 1 mientras dibuja en la arena (el dibujo se ve en pantalla, trazo a trazo) y lo
## borra con la mano al terminar.
func contar_historia() -> void:
	jugador.bloqueado = true
	await abuela.decir(TEXTO_ABUELA_EMPIEZA)
	var quien: Dictionary = _segun_genero(QUIEN_ABUELA)
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = 4
	add_child(capa)
	# Primero la arena lisa; cada dibujo se traza encima, de izquierda a derecha, como el dedo de la Abuela.
	var arena: TextureRect = TextureRect.new()
	arena.texture = TexturaHD.cargar(RUTA_ARENA_LISA)
	arena.size = Vector2(240, 160)
	arena.stretch_mode = TextureRect.STRETCH_SCALE
	arena.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	arena.modulate.a = 0.0
	capa.add_child(arena)
	var dibujo: Texture2D = TexturaHD.cargar(RUTA_DIBUJOS)
	var trozos: Array[TextureRect] = []
	for rango: Vector2 in TROZOS_DIBUJO:
		var trozo: TextureRect = TextureRect.new()
		var recorte: AtlasTexture = AtlasTexture.new()
		recorte.atlas = dibujo
		trozo.texture = recorte
		trozo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		trozo.stretch_mode = TextureRect.STRETCH_SCALE
		trozo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_recortar(trozo, rango, rango.x * 240.0, rango.x * 240.0)
		capa.add_child(trozo)
		trozos.append(trozo)
	var aparece: Tween = create_tween()
	aparece.tween_property(arena, "modulate:a", 1.0, 0.5)
	await aparece.finished
	for paso: Array in HISTORIA_ABUELA:
		var cual: int = paso[1]
		if cual >= 0:
			Sonido.suceso(&"soplido", 0.6)
			var rango: Vector2 = TROZOS_DIBUJO[cual]
			var traza: Tween = create_tween()
			traza.tween_method(func(x: float) -> void: _recortar(trozos[cual], rango, rango.x * 240.0, x),
				rango.x * 240.0, rango.y * 240.0, 1.2).set_trans(Tween.TRANS_SINE)
			await traza.finished
		var linea: String = paso[0]
		if not linea.is_empty():
			await abuela.decir(linea.format(quien))
	await Dialogo.decir(TEXTO_ABUELA_BORRA)
	# La mano barre la arena de izquierda a derecha y los dibujos se van.
	Sonido.suceso(&"soplido", 1.0)
	var borra: Tween = create_tween()
	var barrer: Callable = func(x: float) -> void:
		for i: int in trozos.size():
			_recortar(trozos[i], TROZOS_DIBUJO[i], x, TROZOS_DIBUJO[i].y * 240.0)
	borra.tween_method(barrer, 0.0, 240.0, 1.1).set_trans(Tween.TRANS_SINE)
	borra.tween_property(arena, "modulate:a", 0.0, 0.4)
	await borra.finished
	capa.queue_free()
	await abuela.decir(TEXTO_ABUELA_FIN)
	EstadoJuego.poner_bandera(BANDERA_ABUELA)
	jugador.bloqueado = false


## Deja ver del trozo de dibujo (su rango, en fracción del ancho) solo lo que cae entre desde y hasta (en
## píxeles de 240).
static func _recortar(trozo: TextureRect, rango: Vector2, desde: float, hasta: float) -> void:
	var izquierda: float = maxf(desde, rango.x * 240.0)
	var derecha: float = minf(hasta, rango.y * 240.0)
	var recorte: AtlasTexture = trozo.texture as AtlasTexture
	var escala: float = recorte.atlas.get_width() / 240.0
	trozo.visible = derecha > izquierda
	if not trozo.visible:
		return
	recorte.region = Rect2(izquierda * escala, 0, (derecha - izquierda) * escala, 160.0 * escala)
	trozo.position = Vector2(izquierda, 0)
	trozo.size = Vector2(derecha - izquierda, 160)


# ------------------------------------------------------------------ LOS BUITRES Y LA PRESA

func _hablar_polvo(_j: Node) -> void:
	if await luchar_entrenador(polvo, POLVO[0], POLVO[1], POLVO[2]) and EstadoJuego.bandera(GRAVA[0]):
		await abrir_presa()


func _hablar_grava(_j: Node) -> void:
	if not EstadoJuego.bandera(POLVO[0]) and not EstadoJuego.bandera(GRAVA[0]):
		await grava.decir(TEXTO_GRAVA_PRIMERO)
		await _hablar_polvo(null)
		return
	if await luchar_entrenador(grava, GRAVA[0], GRAVA[1], GRAVA[2]) and EstadoJuego.bandera(POLVO[0]):
		await abrir_presa()


## Escena 3: los Buitres huyen, la presa cede y el agua baja por el cauce hasta llenar el oasis. Después, la
## Aguadora se acerca con su regalo (escena 4) y la tribu vuelve a tener guerreros.
func abrir_presa() -> void:
	if presa_abierta():
		return
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await grava.decir(TEXTO_GRAVA_HUYE)
	await Dialogo.decir(TEXTO_HUYEN)
	var huyen: Tween = create_tween().set_parallel()
	for npc: Npc in [polvo, grava]:
		if npc.visible:
			huyen.tween_property(npc, "modulate:a", 0.0, 0.4)
	await huyen.finished
	_ocultar(polvo)
	_ocultar(grava)
	jugador.colocar(SITIO_VISTA_PRESA, Vector2i.UP)
	await _temblar(0.6)
	Sonido.suceso(&"golpe_piedra", 1.0)
	await Dialogo.decir(TEXTO_PRESA)
	Sonido.suceso(&"rio", 4.0)
	Sonido.suceso(&"salpicar", 1.5)
	var fondo: Sprite2D = $Fondo as Sprite2D
	var capa: Sprite2D = Sprite2D.new()
	capa.texture = TexturaHD.cargar(RUTA_AGUA)
	capa.centered = false
	capa.position = fondo.position
	capa.z_index = fondo.z_index
	var shader: Shader = Shader.new()
	shader.code = SHADER_APARECE
	var material_capa: ShaderMaterial = ShaderMaterial.new()
	material_capa.shader = shader
	material_capa.set_shader_parameter(&"centro", CENTRO_PRESA - fondo.position)
	material_capa.set_shader_parameter(&"radio", 0.0)
	capa.material = material_capa
	fondo.add_sibling(capa)
	TexturaHD.filtrar(capa)
	var llena: Tween = create_tween()
	llena.tween_property(material_capa, "shader_parameter/radio", RADIO_AGUA, 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await llena.finished
	EstadoJuego.poner_bandera(BANDERA_PRESA)
	_poner_agua()
	capa.queue_free()
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_OASIS_LLENO)
	await _regalo_aguadora()
	jugador.bloqueado = false


## La Aguadora llega con sus cántaros y da la Megapoción (escena 4).
func _regalo_aguadora() -> void:
	if EstadoJuego.bandera(BANDERA_AGUADORA):
		await Transicion.a_negro()
		jugador.colocar(SITIO_JUGADOR_PRESA, Vector2i.DOWN)
		await Transicion.desde_negro()
		return
	var antes: Array = [aguadora.casilla, aguadora.direccion]
	await Transicion.a_negro()
	aguadora.colocar(SITIO_AGUADORA_LLEGA, Vector2i.UP)
	jugador.colocar(SITIO_JUGADOR_PRESA, Vector2i.DOWN)
	await Transicion.desde_negro()
	await aguadora.decir(TEXTO_AGUADORA_REGALO)
	EstadoJuego.agregar_objeto(Objetos.MEGAPOCION)
	EstadoJuego.poner_bandera(BANDERA_AGUADORA)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_MEGAPOCION)
	await Transicion.a_negro()
	aguadora.colocar(antes[0], antes[1])
	await Transicion.desde_negro()


func _hablar_aguadora(_j: Node) -> void:
	if presa_abierta() and not EstadoJuego.bandera(BANDERA_AGUADORA):
		jugador.bloqueado = true
		await aguadora.decir(TEXTO_AGUADORA_REGALO)
		EstadoJuego.agregar_objeto(Objetos.MEGAPOCION)
		EstadoJuego.poner_bandera(BANDERA_AGUADORA)
		Sonido.efecto(&"objeto")
		await Dialogo.decir(TEXTO_RECIBE_MEGAPOCION)
		jugador.bloqueado = false
		return
	await aguadora.decir(Array(aguadora.textos))


## Tiembla la cámara (la presa que cede, Tova que despierta).
func _temblar(segundos: float) -> void:
	var camara: Camera2D = jugador.camara
	var tween: Tween = create_tween()
	for i: int in int(segundos / 0.05):
		tween.tween_property(camara, "offset", Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 0)), 0.05)
	tween.tween_property(camara, "offset", Vector2.ZERO, 0.05)
	await tween.finished


# ------------------------------------------------------------------ OCRE

func _hablar_ocre(_j: Node) -> void:
	if await revancha_lider(ocre, OCRE):
		return
	if ocre_vencida():
		if not EstadoJuego.bandera(BANDERA_TROFEO):
			await dar_trofeo()   # ganó, pero la entrega se cortó
		else:
			await ocre.decir(OCRE[2]["despues"])
		return
	if not presa_abierta():
		await ocre.decir(TEXTO_OCRE_SECO)
		return
	if not guerreros_vencidos():
		await ocre.decir(TEXTO_OCRE_GUERREROS)
		return
	ocre.set_meta(&"ya_te_vio", true)
	if await luchar_entrenador(ocre, OCRE[0], OCRE[1], OCRE[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_OCRE
		await dar_trofeo()


## Escena 4: el Sol de arena, la piedra escondida, Tova que tiembla, la Abuela y las bestias antiguas, y volar.
func dar_trofeo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await ocre.decir(OCRE[2]["despues"])
	EstadoJuego.agregar_objeto(Objetos.SOL_ARENA)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	await ocre.decir(TEXTO_OCRE_PIEDRA)
	Sonido.suceso(&"temblor", 2.0)
	await _temblar(1.4)
	for npc: Npc in [ocre, abuela, aguadora, nino, rufina, harry]:
		npc.mostrar_emote(&"!", 0.7)
	await Dialogo.decir(TEXTO_TIEMBLA)
	await abuela.decir(TEXTO_ABUELA_TOVA)
	await ocre.decir(TEXTO_OCRE_VOLAR)
	EstadoJuego.poner_bandera(Vuelo.BANDERA)
	EstadoJuego.poner_bandera(BANDERA_SANTUARIOS)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_APRENDE_VOLAR)
	jugador.bloqueado = false
