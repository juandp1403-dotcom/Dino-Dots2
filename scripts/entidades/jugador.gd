class_name Jugador
extends CharacterBody2D
## Jugador en el mapa (GDD 12.4): se mueve por casillas de 16 px con un Tween y
## nunca cambia de dirección a mitad de casilla. Antes de moverse revisa la casilla
## destino con una consulta de física (capas Muros, NPC e Interactuables).
## Una pulsación corta solo gira al personaje; mantener la tecla lo hace caminar.
## `aceptar` revisa la casilla de enfrente; `menu` pide el menú de pausa.

signal paso_terminado(casilla: Vector2i)
signal interaccion_pedida(objeto: Node)
signal salida_pisada(salida: Node)
signal menu_pedido
## Cada casilla que recorre patinando (para la escarcha que salta, el sonido…).
signal patinando(casilla: Vector2i)
## Pulsó `aceptar` mirando al agua sin nada delante (el nivel ofrece montar un dino acuático).
signal agua_pedida

const TAM_CASILLA: int = 16
const SEGUNDOS_POR_CASILLA: float = 0.2
## Si la tecla se suelta antes de este tiempo, el jugador solo gira.
const SEGUNDOS_GIRO: float = 0.09
const SEGUNDOS_CHOQUE: float = 0.25
## Patinando sobre hielo: más rápido que andando y sin mover las piernas.
const SEGUNDOS_PATINANDO: float = 0.11

const CAPA_MUROS: int = 1 << 0
const CAPA_NPC: int = 1 << 2
const CAPA_INTERACTUABLES: int = 1 << 3
const CAPA_SALIDAS: int = 1 << 4
const MASCARA_BLOQUEO: int = CAPA_MUROS | CAPA_NPC | CAPA_INTERACTUABLES
const MASCARA_INTERACCION: int = CAPA_NPC | CAPA_INTERACTUABLES

const TEXTURAS: Dictionary[String, Texture2D] = {
	"hombre": preload("res://assets/sprites/personajes/jugador.png"),   # el chico de Dino-dots 2
	"mujer": preload("res://assets/sprites/personajes/jugadora.png"),   # la chica de Dino-dots 2
}
## En el postgame (`EstadoJuego.traje_espejismo`), con la ropa de Espejismo.
const RUTA_HOJA: String = "res://assets/sprites/personajes/%s.png"
const HOJAS_ESPEJISMO: Dictionary[String, String] = {"hombre": "jugador_espejismo", "mujer": "jugadora_espejismo"}
## Reacciones en el mapa (tests/herramientas/reacciones_jugador_dd2.py): cuadros de 24×32 como los de caminar,
## filas FILA_SORPRESA y FILA_RETO (columnas: abajo, arriba, izquierda, derecha) y FILA_VICTORIA (4 cuadros).
const REACCIONES: Dictionary[String, Texture2D] = {
	"hombre": preload("res://assets/sprites/personajes/jugador_reacciones.png"),
	"mujer": preload("res://assets/sprites/personajes/jugadora_reacciones.png"),
}
const FILA_SORPRESA: int = 0
const FILA_RETO: int = 1
const FILA_VICTORIA: int = 2
const COLUMNA_REACCION: Dictionary[Vector2i, int] = {
	Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3,
}
## Cuánto sube (px) al saltar de la sorpresa y en el salto de la victoria.
const SALTO_SORPRESA: float = 4.0
const SALTO_VICTORIA: float = 7.0
## Fila de la hoja de sprites para cada dirección (columnas: quieto, paso A, paso B).
const FILA_DIRECCION: Dictionary[Vector2i, int] = {
	Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3,
}
## Montado: la hoja de la montura (4 cuadros: abajo, arriba, izquierda, derecha), dónde caen en ella los pies del
## jugador, la fila de los pies en un cuadro de su hoja de caminar (contando desde la cabeza, que va 24 px por
## encima del centro) y cuánto sube el jugador para ir de pie sobre el lomo.
const RUTA_MONTURA: String = "res://assets/sprites/personajes/montura_agua.png"
const PIE_MONTURA: Vector2 = Vector2(-28, -18)
const PIE_EN_HOJA: float = 31.0 - 24.0
const ALTO_MONTADO: float = -6.0

const ACCIONES: Array = [
	[&"mover_arriba", Vector2i.UP], [&"mover_abajo", Vector2i.DOWN],
	[&"mover_izquierda", Vector2i.LEFT], [&"mover_derecha", Vector2i.RIGHT],
]

var casilla: Vector2i = Vector2i.ZERO
var direccion: Vector2i = Vector2i.DOWN
var moviendo: bool = false
## Lo pone el nivel durante diálogos, menús y combates.
var bloqueado: bool = false
## Si se da, dice si una casilla es de hielo: al pisarla, el jugador sigue de largo en la misma dirección
## hasta chocar con algo o llegar a suelo firme (lo pone NivelDD2 con su capa Hielo).
var resbala: Callable
## Casillas del mapa; fuera de ellas no se puede caminar (vacío = sin límite).
var limites: Rect2i = Rect2i()
## Si se da, dice si una casilla es de agua (lo pone NivelDD2 con su capa Agua): a pie no se entra en ella;
## montado en un dino acuático se nada por ella y, al pisar tierra, se baja.
var agua: Callable
var montado: bool = false
## El dino acuático que lo lleva (por detrás: el jugador va de pie sobre su lomo).
var montura: Sprite2D
var _tween_montura: Tween

var _tiempo_pulsado: float = 0.0
var _girando: bool = false
var _seguir_caminando: bool = false
var _pasos: int = 0
var _ignorar_pulsaciones: bool = false
var _tween_emote: Tween
var _tween_camara: Tween
## La pose de reacción (sorpresa, guardia, victoria), encima de la hoja de caminar, que se esconde mientras.
var reaccion: Sprite2D
var _tween_reaccion: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var camara: Camera2D = $Camara
@onready var emote: Sprite2D = get_node_or_null("Emote") as Sprite2D


func _ready() -> void:
	sprite.texture = hoja_de_caminar()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# La hoja HD (cuatro veces más detalle a la misma medida) si la tiene: se le ven la cara y la ropa.
	TexturaHD.usar_hd(sprite)
	if emote == null:
		emote = _crear_emote()
	BurbujaEmote.crear_sombra(self)
	_crear_reaccion()
	position = position.round()
	_mostrar_cuadro(0)


## La hoja de caminar del personaje; en el postgame, la de Espejismo.
static func hoja_de_caminar() -> Texture2D:
	var quien: String = EstadoJuego.personaje_visible()
	var espejismo: String = RUTA_HOJA % HOJAS_ESPEJISMO.get(quien, "jugador_espejismo")
	if EstadoJuego.traje_espejismo() and ResourceLoader.exists(espejismo):
		return load(espejismo)
	return TEXTURAS.get(quien, TEXTURAS["hombre"])


static func hoja_de_reacciones() -> Texture2D:
	var quien: String = EstadoJuego.personaje_visible()
	var espejismo: String = RUTA_HOJA % (HOJAS_ESPEJISMO.get(quien, "jugador_espejismo") + "_reacciones")
	if EstadoJuego.traje_espejismo() and ResourceLoader.exists(espejismo):
		return load(espejismo)
	return REACCIONES.get(quien, REACCIONES["hombre"])


func _crear_reaccion() -> void:
	reaccion = Sprite2D.new()
	reaccion.name = "Reaccion"
	reaccion.texture = hoja_de_reacciones()
	reaccion.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reaccion.hframes = 4
	reaccion.vframes = 3
	reaccion.offset = sprite.offset
	reaccion.visible = false
	add_child(reaccion)
	move_child(reaccion, sprite.get_index() + 1)
	TexturaHD.usar_hd(reaccion)


## True mientras muestra una reacción en lugar de la hoja de caminar.
func reaccionando() -> bool:
	return reaccion != null and reaccion.visible


func _pose(fila: int, columna: int) -> void:
	reaccion.frame = fila * 4 + columna
	reaccion.visible = true
	sprite.visible = false


## Salta del susto mirando hacia donde mira (sale un dino salvaje de la hierba). Vuelve a su pose al acabar.
func sorprenderse() -> void:
	_pose(FILA_SORPRESA, COLUMNA_REACCION.get(direccion, 0))
	await _saltar(SALTO_SORPRESA, 0.1, 0.13)
	await get_tree().create_timer(0.22).timeout
	dejar_reaccion()


## Se pone en guardia hacia donde mira (un entrenador lo reta) hasta `dejar_reaccion()`.
func ponerse_en_guardia() -> void:
	_pose(FILA_RETO, COLUMNA_REACCION.get(direccion, 0))


## La celebración tras vencer a un líder: se prepara, salta con el puño arriba, aterriza festejando y
## termina en su pose de victoria (de frente). Después vuelve a mirar hacia donde miraba.
func celebrar() -> void:
	_pose(FILA_VICTORIA, 0)
	await get_tree().create_timer(0.35).timeout
	_pose(FILA_VICTORIA, 1)
	Sonido.efecto(&"etapa_sube")
	await _saltar(SALTO_VICTORIA, 0.22, 0.22)
	_pose(FILA_VICTORIA, 2)
	await _saltar(1.5, 0.05, 0.07)
	await get_tree().create_timer(0.3).timeout
	_pose(FILA_VICTORIA, 3)
	await get_tree().create_timer(1.0).timeout
	dejar_reaccion()


func _saltar(alto: float, subida: float, bajada: float) -> void:
	if _tween_reaccion != null and _tween_reaccion.is_valid():
		_tween_reaccion.kill()
	var base: Vector2 = sprite.offset
	_tween_reaccion = create_tween()
	_tween_reaccion.tween_property(reaccion, "offset", base - Vector2(0, alto), subida).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_reaccion.tween_property(reaccion, "offset", base, bajada).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _tween_reaccion.finished


## Vuelve a la hoja de caminar (quieto, mirando hacia donde mira).
func dejar_reaccion() -> void:
	if reaccion == null:
		return
	if _tween_reaccion != null and _tween_reaccion.is_valid():
		_tween_reaccion.kill()
	reaccion.offset = sprite.offset
	reaccion.visible = false
	sprite.visible = true
	_mostrar_cuadro(0)


static func a_posicion(c: Vector2i) -> Vector2:
	return Vector2(c * TAM_CASILLA) + Vector2.ONE * (TAM_CASILLA / 2.0)


static func a_casilla(p: Vector2) -> Vector2i:
	return Vector2i((p / TAM_CASILLA).floor())


func colocar(p_casilla: Vector2i, p_direccion: Vector2i = Vector2i.DOWN) -> void:
	casilla = p_casilla
	position = a_posicion(casilla).round()
	if FILA_DIRECCION.has(p_direccion):
		direccion = p_direccion
	_mostrar_cuadro(0)
	camara.reset_smoothing()


## Ajusta los límites de la cámara al rectángulo del mapa (en píxeles).
func ajustar_camara(rect: Rect2i) -> void:
	camara.limit_left = rect.position.x
	camara.limit_top = rect.position.y
	camara.limit_right = rect.end.x
	camara.limit_bottom = rect.end.y
	camara.reset_smoothing()


## Desacopla la cámara del jugador y hace un paneo suave hasta `destino_mundo`.
func mover_camara_a(destino_mundo: Vector2, segundos: float = 1.2) -> void:
	if _tween_camara != null and _tween_camara.is_valid():
		_tween_camara.kill()
	if not camara.top_level:
		var centro_actual: Vector2 = camara.get_screen_center_position() if is_inside_tree() else camara.global_position
		camara.top_level = true
		camara.global_position = centro_actual
	if segundos <= 0.0:
		camara.global_position = destino_mundo
		camara.reset_smoothing()
		return
	_tween_camara = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween_camara.tween_property(camara, "global_position", destino_mundo, segundos)
	await _tween_camara.finished


## Devuelve la cámara al jugador suavemente y la vuelve a acoplar.
func devolver_camara(segundos: float = 0.8) -> void:
	if _tween_camara != null and _tween_camara.is_valid():
		_tween_camara.kill()
	if segundos <= 0.0:
		camara.top_level = false
		camara.position = Vector2.ZERO
		camara.reset_smoothing()
		return
	camara.top_level = true
	_tween_camara = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween_camara.tween_property(camara, "global_position", global_position, segundos)
	await _tween_camara.finished
	camara.top_level = false
	camara.position = Vector2.ZERO
	camara.reset_smoothing()


## Muestra una burbuja de emoción sobre la cabeza (!, ?, ..., sudor, corazon, enojo).
func mostrar_emote(tipo: StringName, duracion: float = 0.9) -> void:
	if emote == null:
		emote = _crear_emote()
	_tween_emote = BurbujaEmote.animar(self, emote, tipo, duracion, _tween_emote)
	await _tween_emote.finished


func _crear_emote() -> Sprite2D:
	var nodo: Sprite2D = Sprite2D.new()
	nodo.name = "Emote"
	nodo.offset = Vector2(0, -24)
	nodo.z_index = 5
	nodo.visible = false
	add_child(nodo)
	return nodo


func puede_actuar() -> bool:
	return not (moviendo or bloqueado or Dialogo.activo or Transicion.ocupada)


func _physics_process(delta: float) -> void:
	if bloqueado or Dialogo.activo or Transicion.ocupada:
		_ignorar_pulsaciones = true
		return
	if moviendo:
		return
	# Primer cuadro de física tras un texto, un menú o un cambio de escena: si la pantalla va
	# más rápido que la física (p. ej. a 144 Hz), la tecla que cerró el texto todavía cuenta
	# como "recién pulsada" aquí y volvería a hablar con el NPC. Se ignora.
	var ignorar: bool = _ignorar_pulsaciones
	_ignorar_pulsaciones = false
	if not ignorar and Input.is_action_just_pressed(&"menu"):
		_seguir_caminando = false
		menu_pedido.emit()
		return
	if not ignorar and Input.is_action_just_pressed(&"aceptar"):
		_seguir_caminando = false
		_interactuar()
		return
	var dir: Vector2i = _direccion_pulsada()
	if dir == Vector2i.ZERO:
		_girando = false
		_seguir_caminando = false
		return
	if dir != direccion and not _seguir_caminando:
		# Pulsación nueva hacia otro lado: primero gira; si se mantiene, caminará.
		direccion = dir
		_tiempo_pulsado = 0.0
		_girando = true
		_mostrar_cuadro(0)
		return
	if _girando:
		_tiempo_pulsado += delta
		if _tiempo_pulsado < SEGUNDOS_GIRO:
			return
		_girando = false
	direccion = dir
	_intentar_paso()


func _direccion_pulsada() -> Vector2i:
	# Si ya camina en una dirección y sigue pulsada, se mantiene (evita zigzag).
	for par: Array in ACCIONES:
		if par[1] == direccion and Input.is_action_pressed(par[0]):
			return direccion
	for par: Array in ACCIONES:
		if Input.is_action_pressed(par[0]):
			return par[1]
	return Vector2i.ZERO


## True si se puede caminar a la casilla: dentro del mapa y sin muros, NPC ni objetos.
func casilla_libre(destino: Vector2i) -> bool:
	if limites.has_area() and not limites.has_point(destino):
		return false
	if not montado and en_agua(destino):
		return false
	return _consultar(destino, MASCARA_BLOQUEO, true, false) == null


## Libre para un dino que nada (el agua de enfrente sin rocas, NPC ni cosas).
func casilla_libre_montado(destino: Vector2i) -> bool:
	if limites.has_area() and not limites.has_point(destino):
		return false
	return _consultar(destino, MASCARA_BLOQUEO, true, false) == null


func en_agua(c: Vector2i) -> bool:
	return agua.is_valid() and agua.call(c)


func casilla_de_enfrente() -> Vector2i:
	return casilla + direccion


## Paso dado por el juego (escenas): ignora las teclas. Devuelve false si estaba bloqueado.
func paso_forzado(p_direccion: Vector2i) -> bool:
	direccion = p_direccion
	_seguir_caminando = false
	if moviendo or not casilla_libre(casilla + direccion):
		_mostrar_cuadro(0)
		return false
	await _avanzar(false)
	return true


func _intentar_paso() -> void:
	var destino: Vector2i = casilla + direccion
	if not casilla_libre(destino):
		await _chocar()
		return
	await _avanzar(true)


func _avanzar(revisar_salidas: bool) -> void:
	var destino: Vector2i = casilla + direccion
	moviendo = true
	casilla = destino
	_pasos += 1
	var paso: int = 1 if _pasos % 2 == 1 else 2
	_mostrar_cuadro(paso)
	var tween: Tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", a_posicion(destino), SEGUNDOS_POR_CASILLA)
	tween.parallel().tween_callback(_mostrar_cuadro.bind(0)).set_delay(SEGUNDOS_POR_CASILLA * 0.5)
	await tween.finished
	position = a_posicion(casilla).round()
	if resbala.is_valid() and resbala.call(casilla):
		await _patinar()
	if montado and not en_agua(casilla):
		bajarse()
	moviendo = false
	_seguir_caminando = revisar_salidas
	paso_terminado.emit(casilla)
	if not revisar_salidas:
		return
	var salida: Object = _consultar(casilla, CAPA_SALIDAS, false, true)
	if salida != null:
		_seguir_caminando = false
		salida_pisada.emit(salida)


## Sobre el hielo: sigue de largo, quieto y con los pies juntos, mientras la casilla de delante esté libre.
## Para al chocar o al entrar en una casilla que no es de hielo.
func _patinar() -> void:
	_mostrar_cuadro(0)
	while casilla_libre(casilla + direccion):
		casilla += direccion
		var tween: Tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(self, "position", a_posicion(casilla), SEGUNDOS_PATINANDO)
		await tween.finished
		position = a_posicion(casilla).round()
		patinando.emit(casilla)
		if not resbala.call(casilla):
			break


## Choque contra un obstáculo: anda en el sitio un momento (sin moverse de casilla).
func _chocar() -> void:
	moviendo = true
	_pasos += 1
	_mostrar_cuadro(1 if _pasos % 2 == 1 else 2)
	await get_tree().create_timer(SEGUNDOS_CHOQUE * 0.5, true, true).timeout
	_mostrar_cuadro(0)
	await get_tree().create_timer(SEGUNDOS_CHOQUE * 0.5, true, true).timeout
	moviendo = false


func _interactuar() -> void:
	var objeto: Object = _consultar(casilla_de_enfrente(), MASCARA_INTERACCION, true, true)
	if objeto != null and objeto.has_method(&"interactuar"):
		interaccion_pedida.emit(objeto)
	elif objeto == null and not montado and en_agua(casilla_de_enfrente()):
		agua_pedida.emit()


## Devuelve el primer cuerpo o área que ocupa el centro de la casilla (o null).
func _consultar(c: Vector2i, mascara: int, cuerpos: bool, areas: bool) -> Object:
	var parametros: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	parametros.position = a_posicion(c)
	parametros.collision_mask = mascara
	parametros.collide_with_bodies = cuerpos
	parametros.collide_with_areas = areas
	parametros.exclude = [get_rid()]
	var resultado: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(parametros, 1)
	return null if resultado.is_empty() else resultado[0]["collider"]


func _mostrar_cuadro(columna: int) -> void:
	if sprite != null:
		sprite.frame = FILA_DIRECCION.get(direccion, 0) * 3 + (0 if montado else columna)
	if montura != null:
		montura.frame = FILA_DIRECCION.get(direccion, 0)


# ------------------------------------------------------------------ MONTADO EN UN DINO ACUÁTICO

## Sube al dino acuático y, si `saltar`, salta con él a la casilla de agua de enfrente.
func montar(saltar: bool = true) -> void:
	montado = true
	if saltar:
		moviendo = true
		casilla += direccion
		_mostrar_cuadro(0)
		var tween: Tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(self, "position", a_posicion(casilla), SEGUNDOS_POR_CASILLA * 1.5)
		tween.parallel().tween_property(sprite, "position:y", ALTO_MONTADO - 6.0, SEGUNDOS_POR_CASILLA * 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(sprite, "position:y", ALTO_MONTADO, SEGUNDOS_POR_CASILLA * 0.75).set_delay(SEGUNDOS_POR_CASILLA * 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_poner_montura()
		await tween.finished
		position = a_posicion(casilla).round()
	else:
		_poner_montura()
	_mostrar_cuadro(0)
	if saltar:
		moviendo = false
		paso_terminado.emit(casilla)


## Se baja en tierra: el dino se hunde y el jugador vuelve a pisar el suelo.
func bajarse() -> void:
	montado = false
	if _tween_montura != null:
		_tween_montura.kill()
	sprite.position = Vector2.ZERO
	var sombra: Node2D = get_node_or_null("Sombra") as Node2D
	if sombra != null:
		sombra.visible = true
	if montura != null:
		var dino: Sprite2D = montura
		var tween: Tween = create_tween()
		tween.tween_property(dino, "modulate:a", 0.0, 0.25)
		tween.parallel().tween_property(dino, "position:y", dino.position.y + 4.0, 0.25)
		tween.tween_callback(dino.queue_free)
	montura = null
	_mostrar_cuadro(0)


## La montura (diseño del autor, tests/herramientas/montura_dd2.py): una silueta de dino azul con su espuma, por
## detrás del jugador, que va de pie sobre su lomo. Los dos se mecen con el agua.
func _poner_montura() -> void:
	var sombra: Node2D = get_node_or_null("Sombra") as Node2D
	if sombra != null:
		sombra.visible = false
	montura = Sprite2D.new()
	montura.name = "Montura"
	montura.texture = TexturaHD.cargar(RUTA_MONTURA)
	montura.hframes = 4
	montura.centered = false
	montura.offset = PIE_MONTURA
	montura.position = Vector2(0, ALTO_MONTADO + PIE_EN_HOJA)
	TexturaHD.filtrar(montura)
	add_child(montura)
	move_child(montura, sprite.get_index())
	montura.modulate.a = 0.0
	create_tween().tween_property(montura, "modulate:a", 1.0, 0.2)
	montura.frame = FILA_DIRECCION.get(direccion, 0)
	sprite.position.y = ALTO_MONTADO
	var base: float = montura.position.y
	_tween_montura = create_tween().set_loops()
	_tween_montura.tween_property(sprite, "position:y", ALTO_MONTADO - 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	_tween_montura.parallel().tween_property(montura, "position:y", base - 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	_tween_montura.tween_property(sprite, "position:y", ALTO_MONTADO, 0.55).set_trans(Tween.TRANS_SINE)
	_tween_montura.parallel().tween_property(montura, "position:y", base, 0.55).set_trans(Tween.TRANS_SINE)
