extends NivelRio
## Puerto Junco (mundo.md 10, mapa 1; historia.md, capítulo 3, escena 1): el Bosque Hondo se abre a una orilla
## ancha con un pueblo de cabañas de juncos sobre pilotes y balsas amarradas por todas partes. Río abajo suenan
## unos tambores que no paran desde hace tres días (los Estruendo). En el muelle espera el rival (3.ª batalla);
## el Abuelo Remo regala un inicial en su cabaña y Don Cambalache cambia dinos desde su balsa de conchas.
## Rufina y Harry, con su ropa de los ríos. Por la pasarela se sigue río abajo, hacia Aldea Tres Ríos.

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"

const PRESENTACION_RUFINA: String = "¡Agua clara, criatura! Aquí me tienes, con falda de juncos. Siéntate, que tus dinos vienen empapados."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Un poco de agua del río, unas hierbas…",
	"¡Listo! Como recién pescados.",
]
const TEXTO_RUFINA_ADIOS: String = "Y no te acerques a esos tambores, que me dan dolor de cabeza."
const PRESENTACION_HARRY: String = "¡Agua clara! Mira qué capa: hojas enceradas. Ni una gota pasa. Ni una."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen… y que no se te mojen."
## objetos.md, la tienda de Harry antes del 4.º líder: se suman la Superpoción, el Antídoto y la Red resistente.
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

## Los de las orillas (mundo.md 10, mapa 1): [bandera, equipo, textos].
const PESCADOR: Array = [&"entrenador_puerto_pescador", [[&"dunkletipus", 14], [&"dunkletipus", 15]], {
	"reto": ["¡Agua clara, forastero! …Ah, se responde \"¡Y corriente!\". Ya aprenderás.",
		"Hoy no pica nada. ¡A ver si picas tú!"],
	"ultimo": "¡Los Dunkletipus no sueltan lo que muerden!",
	"vencido": "¡Y corriente! …¿Ves? Ya lo has aprendido.",
	"despues": "Esos tambores espantan a los peces. Tres días sin sacar nada. ¡Tres!",
	"gana": "Hoy pesqué algo, por fin.",
}]
const NINA: Array = [&"entrenador_puerto_nina", [[&"manglespino", 15]], {
	"reto": "¡Agua clara! ¿Sabes nadar? ¡Yo sí, desde que nací! ¡Y luchar también!",
	"vencido": "¡Uy! Casi me caigo de la balsa.",
	"despues": "Salto de balsa en balsa hasta el final del muelle. ¡Y nunca me he caído! Bueno, una vez.",
	"gana": "¡Te gané! ¡Ahora tienes que saltar a la balsa!",
}]
const TEXTO_VENDEDORA: String = "¡Agua clara! Hoy no hay pescado. Esos tambores llevan tres días sin parar."
const TEXTO_VENDEDORA_DESPUES: String = "La cesta vacía pesa más que la llena, ¿sabes? Pesa de pena."

## Llegada: el pueblo y, a lo lejos, los tambores (una sola vez).
const BANDERA_LLEGADA: StringName = &"puerto_tambores_oidos"
const TEXTO_TAMBORES: String = "…Bum. Bum-bum. Bum. Río abajo, a lo lejos, se oyen tambores."

## El rival (3.ª batalla, mundo.md 6.3): 3 dinos, as 16. Su inicial ya evolucionó; los otros dos le plantan cara
## al inicial del jugador.
const BANDERA_RIVAL: StringName = &"rival_puerto_hecho"
const MUELLE: Array[Vector2i] = [Vector2i(14, 13), Vector2i(15, 13)]
const NIVEL_AS_RIVAL: int = 16
const OTROS_RIVAL: Dictionary[StringName, Array] = {
	&"t_rey": [[&"mamuthus", 14], [&"dunkletipus", 15]],
	&"mozza": [[&"voltardilla", 14], [&"brontopress", 15]],
	&"trice": [[&"criolophus", 14], [&"pterocatcher", 15]],
}
const TEXTOS_RETO_RIVAL: Array[String] = [
	"¡Ey, ey, ey! ¿Has oído ese escándalo? ¡Seguro que es una fiesta!",
	"Pero primero… ¡a ver quién ha crecido más!",
]
const TEXTO_RIVAL_PIERDE: String = "¡Otra vez! ¿Qué le das de comer a tus dinos?"
const TEXTO_RIVAL_GANA: String = "¡Ja! Mi equipo está que arde."
const TEXTO_RIVAL_ADIOS: String = "Bueeeeeno. Voy a ver qué es. ¡Adiós!"
## Por dónde se va: la pasarela, río abajo.
const FILA_PASARELA: int = 12
const SALIDA_RIVAL_X: int = 30

## Don Cambalache (mundo.md 10.1): cambia una forma base de 330 o menos por otra del mismo nivel que le gana.
const CAMBIOS: Dictionary[StringName, StringName] = {
	&"t_rey": &"ictiorey", &"veloraz": &"dunkletipus", &"carnivex": &"ictiorey",
	&"mozza": &"manglespino", &"dunkletipus": &"ferroboa", &"ictiorey": &"parasiphon",
	&"trice": &"pterocatcher", &"parasiphon": &"veloraz", &"brontopress": &"carnivex",
	&"manglespino": &"pterocatcher", &"ferroboa": &"carnivex",
	&"voltardilla": &"mamuthus", &"truenolobo": &"saberbeast", &"criolophus": &"minmetal",
	&"pachydomo": &"phorusrhacos", &"pterocatcher": &"voltardilla", &"phorusrhacos": &"voltardilla",
	&"mamuthus": &"brontopress", &"saberbeast": &"manglespino", &"minmetal": &"veloraz",
}
const PRESENTACION_CAMBALACHE: String = "¡Agua clara! Yo no vendo: cambio. Tú me das un dino y yo te doy otro que le gana. Mismo nivel, palabra."
const TEXTO_CAMBALACHE_PREGUNTA: String = "¿Hacemos un cambio?"
const TEXTO_CAMBALACHE_ELEGIR: String = "¿Qué dino me ofreces?"
const TEXTO_CAMBALACHE_OFERTA: String = "Por tu %s te doy un %s de nivel %d. Es de %s: le gana al tuyo. ¿Trato?"
const TEXTO_CAMBALACHE_NO_ACEPTA: String = "Ese es demasiado fuerte para mi balsa."
const TEXTO_CAMBALACHE_HECHO: String = "¡Trato hecho! Las conchas no mienten."
const TEXTO_CAMBALACHE_ADIOS: String = "¡Y corriente! Aquí estaré, con mis jaulas vacías."
const SI_NO: PackedStringArray = ["SÍ", "NO"]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var rival: Npc = $Entidades/Rival
@onready var cambalache: Npc = $Entidades/Cambalache


func _ready() -> void:
	super()
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	var vendedora: Npc = $Entidades/Vendedora
	vendedora.textos = PackedStringArray([TEXTO_VENDEDORA, TEXTO_VENDEDORA_DESPUES])
	preparar_entrenador($Entidades/Pescador, PESCADOR)
	preparar_entrenador($Entidades/Nina, NINA)
	cambalache.presentacion = PRESENTACION_CAMBALACHE
	cambalache.accion = func(_j: Node) -> void: await atender_cambalache()
	var este: Salida = $Salidas/SalidaEste
	este.mensaje_bloqueada = "La pasarela sigue río abajo, hacia los tambores. (Próximamente)"
	if EstadoJuego.bandera(BANDERA_RIVAL):
		rival.queue_free()
	else:
		_vestir_rival()
	recibir_derrotado(rufina)
	if not EstadoJuego.bandera(BANDERA_LLEGADA):
		_oir_tambores.call_deferred()


func _oir_tambores() -> void:
	await get_tree().create_timer(0.6).timeout
	if EstadoJuego.bandera(BANDERA_LLEGADA) or jugador.bloqueado:
		return
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	jugador.bloqueado = true
	await Dialogo.decir(TEXTO_TAMBORES)
	jugador.bloqueado = false


# ------------------------------------------------------------------ EL RIVAL, EN EL MUELLE

## El rival es el personaje que el jugador no escogió.
func _vestir_rival() -> void:
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.sprite.texture = rival.textura
	rival.nombre = EstadoJuego.nombre_contraparte()
	rival.accion = func(_j: Node) -> void: await encuentro_rival()


func _al_terminar_paso(casilla: Vector2i) -> void:
	if _rival_esperando() and casilla in MUELLE and not jugador.bloqueado:
		await encuentro_rival()
		return
	await super(casilla)


func _rival_esperando() -> bool:
	return is_instance_valid(rival) and not EstadoJuego.bandera(BANDERA_RIVAL)


## Su equipo: dos que le plantan cara al inicial del jugador y su inicial, ya evolucionado, de as.
func equipo_rival() -> Array:
	var propio: StringName = EstadoJuego.inicial_del_jugador()
	var inicial: StringName = EstadoJuego.inicial_del_rival()
	var evolucion: StringName = Catalogo.obtener_especie(inicial).evoluciona_a
	var equipo: Array = (OTROS_RIVAL.get(propio, OTROS_RIVAL[&"t_rey"]) as Array).duplicate(true)
	equipo.append([evolucion if evolucion != &"" else inicial, NIVEL_AS_RIVAL])
	return equipo


## Escena 1: el "!", sube por el muelle hasta el jugador, reta, luchan y, gane o pierda, se va río abajo.
func encuentro_rival() -> void:
	if not _rival_esperando():
		return
	jugador.bloqueado = true
	await rival.mostrar_emote(&"!", 0.7)
	await rival.seguir_ruta(_ruta_hasta_jugador(), true)
	rival.mirar(Vector2i.UP)
	jugador.colocar(jugador.casilla, Vector2i.DOWN)
	await rival.decir(TEXTOS_RETO_RIVAL)
	await _combate_rival()
	await rival.decir(TEXTO_RIVAL_ADIOS)
	EstadoJuego.poner_bandera(BANDERA_RIVAL)
	await rival.seguir_ruta(_ruta_salida(), true)
	rival.queue_free()
	jugador.bloqueado = false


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
		"escenario": _escenario_combate(),
		"monedas_derrota": 0,
		"premios_victoria": [TEXTO_RIVAL_PIERDE,
			{"monedas": Balance.monedas_por_equipo(equipo.map(func(par: Array) -> int: return par[1]))}],
		"textos_derrota": [TEXTO_RIVAL_GANA],
	}
	var retrato: Texture2D = retrato_de(rival)
	if retrato != null:
		opciones["retrato_entrenador"] = retrato
	var pantalla: PantallaCombate = ESCENA_COMBATE.instantiate()
	add_child(pantalla)
	var resultado: int = await pantalla.combatir(EstadoJuego.equipo, rivales, opciones)
	pantalla.queue_free()
	resultados_entrenadores.append(resultado)
	if resultado != MotorCombate.Resultado.VICTORIA:
		EstadoJuego.curar_equipo()


## Sube por el muelle hasta la casilla de debajo del jugador (el muelle tiene dos columnas).
func _ruta_hasta_jugador() -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var c: Vector2i = rival.casilla
	while c.y > jugador.casilla.y + 1:
		c += Vector2i.UP
		pasos.append(Vector2i.UP)
	while c.x != jugador.casilla.x:
		var lado: Vector2i = Vector2i(signi(jugador.casilla.x - c.x), 0)
		c += lado
		pasos.append(lado)
	return pasos


## A la otra columna del muelle, arriba hasta la pasarela y por ella río abajo, fuera del mapa.
func _ruta_salida() -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var c: Vector2i = rival.casilla
	if c.x == jugador.casilla.x:
		var lado: Vector2i = Vector2i.RIGHT if c.x == MUELLE[0].x else Vector2i.LEFT
		c += lado
		pasos.append(lado)
	while c.y > FILA_PASARELA:
		c += Vector2i.UP
		pasos.append(Vector2i.UP)
	while c.x < SALIDA_RIVAL_X:
		c += Vector2i.RIGHT
		pasos.append(Vector2i.RIGHT)
	return pasos


# ------------------------------------------------------------------ DON CAMBALACHE

func atender_cambalache() -> void:
	await cambalache.presentarse()
	while true:
		if await cambalache.preguntar(TEXTO_CAMBALACHE_PREGUNTA, SI_NO) != 0:
			break
		var indice: int = await _elegir_dino_del_equipo()
		if indice < 0:
			continue
		await ofrecer_cambio(indice)
	await cambalache.decir(TEXTO_CAMBALACHE_ADIOS)


func _elegir_dino_del_equipo() -> int:
	var pantalla: PantallaEquipo = PantallaEquipo.new()
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = 12
	add_child(capa)
	capa.add_child(pantalla)
	pantalla.configurar(EstadoJuego.equipo)
	var indice: int = await pantalla.elegir(TEXTO_CAMBALACHE_ELEGIR)
	capa.queue_free()
	return indice


## Lo que daría por el dino `indice` del equipo; si el jugador acepta, se cambian (mismo nivel, vida llena).
## Devuelve true si se cambió.
func ofrecer_cambio(indice: int) -> bool:
	var dino: DinoInstancia = EstadoJuego.equipo[indice]
	var nuevo_id: StringName = que_da_por(dino.especie.id)
	if nuevo_id == &"":
		await cambalache.decir(TEXTO_CAMBALACHE_NO_ACEPTA)
		return false
	var especie: DinoEspecie = Catalogo.obtener_especie(nuevo_id)
	var oferta: String = TEXTO_CAMBALACHE_OFERTA % [dino.nombre_mayusculas(), especie.nombre.to_upper(), dino.nivel,
		especie.tipo]
	if await cambalache.preguntar(oferta, SI_NO) != 0:
		return false
	cambiar_dino(indice, nuevo_id)
	Sonido.efecto(&"se_une")
	await cambalache.decir(TEXTO_CAMBALACHE_HECHO)
	return true


## El dino que da por una especie (vacío si no la acepta: evoluciones, formas base de 360, legendarios…).
static func que_da_por(especie: StringName) -> StringName:
	return CAMBIOS.get(especie, &"")


## Cambia el dino del equipo por uno nuevo del mismo nivel (sus últimos ataques de ese nivel y la vida llena).
static func cambiar_dino(indice: int, nuevo_id: StringName) -> void:
	var nivel: int = EstadoJuego.equipo[indice].nivel
	var nuevo: DinoInstancia = EstadoJuego.crear_dino(nuevo_id, nivel)
	EstadoJuego.equipo[indice] = nuevo
	EstadoJuego.anotar_capturado(nuevo_id)
