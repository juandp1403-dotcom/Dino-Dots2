extends NivelDesierto
## Cañón de los Huesos (mundo.md 11, mapa 3; historia.md, capítulo 4, escena 5). Roca roja y huesos de dinos
## antiguos; al fondo, la guarida de los Buitres con las jaulas de los dinos robados. En la entrada espera la
## Cazadora de huesos: le quitaron a su Hieratorei. Un cazador y un nómada retan de paso. Salitre y Cardo
## defienden la guarida; Espina solo lucha cuando caen los dos. Al perder, deja ir a los dinos: las jaulas se
## abren, los dinos salen corriendo hacia sus dueños y la Cazadora, con su Hieratorei, da la Red de hueso.
## Al sur, la Forja de Obsidiana (próximamente).

const CAZADOR: Array = [&"entrenador_canon_cazador", [[&"titanis", 23]], {
	"reto": ["Aquí abajo los huesos son de los que no miraron por dónde pisaban.", "Mira bien: ¡combate!"],
	"vencido": "Hm. Tienes buen ojo.",
	"despues": "Los Buitres viven arriba, pasando la rampa. Ahí tienen las jaulas.",
	"gana": "Te lo dije: mira por dónde pisas.",
}]
const NOMADA: Array = [&"entrenador_canon_nomada", [[&"carnivex", 23], [&"minmetal", 23]], {
	"reto": ["Este matorral es mío. Lo que salga de él, también.", "¿Vienes a quitármelo?"],
	"vencido": "Llévate lo que quieras. Yo ya me iba.",
	"despues": "En este matorral salen dinos raros. Hasta un Meganflow, dicen.",
	"gana": "Mío sigue siendo.",
}]
const SALITRE: Array = [&"buitre_canon_salitre", [[&"hieratorei", 23], [&"minmetal", 23]], {
	"reto": ["¿Vienes por los dinos? Aquí nada vuelve."],
	"vencido": "…La sal me raja los labios. No las ganas.",
	"despues": "Habla con Espina. Si te deja.",
	"gana": "Te lo dije: aquí nada vuelve.",
}]
const CARDO: Array = [&"buitre_canon_cardo", [[&"phorusrhacos", 23], [&"carnivex", 24]], {
	"reto": ["Al que le quitan, que se aguante. A nosotros nos quitaron todo."],
	"vencido": "¡Ay! Me pinché con mi propia capa.",
	"despues": "Espina está en la cueva. No le gusta perder.",
	"gana": "¿Ves? Que se aguante.",
}]
## La jefa (historia.md, escena 5): antes de su último dino entra en la pantalla y habla.
const ESPINA: Array = [&"buitre_espina_vencida", [[&"carnivex", 24], [&"titanis", 25]], {
	"reto": ["Así funciona el desierto: o robas, o te roban."],
	"ultimo": ["¿Sabes qué pasa aquí cuando pierdes? Que nadie viene a buscarte.", "Titanis. Termina esto."],
	"vencido": "…",
	"despues": "Ya te lo dije: llévatelos. Y no vuelvas por aquí.",
	"gana": "O robas, o te roban. Hoy te robaron a ti.",
}]
const TEXTO_ESPINA_ESPERA: String = "Primero, mis Buitres. Si pasas de ellos, hablamos."
const TEXTOS_ESPINA_FIN: Array[String] = [
	"…Nos quitaron el agua cuando éramos niños. Y los dinos. Nadie nos ayudó.",
	"Aprendimos a no esperar nada de nadie.",
	"…Llévatelos. Que vuelvan con los suyos.",
]
const TEXTO_CORTA: String = "Espina corta las cuerdas de las jaulas con su cuchillo de obsidiana."
const TEXTO_SALEN: String = "¡Los dinos salen corriendo hacia sus dueños!"

const BANDERA_JAULAS: StringName = &"canon_jaulas_abiertas"
const BANDERA_RED: StringName = &"canon_regalo_cazadora"
const TEXTOS_CAZADORA: Array[String] = [
	"Me quitaron a mi Hieratorei. Si me lo devuelves, te doy algo que sé hacer.",
	"Está arriba, en las jaulas de los Buitres. Yo sola no puedo con los tres.",
]
const TEXTO_CAZADORA_REGALO: String = "Mi Hieratorei… Toma. La hago yo, con hueso de las dunas."
const TEXTO_RECIBE_RED: String = "Recibes una Red de hueso."
const TEXTO_CAZADORA_LUEGO: String = "Con una red de hueso, hasta un Titanis se lo piensa dos veces."
const TEXTO_HIERATOREI: String = "El Hieratorei de la Cazadora no se le despega. Te mira y abre el pico."
## Dónde se quedan la Cazadora y su Hieratorei cuando él vuelve (a la derecha de ella).
const CASILLA_HIERATOREI: Vector2i = Vector2i(3, 13)
## La Cazadora sube a la guarida a buscar a su Hieratorei: espera al jugador bajo la cuerda de plumas.
const SITIO_CAZADORA_SUBE: Vector2i = Vector2i(21, 9)
const SITIO_JUGADOR_REGALO: Vector2i = Vector2i(22, 9)

## Las cuatro jaulas (historia.md: "jaulas de ramas llenas de dinos robados"): el dino de dentro y dónde pisa
## (px del dibujo de 480×320). La primera es la del Hieratorei de la Cazadora; los demás, de la Forja.
const JAULAS: Array[Array] = [
	[&"hieratorei", Vector2(269, 124)],
	[&"jabalodon", Vector2(308, 100)],
	[&"pyrobeast", Vector2(421, 134)],
	[&"uthabite", Vector2(419, 183)],
]
const ALTO_DINO_JAULA: float = 26.0
const ALFA_BARROTES: float = 0.6
const RUTA_DINO: String = "res://assets/sprites/dinos/%s.png"
const RUTA_BARROTES: String = "res://assets/sprites/mapas/canon_huesos_barrotes.png"
const RUTA_ABIERTO: String = "res://assets/sprites/mapas/canon_huesos_abierto.png"
## Por dónde corren los dinos al salir: la rampa y el sendero hacia el oeste.
const RUTA_HUIDA: Array[Vector2] = [Vector2(312, 150), Vector2(300, 182), Vector2(-24, 190)]

## Lo que se mira en el mapa.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(24, 3): "La cueva de los Buitres. Dentro huele a humo y a sacos viejos.",
	Vector2i(21, 8): "Una fogata de los Buitres, todavía tibia.",
	Vector2i(22, 8): "Una fogata de los Buitres, todavía tibia.",
	Vector2i(21, 10): "Plumas negras y huesos colgados de una cuerda: la marca de los Buitres.",
	Vector2i(22, 10): "Plumas negras y huesos colgados de una cuerda: la marca de los Buitres.",
	Vector2i(23, 10): "Plumas negras y huesos colgados de una cuerda: la marca de los Buitres.",
	Vector2i(12, 7): "Un cráneo enorme, con los dientes todavía afilados.",
	Vector2i(10, 6): "Las costillas de un dino que ya era viejo cuando el cañón era río.",
	Vector2i(13, 15): "Otro cráneo, con cuernos. Mira hacia la rampa, como si vigilara.",
	Vector2i(15, 14): "Una columna de vértebras tan grandes como piedras.",
	Vector2i(16, 14): "Una columna de vértebras tan grandes como piedras.",
}
## Las jaulas se miran desde donde se puede llegar; el texto cambia al abrirlas.
const CASILLAS_JAULA: Array[Array] = [
	[Vector2i(17, 7), 0], [Vector2i(17, 8), 0], [Vector2i(18, 6), 1], [Vector2i(20, 6), 1],
	[Vector2i(25, 8), 2], [Vector2i(25, 9), 3],
]
const TEXTO_JAULA: String = "Una jaula de ramas atada con cuerdas. Dentro, un %s te mira sin moverse."
const TEXTO_JAULA_ABIERTA: String = "La jaula, abierta y vacía. Las cuerdas, cortadas."
const TEXTO_SALIDA_SUR: String = "Al sur, el cañón se abre a la roca negra: la Forja de Obsidiana. (Próximamente)"

@onready var cazadora: Npc = $Entidades/Cazadora
@onready var salitre: Npc = $Entidades/Salitre
@onready var cardo: Npc = $Entidades/Cardo
@onready var espina: Npc = $Entidades/Espina

var _jaulas: Node2D
var _barrotes: Sprite2D
var _dinos_jaula: Array[Sprite2D] = []
var _letreros: Array[Interactuable] = []
var _hieratorei: Interactuable


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(&"canon_alcanzado")
	preparar_entrenador($Entidades/Cazador, CAZADOR)
	preparar_entrenador($Entidades/Nomada, NOMADA)
	preparar_entrenador(salitre, SALITRE)
	preparar_entrenador(cardo, CARDO)
	espina.accion = _hablar_espina
	cazadora.accion = _hablar_cazadora
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	for nombre: String in ["SalidaSur", "SalidaSur2"]:
		var salida: Salida = get_node("Salidas/" + nombre)
		salida.mensaje_bloqueada = TEXTO_SALIDA_SUR
		salida.activa = false
	if jaulas_abiertas():
		_poner_abierto()
	else:
		_poner_jaulas()


func _escenario_combate() -> String:
	return "canon"


func jaulas_abiertas() -> bool:
	return EstadoJuego.bandera(BANDERA_JAULAS)


# ------------------------------------------------------------------ LAS JAULAS

## Los dinos robados, dentro de sus jaulas: entre el dibujo y los barrotes (recortados del mismo dibujo).
func _poner_jaulas() -> void:
	var fondo: Sprite2D = $Fondo as Sprite2D
	_jaulas = Node2D.new()
	_jaulas.name = "Jaulas"
	_jaulas.position = fondo.position
	fondo.add_sibling(_jaulas)
	for jaula: Array in JAULAS:
		var dino: Sprite2D = _dino(jaula[0])
		dino.position = jaula[1]
		_jaulas.add_child(dino)
		_dinos_jaula.append(dino)
		var respira: Tween = dino.create_tween().set_loops()
		respira.tween_property(dino, "scale:y", dino.scale.y * 1.05, 0.8 + 0.1 * _dinos_jaula.size()).set_trans(Tween.TRANS_SINE)
		respira.tween_property(dino, "scale:y", dino.scale.y, 0.8 + 0.1 * _dinos_jaula.size()).set_trans(Tween.TRANS_SINE)
	_barrotes = Sprite2D.new()
	_barrotes.name = "Barrotes"
	_barrotes.texture = TexturaHD.cargar(RUTA_BARROTES)
	_barrotes.centered = false
	# Medio transparentes: encima del dibujo no cambian nada (son el mismo dibujo) y el dino se ve detrás.
	_barrotes.modulate.a = ALFA_BARROTES
	TexturaHD.filtrar(_barrotes)
	_jaulas.add_child(_barrotes)
	for datos: Array in CASILLAS_JAULA:
		var nombre: String = EstadoJuego.crear_dino(JAULAS[datos[1]][0], 1).nombre()
		_letreros.append(poner_examinable(datos[0], TEXTO_JAULA % nombre))


## Un dino del tamaño de las jaulas, con los pies en su posición. Mira a la derecha (como su sprite).
func _dino(especie: StringName) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = TexturaHD.cargar(RUTA_DINO % especie)
	sprite.scale = Vector2.ONE * (ALTO_DINO_JAULA / sprite.texture.get_height())
	sprite.offset.y = -sprite.texture.get_height() * 0.5
	TexturaHD.filtrar(sprite)
	return sprite


## Después: el dibujo de las jaulas abiertas, sin dinos dentro, y la Cazadora con su Hieratorei.
func _poner_abierto() -> void:
	var fondo: Sprite2D = $Fondo as Sprite2D
	fondo.texture = TexturaHD.cargar(RUTA_ABIERTO)
	TexturaHD.filtrar(fondo)
	if _jaulas != null:
		_jaulas.queue_free()
		_jaulas = null
	_dinos_jaula.clear()
	for letrero: Interactuable in _letreros:
		letrero.name += "_viejo"
		letrero.queue_free()
	_letreros.clear()
	for datos: Array in CASILLAS_JAULA:
		_letreros.append(poner_examinable(datos[0], TEXTO_JAULA_ABIERTA))
	_poner_hieratorei()


func _poner_hieratorei() -> void:
	if _hieratorei != null:
		return
	_hieratorei = _interactuable_en(CASILLA_HIERATOREI, "Hieratorei")
	var sprite: Sprite2D = _dino(&"hieratorei")
	sprite.name = "Sprite"
	sprite.scale = Vector2.ONE * (20.0 / sprite.texture.get_height())
	sprite.offset.y = -sprite.texture.get_height() * 0.5 + 6.0 / sprite.scale.y
	sprite.flip_h = true   # mira a la Cazadora, a su izquierda
	_hieratorei.add_child(sprite)
	_hieratorei.accion = func(_j: Node) -> void:
		Sonido.grito(&"hieratorei")
		await Dialogo.decir(TEXTO_HIERATOREI)
	var respira: Tween = sprite.create_tween().set_loops()
	respira.tween_property(sprite, "scale:y", sprite.scale.y * 1.05, 0.9).set_trans(Tween.TRANS_SINE)
	respira.tween_property(sprite, "scale:y", sprite.scale.y, 0.9).set_trans(Tween.TRANS_SINE)


# ------------------------------------------------------------------ ESPINA

func _hablar_espina(_j: Node) -> void:
	if not EstadoJuego.bandera(ESPINA[0]) and not (EstadoJuego.bandera(SALITRE[0]) and EstadoJuego.bandera(CARDO[0])):
		await espina.decir(TEXTO_ESPINA_ESPERA)
		return
	if EstadoJuego.bandera(ESPINA[0]):
		if not jaulas_abiertas():
			await liberar_dinos()   # ganó, pero la escena se cortó
		else:
			await espina.decir(ESPINA[2]["despues"])
		return
	if await luchar_entrenador(espina, ESPINA[0], ESPINA[1], ESPINA[2]):
		await liberar_dinos()


## Espina deja ir a los dinos: las jaulas se abren y los dinos salen corriendo por la rampa hacia el oeste.
func liberar_dinos() -> void:
	if jaulas_abiertas():
		return
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	for linea: String in TEXTOS_ESPINA_FIN:
		await espina.decir(linea)
	await Dialogo.decir(TEXTO_CORTA)
	Sonido.suceso(&"golpe_piedra", 0.5)
	# El dibujo de las jaulas abiertas aparece encima y los barrotes se van.
	var fondo: Sprite2D = $Fondo as Sprite2D
	var abierto: Sprite2D = Sprite2D.new()
	abierto.texture = TexturaHD.cargar(RUTA_ABIERTO)
	abierto.centered = false
	abierto.position = fondo.position
	abierto.modulate.a = 0.0
	TexturaHD.filtrar(abierto)
	fondo.add_sibling(abierto)
	# Los dinos (y los barrotes) siguen encima: el dibujo nuevo entra justo detrás de ellos.
	var abre: Tween = create_tween().set_parallel()
	abre.tween_property(abierto, "modulate:a", 1.0, 0.6)
	if _barrotes != null:
		abre.tween_property(_barrotes, "modulate:a", 0.0, 0.6)
	await abre.finished
	await Dialogo.decir(TEXTO_SALEN)
	# Cada dino salta de alegría y sale corriendo, uno tras otro.
	var corren: Array[Tween] = []
	for i: int in _dinos_jaula.size():
		var dino: Sprite2D = _dinos_jaula[i]
		Sonido.grito(JAULAS[i][0])
		var tween: Tween = dino.create_tween()
		tween.tween_interval(0.35 * i)
		var salto: float = dino.position.y
		tween.tween_property(dino, "position:y", salto - 6.0, 0.12).set_ease(Tween.EASE_OUT)
		tween.tween_property(dino, "position:y", salto, 0.12).set_ease(Tween.EASE_IN)
		var desde: Vector2 = dino.position
		for punto: Vector2 in RUTA_HUIDA:
			var va_izquierda: bool = punto.x < desde.x
			tween.tween_callback(func() -> void: dino.flip_h = va_izquierda)
			tween.tween_property(dino, "position", punto, desde.distance_to(punto) / 140.0)
			desde = punto
		corren.append(tween)
	for tween: Tween in corren:
		await tween.finished
	EstadoJuego.poner_bandera(BANDERA_JAULAS)
	abierto.queue_free()
	_poner_abierto()
	await _regalo_cazadora()
	jugador.bloqueado = false


## La Cazadora sube con su Hieratorei y da la Red de hueso.
func _regalo_cazadora() -> void:
	if EstadoJuego.bandera(BANDERA_RED):
		return
	var antes: Array = [cazadora.casilla, cazadora.direccion]
	await Transicion.a_negro()
	cazadora.colocar(SITIO_CAZADORA_SUBE, Vector2i.RIGHT)
	jugador.colocar(SITIO_JUGADOR_REGALO, Vector2i.LEFT)
	_hieratorei.position = Jugador.a_posicion(SITIO_CAZADORA_SUBE + Vector2i.LEFT)
	(_hieratorei.get_node(^"Sprite") as Sprite2D).flip_h = false   # ahora ella está a su derecha
	await Transicion.desde_negro()
	Sonido.grito(&"hieratorei")
	await cazadora.decir(TEXTO_CAZADORA_REGALO)
	EstadoJuego.agregar_objeto(Objetos.RED_HUESO)
	EstadoJuego.poner_bandera(BANDERA_RED)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_RED)
	await Transicion.a_negro()
	cazadora.colocar(antes[0], antes[1])
	_hieratorei.position = Jugador.a_posicion(CASILLA_HIERATOREI)
	(_hieratorei.get_node(^"Sprite") as Sprite2D).flip_h = true
	await Transicion.desde_negro()


func _hablar_cazadora(_j: Node) -> void:
	if not jaulas_abiertas():
		await cazadora.decir(TEXTOS_CAZADORA)
		return
	if not EstadoJuego.bandera(BANDERA_RED):
		jugador.bloqueado = true
		await cazadora.decir(TEXTO_CAZADORA_REGALO)
		EstadoJuego.agregar_objeto(Objetos.RED_HUESO)
		EstadoJuego.poner_bandera(BANDERA_RED)
		Sonido.efecto(&"objeto")
		await Dialogo.decir(TEXTO_RECIBE_RED)
		jugador.bloqueado = false
		return
	await cazadora.decir(TEXTO_CAZADORA_LUEGO)
