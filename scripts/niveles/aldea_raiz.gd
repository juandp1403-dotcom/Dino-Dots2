extends NivelBosque
## Aldea Raíz (mundo.md 9, mapa 1; historia.md, escenas 1 y 2): el pueblo de la tribu del Bosque entre árboles
## gigantes, con casas en los troncos, hamacas y huertos. Rufina y Harry (versión bosque). El camino al Gran
## Árbol cruza el huerto de las Raíces: sus dos agricultores le cortan el paso al forastero (vigilan) y,
## vencidos los dos, su jefa Bellota sale de entre las tomateras y lucha. La escalera del Gran Árbol sube a
## la copa, donde dormita Olmo. A la derecha, el sendero a la ladera (aún cerrado).

const ESCENA_TIENDA: PackedScene = preload("res://scenes/ui/tienda.tscn")
const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"

const PRESENTACION_RUFINA: String = "Túmbate un rato, criatura. Tus dinos estarán como nuevos."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, criatura?"
const OPCIONES_RUFINA: PackedStringArray = ["CURAR", "CORRAL", "SALIR"]
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Unas hojas frescas, un poco de agua…",
	"¡Listo! Aquí todo cura más despacio, pero cura igual.",
]
const TEXTO_RUFINA_ADIOS: String = "Tranqui, que aquí nadie corre."
const PRESENTACION_HARRY: String = "Hojas, raíces, remedios… el bosque da de todo."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const OPCIONES_HARRY: PackedStringArray = ["COMPRAR", "SALIR"]
const TEXTO_HARRY_ADIOS: String = "Que las raíces te guíen."
## objetos.md, la tienda de Harry antes del 2.º líder (lo que ya existe en el juego).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

## Las Raíces (personajes.md, los Semilleros): [bandera, equipo, textos].
const RAIZ_HOMBRE: Array = [&"entrenador_raiz_hombre", [[&"veloraz", 9]], {
	"reto": ["¡Alto! ¿Vienes de arriba? ¿Te mandan las Terrazas?", "¡No vas a tocar la Semilla!"],
	"vencido": "¡Ay! Pegas como una calabaza que cae del árbol.",
	"despues": "Bellota sabrá qué hacer contigo.",
	"gana": "¡Y no vuelvas por el huerto!",
}]
const RAIZ_MUJER: Array = [&"entrenador_raiz_mujer", [[&"parasiphon", 9]], {
	"reto": "¿Otro de las Terrazas? ¡Fuera de nuestro huerto!",
	"vencido": "…Vale. Quizá no eres de arriba.",
	"despues": "Arriba plantan coles hasta en los nidos. ¡Qué gente!",
	"gana": "¡Ja! Las Raíces no se arrancan.",
}]
## Bellota, jefa de las Raíces (historia.md, escena 2): Parasiphon 10 y su as, Brontopress 11.
const BELLOTA: Array = [&"banda_bellota_vencida", [[&"parasiphon", 10], [&"brontopress", 11]], {
	"reto": "¿Otro que viene por la Semilla? ¡Pues tendrás que pasar por encima de mí!",
	"ultimo": ["¡Ni se te ocurra pisar mi huerto!", "¡Brontopress! ¡Siéntate encima si hace falta!"],
	"vencido": "…Vale, no eres de las Terrazas. Eres un forastero que pega fuerte.",
	"despues": "Si ves a Terrón, dile que… no. No le digas nada.",
	"gana": "¡Ja! ¡Las Raíces no se arrancan!",
}]
const TEXTOS_BELLOTA_SEMILLA: Array[String] = [
	"La Semilla ya no está. Se la llevaron arriba, \"para que le dé el sol\".",
	"Si la ves… no. Mejor no la toques. Es nuestra. Bueno, de todos. Bueno… ya me entiendes.",
]

const TEXTOS_VECINO: Array[String] = [
	"Bienvenido, forastero… Tranqui, aquí nadie corre.",
	"Bueno, nadie menos los Semilleros.",
]
const TEXTO_NINA_CHICO: String = "Pasó un chico gritando \"¡Ey, ey, ey!\". Se comió tres tomates y se fue."
const TEXTO_NINA_CHICA: String = "Pasó una chica gritando \"¡Ey, ey, ey!\". Se comió tres tomates y se fue."
const TEXTOS_ABUELO: Array[String] = [
	"Si les hablas, crecen. Si les gritas, también, pero tristes.",
	"A Olmo y a sus plantas no les gusta nada el fuego. Ni los picotazos.",
]
const TEXTO_MUSICO: String = "♪… ¿Prisa? ¿Eso qué es?"
const TEXTO_PARASIPHON: String = "El Parasiphon sopla por su cresta: ¡fuuu-uuu!"

## Por dónde sale Bellota de entre las tomateras: de su escondite en el huerto a su sitio, junto al camino.
const ESCONDITE_BELLOTA: Vector2i = Vector2i(11, 7)
const CASILLA_BELLOTA: Vector2i = Vector2i(13, 7)
const CASILLA_PARASIPHON: Vector2i = Vector2i(19, 10)
## Alto del Parasiphon de la niña en el mapa (px del juego): pequeño, como un dino que te sigue.
const ALTO_PARASIPHON: float = 15.0
const RUTA_DINO: String = "res://assets/sprites/dinos/%s.png"

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry
@onready var raiz_hombre: Npc = $Entidades/RaizHombre
@onready var raiz_mujer: Npc = $Entidades/RaizMujer
@onready var bellota: Npc = $Entidades/Bellota


func _ready() -> void:
	super()
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = _hablar_rufina
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = _hablar_harry
	($Entidades/Vecino as Npc).textos = PackedStringArray(TEXTOS_VECINO)
	var chica: bool = EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE
	($Entidades/Nina as Npc).textos = PackedStringArray([TEXTO_NINA_CHICA if chica else TEXTO_NINA_CHICO])
	($Entidades/Abuelo as Npc).textos = PackedStringArray(TEXTOS_ABUELO)
	($Entidades/Musico as Npc).textos = PackedStringArray([TEXTO_MUSICO])
	_poner_parasiphon()
	for datos: Array in [[raiz_hombre, RAIZ_HOMBRE], [raiz_mujer, RAIZ_MUJER]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			if await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2]) and raices_vencidas() \
					and not bellota.visible:
				await sale_bellota()
		vigilar(npc, entrenador[0])
	bellota.accion = func(_j: Node) -> void: await _luchar_bellota()
	if not raices_vencidas():
		_ocultar(bellota)
	recibir_derrotado(rufina)


func raices_vencidas() -> bool:
	return EstadoJuego.bandera(RAIZ_HOMBRE[0]) and EstadoJuego.bandera(RAIZ_MUJER[0])


func bellota_vencida() -> bool:
	return EstadoJuego.bandera(BELLOTA[0])


## Escena 2: vencidos sus dos agricultores, Bellota sale de entre las tomateras de un salto y reta al jugador.
func sale_bellota() -> void:
	jugador.bloqueado = true
	bellota.colocar(ESCONDITE_BELLOTA, Vector2i.RIGHT)
	bellota.modulate.a = 0.0
	bellota.visible = true
	bellota.process_mode = Node.PROCESS_MODE_INHERIT
	Sonido.efecto(&"paso")
	var tween: Tween = create_tween()
	tween.tween_property(bellota, "modulate:a", 1.0, 0.25)
	await tween.finished
	bellota.saltar()
	await bellota.mostrar_emote(&"enojo", 0.7)
	await bellota.seguir_ruta([Vector2i.RIGHT, Vector2i.RIGHT] as Array[Vector2i], true)
	bellota.mirar(Vector2i.RIGHT if jugador.casilla.x > bellota.casilla.x else Vector2i.DOWN)
	bellota.set_meta(&"ya_te_vio", true)   # ya se vio su enfado: sin otro "!"
	await _luchar_bellota()
	jugador.bloqueado = false


func _luchar_bellota() -> void:
	if bellota_vencida():
		await bellota.decir(BELLOTA[2]["despues"])
		return
	if await luchar_entrenador(bellota, BELLOTA[0], BELLOTA[1], BELLOTA[2]):
		while Transicion.ocupada:
			await get_tree().process_frame
		await bellota.decir(TEXTOS_BELLOTA_SEMILLA)


func _ocultar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


# ------------------------------------------------------------------ EL PARASIPHON DE LA NIÑA

## El Parasiphon pequeño que sigue a la niña: respira (sube y baja) y de vez en cuando da un saltito.
func _poner_parasiphon() -> void:
	var dino: Interactuable = Interactuable.new()
	dino.name = "Parasiphon"
	dino.collision_layer = Jugador.CAPA_INTERACTUABLES
	dino.collision_mask = 0
	var forma: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(14, 14)
	forma.shape = rect
	dino.add_child(forma)
	dino.position = Jugador.a_posicion(CASILLA_PARASIPHON)
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = TexturaHD.cargar(RUTA_DINO % "parasiphon")
	sprite.scale = Vector2.ONE * (ALTO_PARASIPHON / sprite.texture.get_height())
	sprite.flip_h = true   # mira a la niña, a su izquierda
	sprite.offset.y = -sprite.texture.get_height() * 0.5 + 6.0 / sprite.scale.y
	TexturaHD.filtrar(sprite)
	dino.add_child(sprite)
	dino.accion = func(_j: Node) -> void:
		Sonido.grito(&"parasiphon")
		await Dialogo.decir(TEXTO_PARASIPHON)
	$Entidades.add_child(dino)
	var respira: Tween = sprite.create_tween().set_loops()
	respira.tween_property(sprite, "scale:y", sprite.scale.y * 1.05, 0.9).set_trans(Tween.TRANS_SINE)
	respira.tween_property(sprite, "scale:y", sprite.scale.y, 0.9).set_trans(Tween.TRANS_SINE)
	respira.tween_interval(randf_range(1.5, 3.0))
	respira.tween_property(sprite, "position:y", -3.0, 0.1)
	respira.tween_property(sprite, "position:y", 0.0, 0.12)


# ------------------------------------------------------------------ RUFINA Y HARRY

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
