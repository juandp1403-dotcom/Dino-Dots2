extends NivelVolcan
## Ciudad Ceniza (mundo.md 12, mapa 4; historia.md, capítulo 5, escenas 5-7): la ciudad más grande del viaje, de
## piedra volcánica, al pie de Tova. Rufina y Harry bajo sus toldos en la plaza; la poza del centro cura al
## equipo. El rival (5.ª batalla) espera en la escalera del templo. Arriba, dos guerreros de la Lava y Lumbre, la
## líder 8, en su terraza sobre el río de lava. Al vencerla da la Brasa eterna, las ocho piedritas se encienden y
## en el cielo del norte aparecen señales de humo. Salidas: abajo, al Risco; arriba, por el puente sobre la lava, a
## la Subida a Tova (abierta tras vencer a Lumbre); a la derecha, la cueva de los cristales, que lleva a Pueblo Espejismo
## (tapada hasta vencer a Lumbre).

const BANDERA_LLEGADA: StringName = &"ciudad_ceniza_alcanzada"
const RUTA_CON_CUEVA: String = "res://assets/sprites/mapas/ciudad_ceniza.png"
const RUTA_SIN_CUEVA: String = "res://assets/sprites/mapas/ciudad_ceniza_sin_cueva.png"
const TEXTO_SALIDA_TOVA: String = "Un guardián de la lava cierra el puente: \"Hasta que Lumbre no te dé su brasa, a Tova no sube nadie.\""
const TEXTO_CUEVA_CERRADA: String = "Rocas recién caídas tapan una grieta. Por las rendijas se ven brillos de colores."

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"
const PRESENTACION_RUFINA: String = "Aquí el agua cura sola, criatura, pero yo curo con cariño. Pasa."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Un paño mojado en la poza y un soplido de abanico…",
	"¡Listo! Como recién bañados.",
]
const TEXTO_RUFINA_ADIOS: String = "Y no te acerques al río de lava, que esta ciudad ya tiene bastante calor."
const PRESENTACION_HARRY: String = "La última tienda antes de Tova. O la primera, según vengas."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que la lava te respete."
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.SUPERPOCION, "precio": Balance.PRECIO_SUPERPOCION},
	{"id": Objetos.MEGAPOCION, "precio": Balance.PRECIO_MEGAPOCION},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.RAIZ_VIGOROSA, "precio": Balance.PRECIO_RAIZ_VIGOROSA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
	{"id": Objetos.RED_CUERO, "precio": Balance.PRECIO_RED_CUERO},
	{"id": Objetos.RED_HUESO, "precio": Balance.PRECIO_RED_HUESO},
]

## La gente de la plaza (personajes.md).
const JOVEN: String = "¿Te gusta mi pintura? Es ceniza con aceite. Lo último."
const ABUELO: String = "Yo no me baño. Por eso tengo esta cara de sabio."
const NINA: String = "¡Me he bañado tanto que ya tengo cuatro años! …Tenía cinco."

# ------------------------------------------------------------------ EL RIVAL

## El rival (5.ª batalla, mundo.md 6.3): 5 dinos, as 28. Los de las Dunas ya evolucionaron, atrapó un Arctodus en
## las termas y su inicial, del todo evolucionado, es el as.
const BANDERA_RIVAL: StringName = &"rival_ceniza_hecho"
const NIVEL_AS_RIVAL: int = 28
const OTROS_RIVAL: Dictionary[StringName, Array] = {
	&"t_rey": [[&"tundruthus", 26], [&"xiphaudax", 26], [&"phorusrhacos", 27], [&"arctodus", 26]],
	&"mozza": [[&"fulgopetauro", 26], [&"diploquake", 26], [&"phorusrhacos", 27], [&"arctodus", 26]],
	&"trice": [[&"glacitaurus", 26], [&"quetzalodon", 26], [&"phorusrhacos", 27], [&"arctodus", 26]],
}
const TEXTOS_RETO_RIVAL: Array[String] = [
	"¡Ey, ey, ey! Qué calor, ¿no? Me he bañado cinco veces.",
	"¿Me ves más fuerte? ¡Pues compruébalo!",
]
const TEXTO_RIVAL_PIERDE: String = "¡Me has chamuscado hasta las cejas!"
const TEXTO_RIVAL_GANA: String = "¡Ja! Será el baño. Cinco baños, cinco veces más fuerte."
## La historia de Sekita, tercera parte: el héroe que cayó, el invierno y los legendarios.
const TEXTOS_RIVAL_ADIOS: Array[String] = [
	"Oye… ya tengo mucho de la historia. Y es algo triste.",
	"Resulta que hubo un héroe, pero… cayó ante Sekita, y Sekita hundió al mundo en el caos.",
	"…",
	"Después de que Arctodus lo enfrentó empezó el invierno, y humanos y dinos evolucionamos para adaptarnos a los cambios del mundo.",
	"…",
	"Y entre esos cambios surgió algo impresionante: los LEGENDARIOS.",
	"Viven escondidos en esta tierra: en templos, montes, bosques…",
	"¡Qué loco! Quiero ver uno, jajajaja.",
	"Bueeeeeno. Esa Lumbre es dura. ¡Suerte!",
	"Yo me voy a bañar otra vez. Para pensar. Y porque huelo a dino quemado.",
]
const TEXTO_RIVAL_BANANDOSE: String = "Baño número seis. Ya casi pienso con claridad."
## Dónde espera (en la escalera del templo), dónde lo ve el jugador y adónde se va a bañar.
const SITIO_RIVAL: Vector2i = Vector2i(13, 8)
const CAMINO_RIVAL: Array[Vector2i] = [Vector2i(12, 9), Vector2i(13, 9)]
const SITIO_RIVAL_BANO: Vector2i = Vector2i(15, 14)

# ------------------------------------------------------------------ LUMBRE Y SUS GUERREROS

const GUERRERO: Array = [&"lava_guerrero", [[&"carnivex", 28], [&"uthabite", 28]], {
	"reto": "En el templo de Lumbre se entra pisando fuerte. ¿Pisas fuerte?",
	"vencido": "Pisas fuerte. Y quemas.",
	"despues": "Lumbre está en la terraza. Si suda, es que vas bien.",
	"gana": "Vuelve a la poza, que te veo pálido.",
}]
const GUERRERA: Array = [&"lava_guerrera", [[&"dracobeast", 28], [&"carnopress", 28]], {
	"reto": "La lava no perdona. Yo tampoco.",
	"vencido": "…Vale. Esta vez, perdono.",
	"despues": "Pasa. Lumbre lleva toda la mañana arreglándose para ti.",
	"gana": "Te lo dije: no perdono.",
}]
## Lumbre, líder 8 (personajes.md): Uthabite 27, Dracobeast 28, T-Doom 28, Carnopress 29, Angusurus 29, Pyrobeast 30.
const NOMBRE_LUMBRE: String = "Lumbre"
const LUMBRE: Array = [&"lider_lumbre_vencida", [[&"uthabite", 27], [&"dracobeast", 28], [&"t_doom", 28],
		[&"carnopress", 29], [&"angusurus", 29], [&"pyrobeast", 30]], {
	"reto": ["Recién bañada y lista. ¿Qué te parece? Cincuenta años, y ni una arruga.", "Bueno… alguna. Pero con gracia."],
	"ultimo": "Pyrobeast, abanícame… ¡y abrasa!",
	"vencido": "Me has hecho sudar. Y eso, en mí, es mucho decir.",
	"despues": "Tova se está despertando. Si vas a subir… sube con todo.",
	"gana": "Ni una gota de sudor. Vuelve cuando quieras… recién bañado.",
}]
const TEXTO_LUMBRE_GUERREROS: String = "Primero, mis guerreros. Luego, yo. Y luego, otro baño."
const BANDERA_TROFEO: StringName = &"trofeo_brasa_eterna"
const BANDERA_HUMO: StringName = &"senales_de_humo_vistas"
const TEXTO_LUMBRE_TROFEO: String = "Te ganaste esto. Y te lo digo radiante."
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste la BRASA ETERNA, el trofeo de la tribu!"
const TEXTO_PIEDRITAS: String = "(Las ocho piedritas de la mochila se encienden a la vez, solo un instante.)"
const TEXTOS_LUMBRE_OCHO: Array[String] = [
	"¿Lo has visto? Ocho. Nadie había juntado las ocho, nunca. Ojalá sepas lo que llevas.",
	"Mi gente cuenta que el que rompió el mundo no murió del todo. Que se partió en ocho pedazos y nos los dio a guardar, a cada tribu uno.",
	"Para que nadie los juntara. Y aquí estás tú, con los ocho.",
	"Tova se está despertando. Si vas a subir… sube con todo.",
]
const TEXTO_LUMBRE_HUMO: String = "¿Y eso? Humo en nubecitas… y viene del norte, de la tundra. Alguien te está llamando."
## Lumbre sale al borde de la terraza para señalar al cielo del norte.
const SITIO_LUMBRE_BORDE: Vector2i = Vector2i(16, 5)
## La terraza de Lumbre: ahí los combates son sobre el río de lava.
const TERRAZA: Rect2i = Rect2i(9, 4, 8, 3)

## El nido de la plataforma del templo, con su huevo de Pyrobeast.
const TEXTO_NIDO: String = "Un nido de ramas y piedra volcánica. El huevo es rojo, con vetas que brillan como lava. Está calentito: es de Pyrobeast."
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(5, 8): "Una puerta de madera. Dentro alguien ronca en una hamaca.",
	Vector2i(6, 15): "Una puerta de madera. Un cartelito dice: \"Se alquila hamaca\".",
	Vector2i(21, 7): "Una puerta de madera. Detrás se oye chapotear: tienen su propia poza.",
	Vector2i(23, 16): "Una puerta de madera. Está cerrada: todos están en la poza de la plaza.",
	Vector2i(10, 13): "Una fogata. Aquí el fuego es para mirar, no para calentarse.",
	Vector2i(8, 15): "Una hamaca de tela roja. Aún está tibia.",
	Vector2i(21, 16): "Otra hamaca, colgada entre una palmera y un poste. Huele a aceite de flores.",
	Vector2i(3, 9): "Leña apilada para las antorchas del templo.",
	Vector2i(20, 15): "Una palmera. Nadie sabe cómo crece con tanta ceniza.",
	Vector2i(19, 16): "Una palmera. Nadie sabe cómo crece con tanta ceniza.",
	Vector2i(10, 4): "La puerta del templo de Lumbre. Dentro, un espejo enorme y cien frascos de aceite.",
	Vector2i(4, 4): TEXTO_NIDO,
	Vector2i(5, 4): TEXTO_NIDO,
}
## Las casillas de la poza de la plaza, para bañarse.
const POZA: Array[Vector2i] = [
	Vector2i(13, 11), Vector2i(14, 11), Vector2i(15, 11), Vector2i(16, 11), Vector2i(13, 12),
	Vector2i(17, 12), Vector2i(13, 13), Vector2i(14, 13), Vector2i(15, 13), Vector2i(16, 13),
]
## Vapor de la poza y resplandor del río de lava (píxeles del mapa de 480×320).
const VAPOR_POZA: Array[Vector2] = [Vector2(234, 190), Vector2(256, 184)]
const GRIETAS_LAVA: Array[Vector2] = [
	Vector2(219, 54), Vector2(267, 68), Vector2(295, 100), Vector2(332, 80), Vector2(417, 33), Vector2(447, 20),
]
const CASILLA_CUEVA: Vector2i = Vector2i(28, 8)
const RUTA_VUELO_A_CASA: String = "res://scenes/cinematicas/vuelo_a_casa.tscn"

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var rival: Npc = $Entidades/Rival
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera
@onready var lumbre: Npc = $Entidades/Lumbre

var _roca_cueva: Interactuable


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	var gente: Dictionary[String, String] = {"Joven": JOVEN, "Abuelo": ABUELO, "Nina": NINA}
	for nombre: String in gente:
		var npc: Npc = get_node("Entidades/" + nombre)
		var texto: String = gente[nombre]
		npc.accion = func(_j: Node) -> void: await npc.decir(texto)
	preparar_entrenador(guerrero, GUERRERO)
	preparar_entrenador(guerrera, GUERRERA)
	lumbre.accion = func(_j: Node) -> void: await hablar_lumbre()
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	poner_banos(POZA)
	poner_fumarolas(VAPOR_POZA)
	poner_lava(GRIETAS_LAVA)
	for nombre: String in ["SalidaTova", "SalidaTova2"]:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = TEXTO_SALIDA_TOVA
		salida.activa = lumbre_vencida()
	var cueva: Salida = get_node("Salidas/SalidaCueva")
	cueva.activa = lumbre_vencida()
	if not lumbre_vencida():
		_cerrar_cueva()
	_preparar_rival()
	recibir_derrotado(rufina)


func _escenario_combate() -> String:
	return "lumbre" if TERRAZA.has_point(jugador.casilla) else "ceniza"


func lumbre_vencida() -> bool:
	return EstadoJuego.bandera(LUMBRE[0])


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


## Antes de vencer a Lumbre, el dibujo tiene la grieta tapada y la boca de la cueva es roca.
func _cerrar_cueva() -> void:
	_cambiar_fondo(RUTA_SIN_CUEVA)
	_roca_cueva = poner_examinable(CASILLA_CUEVA, TEXTO_CUEVA_CERRADA)
	var obstaculos: TileMapLayer = $Obstaculos as TileMapLayer
	var muro: Vector2i = Vector2i.ZERO
	obstaculos.set_cell(CASILLA_CUEVA, obstaculos.get_cell_source_id(muro), obstaculos.get_cell_atlas_coords(muro))


func _abrir_cueva() -> void:
	_cambiar_fondo(RUTA_CON_CUEVA)
	if is_instance_valid(_roca_cueva):
		_roca_cueva.name += "_vieja"
		_roca_cueva.queue_free()
	($Obstaculos as TileMapLayer).erase_cell(CASILLA_CUEVA)
	(get_node("Salidas/SalidaCueva") as Salida).activa = true


func _cambiar_fondo(ruta: String) -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo != null:
		fondo.texture = TexturaHD.cargar(ruta)
		TexturaHD.filtrar(fondo)


# ------------------------------------------------------------------ EL RIVAL, EN LA ESCALERA DEL TEMPLO

func _preparar_rival() -> void:
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.sprite.texture = rival.textura
	rival.nombre = EstadoJuego.nombre_contraparte()
	if EstadoJuego.bandera(BANDERA_RIVAL):
		rival.colocar(SITIO_RIVAL_BANO, Vector2i.UP)
		rival.accion = func(_j: Node) -> void: await rival.decir(TEXTO_RIVAL_BANANDOSE)
	else:
		rival.colocar(SITIO_RIVAL, Vector2i.DOWN)
		rival.accion = func(_j: Node) -> void: await encuentro_rival()


func _al_terminar_paso(casilla: Vector2i) -> void:
	if _rival_esperando() and casilla in CAMINO_RIVAL and not jugador.bloqueado:
		await encuentro_rival()
		return
	await super(casilla)


func _rival_esperando() -> bool:
	return is_instance_valid(rival) and not EstadoJuego.bandera(BANDERA_RIVAL)


## Escena 5: el "!", baja hasta el jugador, reta, luchan y, gane o pierda, se va a bañar a la poza.
func encuentro_rival() -> void:
	if not _rival_esperando():
		return
	jugador.bloqueado = true
	await rival.mostrar_emote(&"!", 0.7)
	if jugador.casilla.x != rival.casilla.x:
		await rival.seguir_ruta([Vector2i(signi(jugador.casilla.x - rival.casilla.x), 0)])
	rival.mirar(Vector2i.DOWN)
	jugador.colocar(jugador.casilla, Vector2i.UP)
	await rival.decir(TEXTOS_RETO_RIVAL)
	await _combate_rival()
	await rival.decir(TEXTOS_RIVAL_ADIOS)
	EstadoJuego.poner_bandera(BANDERA_RIVAL)
	# Rodea al jugador por la plaza hasta la orilla de abajo de la poza.
	await Transicion.a_negro()
	rival.colocar(SITIO_RIVAL_BANO, Vector2i.UP)
	rival.accion = func(_j: Node) -> void: await rival.decir(TEXTO_RIVAL_BANANDOSE)
	await Transicion.desde_negro()
	jugador.bloqueado = false


## Su equipo: los cuatro de OTROS_RIVAL según el inicial del jugador (ya evolucionados si toca) y su inicial,
## del todo evolucionado, de as.
func equipo_rival() -> Array:
	var propio: StringName = EstadoJuego.inicial_del_jugador()
	var equipo: Array = []
	for par: Array in OTROS_RIVAL.get(propio, OTROS_RIVAL[&"t_rey"]):
		equipo.append([evolucion_a(par[0], par[1]), par[1]])
	equipo.append([evolucion_a(EstadoJuego.inicial_del_rival(), NIVEL_AS_RIVAL), NIVEL_AS_RIVAL])
	return equipo


## La forma que tendría `especie` a ese nivel, evolucionando todas las veces que toque.
static func evolucion_a(especie: StringName, nivel: int) -> StringName:
	var datos: DinoEspecie = Catalogo.obtener_especie(especie)
	while datos.evoluciona_a != &"" and datos.nivel_evolucion > 0 and nivel >= datos.nivel_evolucion:
		datos = Catalogo.obtener_especie(datos.evoluciona_a)
	return datos.id


## Combate de la historia: si el jugador pierde no vuelve a curarse (el rival se va igual); el equipo se cura.
func _combate_rival() -> void:
	var equipo: Array = equipo_rival()
	var rivales: Array[DinoInstancia] = []
	for par: Array in equipo:
		rivales.append(EstadoJuego.crear_dino(par[0], par[1]))
	var opciones: Dictionary = {
		"modo_ia": IaRival.MODO_ENTRENADOR,
		"nombre_entrenador": rival.nombre,
		"quien": rival.nombre,
		"escenario": "ceniza",
		"monedas_derrota": 0,
		"premios_victoria": [TEXTO_RIVAL_PIERDE,
			{"monedas": Balance.monedas_por_equipo(equipo.map(func(par: Array) -> int: return par[1]))}],
		"textos_derrota": [TEXTO_RIVAL_GANA],
	}
	var retrato: Texture2D = retrato_de(rival)
	if retrato != null:
		opciones["retrato_entrenador"] = retrato
	var resultado: int = await _combatir(rivales, opciones)
	resultados_entrenadores.append(resultado)
	if resultado != MotorCombate.Resultado.VICTORIA:
		EstadoJuego.curar_equipo()


# ------------------------------------------------------------------ LUMBRE

func hablar_lumbre() -> void:
	if await revancha_lider(lumbre, LUMBRE):
		return
	if lumbre_vencida():
		if not EstadoJuego.bandera(BANDERA_TROFEO):   # la partida se cortó antes del trofeo
			await dar_trofeo()
			return
		await lumbre.decir(LUMBRE[2]["despues"])
		return
	if not guerreros_vencidos():
		await lumbre.decir(TEXTO_LUMBRE_GUERREROS)
		return
	if await luchar_entrenador(lumbre, LUMBRE[0], LUMBRE[1], LUMBRE[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_LUMBRE
		await dar_trofeo()


## Escena 6: el trofeo, las ocho piedritas que se encienden y las señales de humo en el cielo del norte.
func dar_trofeo() -> void:
	jugador.bloqueado = true
	await lumbre.decir(TEXTO_LUMBRE_TROFEO)
	EstadoJuego.agregar_objeto(Objetos.BRASA_ETERNA)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	await _encender_piedritas()
	await Dialogo.decir(TEXTO_PIEDRITAS)
	await lumbre.decir(Array(TEXTOS_LUMBRE_OCHO))
	_abrir_cueva()
	await _senales_de_humo()
	# Escena 7: el pterosaurio recoge al jugador y lo lleva de noche a Velecium, siguiendo el humo.
	await Vuelo.recoger(self)
	await Transicion.cambiar_escena(RUTA_VUELO_A_CASA)


## Las ocho piedritas rojas de los trofeos brillan a la vez alrededor del jugador y se apagan.
func _encender_piedritas() -> void:
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color(1.0, 0.55, 0.3, 1.0))
	degradado.set_color(1, Color(1.0, 0.1, 0.05, 0.0))
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 12
	textura.height = 12
	var mezcla: CanvasItemMaterial = CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var centro: Vector2 = jugador.position + Vector2(0, -14)
	var tween: Tween = create_tween().set_parallel()
	var piedras: Array[Sprite2D] = []
	for i: int in 8:
		var piedra: Sprite2D = Sprite2D.new()
		piedra.texture = textura
		piedra.material = mezcla
		piedra.z_index = 5
		piedra.position = centro + Vector2.from_angle(TAU * i / 8.0 - PI / 2.0) * 20.0
		piedra.modulate.a = 0.0
		add_child(piedra)
		piedras.append(piedra)
		tween.tween_property(piedra, "modulate:a", 1.0, 0.25).set_delay(0.05 * i)
	Sonido.efecto(&"curar")
	await tween.finished
	await get_tree().create_timer(0.5).timeout
	var apagar: Tween = create_tween().set_parallel()
	for piedra: Sprite2D in piedras:
		apagar.tween_property(piedra, "modulate:a", 0.0, 0.6)
	await apagar.finished
	for piedra: Sprite2D in piedras:
		piedra.queue_free()


## Historia.md, escena 6-7: Lumbre sale al borde de la terraza y señala al norte; en el cielo suben nubecitas
## de humo, de tres en tres, como hace mamá.
func _senales_de_humo() -> void:
	var sitio: Vector2i = lumbre.casilla
	await lumbre.seguir_ruta(_ruta_a(lumbre.casilla, SITIO_LUMBRE_BORDE))
	lumbre.mirar(Vector2i.UP)
	var cielo: CanvasLayer = CanvasLayer.new()
	cielo.layer = 5
	add_child(cielo)
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color(0.92, 0.9, 0.86, 0.95))
	degradado.set_color(1, Color(0.8, 0.78, 0.74, 0.0))
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 24
	textura.height = 16
	for tanda: int in 2:
		for i: int in 3:
			var nube: Sprite2D = Sprite2D.new()
			nube.texture = textura
			nube.position = Vector2(150 + 8 * tanda, 46)
			nube.modulate.a = 0.0
			cielo.add_child(nube)
			var sube: Tween = create_tween().set_parallel()
			sube.tween_property(nube, "position:y", 10.0, 2.4)
			sube.tween_property(nube, "scale", Vector2(1.6, 1.6), 2.4)
			sube.tween_property(nube, "modulate:a", 1.0, 0.4)
			sube.chain().tween_property(nube, "modulate:a", 0.0, 0.8)
			sube.chain().tween_callback(nube.queue_free)
			await get_tree().create_timer(0.45).timeout
		await get_tree().create_timer(0.8).timeout
	EstadoJuego.poner_bandera(BANDERA_HUMO)
	await lumbre.decir(TEXTO_LUMBRE_HUMO)
	cielo.queue_free()
	await lumbre.seguir_ruta(_ruta_a(lumbre.casilla, sitio))
	lumbre.mirar(Vector2i.LEFT)


static func _ruta_a(desde: Vector2i, hasta: Vector2i) -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var c: Vector2i = desde
	while c.x != hasta.x:
		var lado: Vector2i = Vector2i(signi(hasta.x - c.x), 0)
		c += lado
		pasos.append(lado)
	while c.y != hasta.y:
		var paso: Vector2i = Vector2i(0, signi(hasta.y - c.y))
		c += paso
		pasos.append(paso)
	return pasos
