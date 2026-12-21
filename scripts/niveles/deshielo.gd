extends NivelDD2
## Mapa 2 · Campamento del Deshielo (mundo.md 8; historia.md, escenas 5 y 6). Un alto en el camino:
## la tienda roja y blanca de Rufina (cura y guarda los dinos en su corral), la verde y blanca de
## Harry (vende), tres parches de hierba alta y tres entrenadores. La primera vez, el tipo raro espera
## en el camino, atrapa un Voltardilla para enseñar cómo se hace y regala 5 redes.

const ESCENA_TIENDA: PackedScene = preload("res://scenes/ui/tienda.tscn")

const TEXTOS_TIPO_RARO: Array[String] = ["¿Aún sin redes? Mira y aprende."]
const TEXTOS_CAPTURA: Array[String] = [
	"¡Un VOLTARDILLA salvaje sale del pasto alto!",
	"El tipo raro le lanza una red…",
]
const TEXTO_ATRAPADO: String = "¡Atrapado!"
const TEXTOS_LECCION: Array[String] = [
	"¿Ves? Primero lo cansas un poco y después le lanzas la red. Cuanto más herido, más fácil.",
	"Toma, 5 redes. No me las devuelvas.",
]
const TEXTO_RECIBE_REDES: String = "¡Recibiste 5 REDES!"
const TEXTO_TIPO_RARO_SE_VA: String = "Jajaja, nos vemos. ¡Ponte las pilas!"

const PRESENTACION_RUFINA: String = "Siéntate junto al fuego, {mijo|mija}. Tus dinos estarán como nuevos."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, {mijo|mija}?"
const OPCIONES_RUFINA: PackedStringArray = ["CURAR", "CORRAL", "SALIR"]
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Echo unas hierbas al fuego…",
	"¡Listo! Me encontrarás en cada pueblo. Bueno… o yo a ti.",
]
const TEXTO_RUFINA_ADIOS: String = "Abrígate, que hace frío."
const PRESENTACION_HARRY: String = "Pociones, redes, remedios… lo que pide el camino."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const OPCIONES_HARRY: PackedStringArray = ["COMPRAR", "SALIR"]
const TEXTO_HARRY_ADIOS: String = "Que los huesos te guíen."
## objetos.md, la tienda de Harry antes del 1.er líder (lo que ya existe en el juego).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
]
const TEXTO_CAZADORA_DE_PASO: String = "Los Tizones van hacia el barranco. Siempre huelen a humo."
const TEXTO_VIEJO_PESCADOR: String = "Los Pterocatcher me roban los peces. Al menos ellos comparten el frío."

## Entrenadores (mundo.md 8): [bandera, equipo, textos].
const CAZADOR: Array = [&"entrenador_deshielo_cazador", [[&"pachydomo", 5]], {
	"reto": "¡Alto! Nadie cruza mi coto sin pelear.",
	"vencido": "Buena caza. Te la ganaste.",
	"despues": "Los Pachydomo embisten de cabeza. Apártate a tiempo.",
	"gana": "Vuelve cuando sepas cazar.",
}]
const NINO_DE_LA_TRIBU: Array = [&"entrenador_deshielo_nino", [[&"voltardilla", 5], [&"voltardilla", 6]], {
	"reto": "¡Mis Voltardilla dan corrientazos! ¿Te atreves?",
	"vencido": "¡Ay! Mis Voltardilla se quedaron sin chispa.",
	"despues": "Cuando crezca tendré un Voltardilla enorme.",
	"gana": "¡Corrientazo! Jejeje.",
}]
const PESCADORA_DEL_HIELO: Array = [&"entrenador_deshielo_pescadora", [[&"pterocatcher", 6]], {
	"reto": "Mi Pterocatcher pesca en el agujero del lago. ¿Y tú qué pescas?",
	"vencido": "Se me escapó el pez gordo…",
	"despues": "En la orilla helada sale algo raro. Yo solo he visto su sombra.",
	"gana": "Así se pesca.",
}]

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"
const CASILLA_HOGUERA: Vector2 = Vector2(9.5, 10.6)
## El tipo raro entra en la hierba alta a atrapar, vuelve y se va por el camino de la derecha.
const RUTA_TIPO_RARO_HIERBA: Array[Vector2i] = [Vector2i.DOWN, Vector2i.DOWN]
const RUTA_TIPO_RARO_SALIDA: Array[Vector2i] = [Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN,
		Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT,
		Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT,
		Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var tipo_raro: Npc = $Entidades/TipoRaro


func _ready() -> void:
	super()
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.TUNDRA, Rect2(Vector2.ZERO, Vector2(480, 320)))
	atmosfera.agregar_luz_fuego(CASILLA_HOGUERA * Jugador.TAM_CASILLA, 26.0)
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = _hablar_rufina
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = _hablar_harry
	($Entidades/CazadoraDePaso as Npc).textos = PackedStringArray([TEXTO_CAZADORA_DE_PASO])
	($Entidades/ViejoPescador as Npc).textos = PackedStringArray([TEXTO_VIEJO_PESCADOR])
	_entrenador($Entidades/Cazador as Npc, CAZADOR)
	_entrenador($Entidades/NinoDeLaTribu as Npc, NINO_DE_LA_TRIBU)
	_entrenador($Entidades/PescadoraDelHielo as Npc, PESCADORA_DEL_HIELO)
	if EstadoJuego.bandera(EstadoJuego.BANDERA_REDES_TIPO_RARO):
		_quitar(tipo_raro)
	else:
		_escena_tipo_raro()
	recibir_derrotado(rufina)


func _entrenador(npc: Npc, datos: Array) -> void:
	npc.accion = func(_j: Node) -> void: await luchar_entrenador(npc, datos[0], datos[1], datos[2])
	vigilar(npc, datos[0])


## Escena 5: el tipo raro enseña a atrapar y regala 5 redes.
func _escena_tipo_raro() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	tipo_raro.mirar(Vector2i.UP)
	await tipo_raro.mostrar_emote(&"!", 0.6)
	await tipo_raro.decir(TEXTOS_TIPO_RARO)
	await tipo_raro.seguir_ruta(RUTA_TIPO_RARO_HIERBA)
	await Dialogo.decir(TEXTOS_CAPTURA)
	Sonido.efecto(&"red_lanzar")
	await get_tree().create_timer(0.45).timeout
	for i: int in 3:
		Sonido.efecto(&"red_sacudida")
		await get_tree().create_timer(0.35).timeout
	Sonido.efecto(&"atrapado")
	await tipo_raro.decir(TEXTO_ATRAPADO)
	EstadoJuego.anotar_visto(&"voltardilla")
	await tipo_raro.seguir_ruta([Vector2i.UP, Vector2i.UP])
	tipo_raro.mirar(Vector2i.UP)
	await tipo_raro.decir(TEXTOS_LECCION)
	EstadoJuego.agregar_objeto(Objetos.RED, Balance.REDES_DE_REGALO)
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_REDES_TIPO_RARO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_REDES)
	await tipo_raro.decir(TEXTO_TIPO_RARO_SE_VA)
	jugador.bloqueado = false
	await tipo_raro.seguir_ruta(RUTA_TIPO_RARO_SALIDA, true)
	_quitar(tipo_raro)


func _hablar_rufina(_jugador: Node) -> void:
	var nueva: bool = await rufina.presentarse()
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_RUFINA_CONOCIDA)
	if nueva:
		await _curar()
	while true:
		var eleccion: int = await rufina.preguntar(TEXTO_RUFINA_PREGUNTA, OPCIONES_RUFINA)
		match eleccion:
			0:
				await _curar()
			1:
				var corral: PantallaCorral = PantallaCorral.new()
				add_child(corral)
				await corral.abrir()
				corral.queue_free()
			_:
				await rufina.decir(TEXTO_RUFINA_ADIOS)
				return


func _curar() -> void:
	await rufina.decir(TEXTOS_RUFINA_CURA[0])
	var curacion: Curacion = Curacion.new()
	add_child(curacion)
	await curacion.curar()
	curacion.queue_free()
	apuntar_curacion(PUNTO_JUNTO_RUFINA)
	await rufina.decir(TEXTOS_RUFINA_CURA[1])


func _hablar_harry(_jugador: Node) -> void:
	await harry.presentarse()
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_HARRY_CONOCIDO)
	if await harry.preguntar(TEXTO_HARRY_PREGUNTA, OPCIONES_HARRY) == 0:
		var tienda: Tienda = ESCENA_TIENDA.instantiate()
		tienda.vendedor = harry.nombre
		add_child(tienda)
		await tienda.abrir(ARTICULOS_HARRY)
		tienda.queue_free()
	await harry.decir(TEXTO_HARRY_ADIOS)


func _quitar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)
