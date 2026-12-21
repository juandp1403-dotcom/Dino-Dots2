extends PasoGlaciar
## Paso del Glaciar 3 · Salida (mundo.md 8.3; historia.md, escenas 9 y 10): el hielo se derrite, se oye el
## agua y la luz verde del bosque entra por el fondo. A la salida espera el rival, como había dicho: lucha
## y, gane o pierda el jugador, se va al bosque.

const CRANEOS: Array = [
	[Vector2i(11, 4), Objetos.POCION, &"craneo_glaciar_3_pocion"],
	[Vector2i(11, 16), Objetos.RED, &"craneo_glaciar_3_red_a"],
	[Vector2i(20, 14), Objetos.RED, &"craneo_glaciar_3_red_b"],
	[Vector2i(19, 9), Objetos.RED, &"craneo_glaciar_3_red_c"],
]

const BANDERA_RIVAL: StringName = &"rival_glaciar_hecho"
## Al llegar a esta fila (o más arriba) el rival ve al jugador.
const FILA_AVISO: int = 7
const NIVEL_INICIAL_RIVAL: int = 10
const NIVEL_SEGUNDO_RIVAL: int = 8
## El segundo dino del rival, según el inicial del jugador: uno de la tundra que le planta cara.
const SEGUNDO_RIVAL: Dictionary[StringName, StringName] = {
	&"t_rey": &"mamuthus",
	&"mozza": &"voltardilla",
	&"trice": &"criolophus",
}
## Por dónde se va: al bosque, por el fondo.
const SALIDA_RIVAL: Vector2i = Vector2i(14, 0)

const TEXTOS_RETO: Array[String] = [
	"¡Ey, ey, ey! ¿Tú también pasaste a Nevra? Bueeeeeno.",
	"A ver quién ha crecido más.",
]
const TEXTO_RIVAL_PIERDE: String = "¿Qué? ¡Pero si entrené todo el camino!"
const TEXTO_RIVAL_GANA: String = "¡Ja! Yo crecí más."
## Tras perder aquí, el rival se va a recorrer el mundo; en cada aparición cuenta algo de la historia de Sekita.
const TEXTO_DESPEDIDA: Array[String] = [
	"Bueeeeeno. ¿Sabes qué? Ya me cansé de la nieve.",
	"Me voy a explorar el mundo entero. ¡Seguro que hay cosas increíbles por ahí!",
	"El bosque es solo el principio. ¡Nos vemos!",
]

@onready var rival: Npc = $Entidades/Rival


func _ready() -> void:
	super()
	if EstadoJuego.bandera(BANDERA_RIVAL):
		rival.queue_free()
		return
	_vestir_rival()


func _ambiente() -> StringName:
	return &"rio"


func _craneos() -> Array:
	return CRANEOS


## El rival es el personaje que el jugador no escogió (como en la tienda de Velecium).
func _vestir_rival() -> void:
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.sprite.texture = rival.textura
	rival.nombre = EstadoJuego.nombre_contraparte()
	rival.accion = func(_j: Node) -> void: await encuentro_rival()


func _al_terminar_paso(casilla: Vector2i) -> void:
	if _rival_esperando() and casilla.y <= FILA_AVISO and not jugador.bloqueado:
		await encuentro_rival()
		return
	await super(casilla)


func _rival_esperando() -> bool:
	return is_instance_valid(rival) and not EstadoJuego.bandera(BANDERA_RIVAL)


## El equipo del rival: su segundo dino y su inicial, el débil contra el del jugador.
func equipo_rival() -> Array:
	var propio: StringName = EstadoJuego.inicial_del_jugador()
	return [
		[SEGUNDO_RIVAL.get(propio, &"criolophus"), NIVEL_SEGUNDO_RIVAL],
		[EstadoJuego.inicial_del_rival(), NIVEL_INICIAL_RIVAL],
	]


## Escena 10: el "!", se acerca, reta, luchan y, gane o pierda el jugador, se va por el fondo.
func encuentro_rival() -> void:
	if not _rival_esperando():
		return
	jugador.bloqueado = true
	await rival.mostrar_emote(&"!", 0.7)
	await rival.seguir_ruta(_ruta_hasta_jugador(), true)
	rival.mirar(Vector2i.DOWN if rival.casilla.y < jugador.casilla.y else _hacia(rival.casilla, jugador.casilla))
	jugador.colocar(jugador.casilla, _hacia(jugador.casilla, rival.casilla))
	await rival.decir(TEXTOS_RETO)
	await _combate_rival()
	await rival.decir(TEXTO_DESPEDIDA)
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


## Del sitio del rival a la casilla de encima del jugador: baja por su columna y luego se corre de lado.
func _ruta_hasta_jugador() -> Array[Vector2i]:
	var meta: Vector2i = jugador.casilla + Vector2i.UP
	var pasos: Array[Vector2i] = []
	var c: Vector2i = rival.casilla
	while c.y < meta.y:
		c += Vector2i.DOWN
		if c == jugador.casilla:
			break
		pasos.append(Vector2i.DOWN)
	c = rival.casilla + Vector2i.DOWN * pasos.size()
	while c.x != meta.x:
		var lado: Vector2i = Vector2i(signi(meta.x - c.x), 0)
		if c + lado == jugador.casilla or not jugador.casilla_libre(c + lado):
			break
		c += lado
		pasos.append(lado)
	return pasos


## A la columna de la salida y arriba, hasta fuera del mapa.
func _ruta_salida() -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var c: Vector2i = rival.casilla
	while c.x != SALIDA_RIVAL.x:
		var lado: Vector2i = Vector2i(signi(SALIDA_RIVAL.x - c.x), 0)
		if c + lado == jugador.casilla:
			pasos.append(Vector2i.UP)
			c += Vector2i.UP
			continue
		c += lado
		pasos.append(lado)
	while c.y > SALIDA_RIVAL.y - 1:
		c += Vector2i.UP
		pasos.append(Vector2i.UP)
	return pasos


## La dirección (de las 4) que más acerca `desde` a `hasta`.
func _hacia(desde: Vector2i, hasta: Vector2i) -> Vector2i:
	var d: Vector2i = hasta - desde
	if absi(d.x) > absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y)) if d.y != 0 else Vector2i.UP
