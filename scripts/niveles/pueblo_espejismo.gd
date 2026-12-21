extends NivelEspejismo
## Pueblo Espejismo (mundo.md 13, mapa 1; historia.md, capítulo 6, escenas 1-2): un pueblo dentro de una cueva enorme
## de rocas que brillan. Sus habitantes, mayores y sabios, se adornan con gemas y todos repiten la frase del espejismo.
## En la entrada (abajo, por la cueva que sale de Ciudad Ceniza) espera el rival para la 6.ª y última batalla. En la
## plaza, la gema grande; Rufina y Harry, en su última versión, bajo sus toldos. Arriba a la derecha, el túnel sube al
## Camino alto y a la cima de las gemas, donde se forma el espejismo de Sekita.

const BANDERA_LLEGADA: StringName = &"espejismo_alcanzado"

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"
const PRESENTACION_RUFINA: String = "Hasta aquí llegaste, {pelaíto|pelaíta}. Y yo detrás, con mis toallas."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, {mijo|mija}?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Un poco de agua de la gema y una canción bajita…",
	"¡Listo! Brillan más que las piedras.",
]
const TEXTO_RUFINA_ADIOS: String = "Si subes, abrígate. Allá arriba sopla un frío que no es de este mundo."
const PRESENTACION_HARRY: String = "La última tienda del viaje. Ahora sí: la última."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que las gemas te iluminen."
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

## La gente del pueblo (personajes.md; historia.md, escena 2): la frase del espejismo y la leyenda de Sekita.
const ANCIANO: Array[String] = [
	"Cada noche, arriba, en la cima, se forma una figura. Y siempre dice lo mismo.",
	"¿Conoces la leyenda? El hombre de los lentes rompió el mundo. Arctodus lo venció en la última montaña.",
	"Pero antes de caer guardó un poco de sí mismo en la piedra roja de la cima. Por eso aquí nadie toca esa piedra.",
]
const TEJEDORA: Array[String] = [
	"\"Este mundo y sus dinos caerán en caos…\". Ya no duermo, niño.",
	"(Toca las piedras de su collar.) Aquí todos juntamos piedras bonitas. Él también empezó así, dicen. Con una.",
	"Por eso cada año regalamos la más bonita que tenemos. Para no olvidarlo.",
]
const PULIDOR: Array[String] = [
	"Las piedras de arriba brillan más cada día. Como si alguien las estuviera llenando.",
	"(Mira tu mochila.) Eso que llevas… está vibrando. Las de arriba te están llamando.",
]
const NINA: String = "Mi abuela dice que es un fantasma de antes del fuego. ¿Tú crees en fantasmas?"
const GUARDIANA: Array[String] = [
	"El camino a la cima está abierto. Nadie sube. Tú decides.",
	"Ocho premios. Nunca había visto a alguien con los ocho. Sube.",
]

# ------------------------------------------------------------------ EL RIVAL

## El rival (6.ª y última batalla, mundo.md 6.3): 6 dinos, as 30. Los de Ciudad Ceniza, más fuertes, y un
## Dracobeast de la Subida a Tova; su inicial, del todo evolucionado, es el as.
const BANDERA_RIVAL: StringName = &"rival_espejismo_hecho"
const NIVEL_AS_RIVAL: int = 30
const OTROS_RIVAL: Dictionary[StringName, Array] = {
	&"t_rey": [[&"tundruthus", 28], [&"xiphaudax", 28], [&"phorusrhacos", 29], [&"arctodus", 28], [&"dracobeast", 29]],
	&"mozza": [[&"fulgopetauro", 28], [&"diploquake", 28], [&"phorusrhacos", 29], [&"arctodus", 28], [&"dracobeast", 29]],
	&"trice": [[&"glacitaurus", 28], [&"quetzalodon", 28], [&"phorusrhacos", 29], [&"arctodus", 28], [&"dracobeast", 29]],
}
const TEXTOS_RETO_RIVAL: Array[String] = [
	"¡Ey, ey, ey! ¿Tú también lo oíste? ¡Dicen que arriba hay un fantasma!",
	"Antes de subir… una más. La última. Con todo.",
]
const TEXTO_RIVAL_PIERDE: String = "Bueeeeeno. Sube tú."
const TEXTO_RIVAL_GANA: String = "¡Ja! ¿Ves? Así se sube a una montaña: ganando abajo primero."
## La historia de Sekita, última parte: aquí termina la leyenda (y los premios ya se mueven en la mochila).
const TEXTOS_RIVAL_ADIOS: Array[String] = [
	"Sabes… aquí termina la leyenda.",
	"Oye, ¿qué le pasa a tu mochila? Está como… moviéndose.",
	"Debe ser un presagio del caos que viene…",
	"Yo me quedo aquí… cuidando la entrada. No porque me dé miedo, ¿eh?",
	"Y si ves al fantasma, dile que yo también podía subir. Que no quise, nada más.",
	"Suerte, %s.",
]
const TEXTO_RIVAL_ESPERANDO: String = "Tú sube, sube. Yo vigilo que no entre… nada."
## Postgame: el rival se queda en el pueblo y se le puede retar cuando quieras.
const TEXTO_RIVAL_POSTGAME: String = "¿Así que el fantasma era de verdad? …¿Y le ganaste? Bueno. Bueno, bueno."
const TEXTO_RIVAL_OTRA: String = "¿Otra? Ahora todos a nivel 30. Sin excusas."
const OPCIONES_RIVAL: PackedStringArray = ["Sí", "No"]
const TEXTO_RIVAL_NO: String = "Mejor. Así descanso… digo, así descansas tú."
## Postgame: después del primer legendario (visto en Velecium), cada uno nuevo que se traiga al pueblo.
const TEXTOS_RIVAL_OTRO: Array[String] = [
	"¡Ey, ey, ey! ¿Qué traes ahí? …¿%s?",
	"¿OTRO legendario? Bueeeeeno… ¡a probarlo!",
]
const TEXTOS_RIVAL_OTRO_ADIOS: Array[String] = [
	"Qué bárbaro. ¿Cuántos más hay por ahí?",
	"Si encuentras otro, ya sabes dónde estoy.",
]
## El rival espera junto a la boca de la cueva; las dos casillas de arena por las que hay que pasar.
const SITIO_RIVAL: Vector2i = Vector2i(16, 18)
const CAMINO_RIVAL: Array[Vector2i] = [Vector2i(14, 18), Vector2i(15, 18)]

# ------------------------------------------------------------------ LO QUE SE MIRA

const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(10, 4): "Una puerta de madera con gemas incrustadas. Dentro, alguien pule piedras sin parar.",
	Vector2i(5, 8): "La casa de la tejedora. Del marco cuelgan hilos llenos de cuentas de colores.",
	Vector2i(22, 7): "Una puerta tallada en la roca. Huele a incienso y a piedra mojada.",
	Vector2i(25, 10): "Una puerta pequeña con un rubí encima. Nadie contesta.",
	Vector2i(6, 15): "Una casa excavada en la pared. Por la ventana se ve una lámpara de cristal azul.",
	Vector2i(22, 16): "Una puerta cerrada con una cuerda de cuentas. Dentro roncan bajito.",
	Vector2i(14, 12): "Una gema enorme sobre un pedestal. Por dentro se mueven luces de todos los colores.",
	Vector2i(15, 12): "En la gema te ves reflejado… y por un instante, detrás de ti, una sombra con lentes.",
	Vector2i(11, 14): "Un cristal azul, frío al tacto. Zumba bajito, como una abeja dormida.",
	Vector2i(12, 14): "Un cristal azul, frío al tacto. Zumba bajito, como una abeja dormida.",
	Vector2i(17, 14): "Un cristal rojo. Late despacio, como un corazón.",
	Vector2i(26, 12): "Agua quieta. Las gemas del fondo la pintan de colores.",
	Vector2i(17, 9): "Un banco de piedra pulida. Está tibio, como si alguien acabara de levantarse.",
	Vector2i(9, 12): "La hamaca de Rufina, entre las gemas. Encima, una toalla bien doblada.",
	Vector2i(20, 11): "Frascos, cuentas y piedras pulidas. Todo con su precio escrito en una piedrita.",
}

## El brillo de las gemas (píxeles del mapa de 480×320) y su color: cada una late a su ritmo.
const GEMAS: Array[Array] = [
	[Vector2(42, 92), ROJO], [Vector2(28, 132), MORADO], [Vector2(102, 70), VERDE], [Vector2(124, 36), ROJO],
	[Vector2(240, 86), AZUL], [Vector2(256, 52), VERDE], [Vector2(312, 56), MORADO], [Vector2(400, 72), ROJO],
	[Vector2(454, 82), VERDE], [Vector2(398, 120), AZUL], [Vector2(468, 164), MORADO], [Vector2(426, 222), VERDE],
	[Vector2(404, 236), ROJO], [Vector2(448, 236), MORADO], [Vector2(440, 288), AZUL], [Vector2(42, 276), ROJO],
	[Vector2(102, 288), VERDE], [Vector2(186, 284), MORADO], [Vector2(290, 284), AZUL], [Vector2(192, 240), AZUL],
	[Vector2(286, 240), ROJO], [Vector2(336, 230), VERDE], [Vector2(180, 144), ROJO], [Vector2(166, 150), AZUL],
	[Vector2(288, 146), AZUL], [Vector2(244, 130), VERDE], [Vector2(242, 166), BLANCO],
]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var rival: Npc = $Entidades/Rival
@onready var guardiana: Npc = $Entidades/Guardiana


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	var gente: Dictionary[String, Array] = {"Anciano": ANCIANO, "Tejedora": TEJEDORA, "Pulidor": PULIDOR,
		"Nina": [NINA], "Guardiana": GUARDIANA}
	for nombre: String in gente:
		var npc: Npc = get_node("Entidades/" + nombre)
		var textos: Array[String] = []
		textos.assign(gente[nombre])
		npc.accion = func(_j: Node) -> void: await npc.decir(textos)
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	poner_gemas(GEMAS)
	_preparar_rival()
	recibir_derrotado(rufina)
	if EstadoJuego.bandera(BANDERA_RIVAL) and NivelDD2.postgame() and Legendario.alguno_visto_por_el_rival() \
			and not Legendario.sin_ver_por_el_rival(true).is_empty():
		otro_legendario()


# ------------------------------------------------------------------ EL RIVAL, EN LA ENTRADA

func _preparar_rival() -> void:
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.sprite.texture = rival.textura
	rival.nombre = EstadoJuego.nombre_contraparte()
	rival.colocar(SITIO_RIVAL, Vector2i.LEFT)
	if EstadoJuego.bandera(BANDERA_RIVAL) and NivelDD2.postgame():
		rival.accion = func(_j: Node) -> void: await revancha_rival()
	elif EstadoJuego.bandera(BANDERA_RIVAL):
		rival.accion = func(_j: Node) -> void: await rival.decir(TEXTO_RIVAL_ESPERANDO)
	else:
		rival.accion = func(_j: Node) -> void: await encuentro_rival()


func _al_terminar_paso(casilla: Vector2i) -> void:
	if _rival_esperando() and casilla in CAMINO_RIVAL and not jugador.bloqueado:
		await encuentro_rival()
		return
	await super(casilla)


func _rival_esperando() -> bool:
	return is_instance_valid(rival) and not EstadoJuego.bandera(BANDERA_RIVAL)


## Escena 1: el "!", se acerca, reta, luchan y, gane o pierda, se queda cuidando la entrada.
func encuentro_rival() -> void:
	if not _rival_esperando():
		return
	jugador.bloqueado = true
	await rival.mostrar_emote(&"!", 0.7)
	if jugador.casilla.y == rival.casilla.y and absi(jugador.casilla.x - rival.casilla.x) > 1:
		await rival.seguir_ruta([Vector2i(signi(jugador.casilla.x - rival.casilla.x), 0)])
	rival.mirar(_hacia(rival.casilla, jugador.casilla))
	jugador.colocar(jugador.casilla, _hacia(jugador.casilla, rival.casilla))
	await rival.decir(TEXTOS_RETO_RIVAL)
	await _combate_rival()
	var adios: Array[String] = TEXTOS_RIVAL_ADIOS.duplicate()
	adios[-1] = adios[-1] % EstadoJuego.nombre_visible()
	await rival.decir(adios)
	EstadoJuego.poner_bandera(BANDERA_RIVAL)
	rival.accion = func(_j: Node) -> void: await rival.decir(TEXTO_RIVAL_ESPERANDO)
	jugador.bloqueado = false


## Postgame: la revancha con el rival, las veces que quieras.
func revancha_rival() -> void:
	jugador.bloqueado = true
	if not EstadoJuego.bandera(&"rival_postgame_hablado"):
		await rival.decir(TEXTO_RIVAL_POSTGAME)
		EstadoJuego.poner_bandera(&"rival_postgame_hablado")
	if await rival.preguntar(TEXTO_RIVAL_OTRA, OPCIONES_RIVAL) == 0:
		await _combate_rival(true)
	else:
		await rival.decir(TEXTO_RIVAL_NO)
	jugador.bloqueado = false


## Postgame: llegas con un legendario que el rival no ha visto (ya vio otro): lo llama y reta otra vez.
func otro_legendario() -> void:
	while Transicion.ocupada:
		await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	while jugador.bloqueado or Dialogo.activo:
		await get_tree().process_frame
	jugador.bloqueado = true
	var ids: Array[StringName] = Legendario.sin_ver_por_el_rival(true)
	await rival.mostrar_emote(&"!", 0.7)
	rival.mirar(_hacia(rival.casilla, jugador.casilla))
	var textos: Array[String] = TEXTOS_RIVAL_OTRO.duplicate()
	textos[0] = textos[0] % Catalogo.obtener_especie(ids[0]).nombre.to_upper()
	await rival.decir(textos)
	await _combate_rival(true)
	for id: StringName in ids:
		EstadoJuego.poner_bandera(Legendario.bandera_rival_vio(id))
	await rival.decir(TEXTOS_RIVAL_OTRO_ADIOS)
	rival.mirar(Vector2i.LEFT)
	jugador.bloqueado = false


## La dirección (de las cuatro) que más se acerca de `desde` a `hasta`.
static func _hacia(desde: Vector2i, hasta: Vector2i) -> Vector2i:
	var d: Vector2i = hasta - desde
	if absi(d.x) >= absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y))


## Su equipo: los cinco de OTROS_RIVAL según el inicial del jugador (ya evolucionados si toca) y su inicial, del
## todo evolucionado, de as.
static func equipo_rival() -> Array:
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


## Combate de la historia: si el jugador pierde no vuelve a curarse (el rival se queda igual); el equipo se cura.
func _combate_rival(revancha: bool = false) -> void:
	var equipo: Array = equipo_rival()
	if revancha:
		equipo = equipo.map(func(par: Array) -> Array: return [evolucion_a(par[0], Balance.NIVEL_MAXIMO), Balance.NIVEL_MAXIMO])
	var rivales: Array[DinoInstancia] = []
	for par: Array in equipo:
		rivales.append(EstadoJuego.crear_dino(par[0], par[1]))
	var opciones: Dictionary = {
		"modo_ia": IaRival.MODO_ENTRENADOR,
		"nombre_entrenador": rival.nombre,
		"quien": rival.nombre,
		"escenario": "espejismo",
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
