class_name Npc
extends Interactuable
## Personaje del mapa con quien se habla (capa 3, NPC). Usa una hoja de 3 cuadros x 4
## direcciones como la del jugador (filas: abajo, arriba, izquierda, derecha).
## Al hablarle se gira hacia el jugador; luego hace su `accion` o dice sus `textos`.
## Con `decir`, la caja muestra su nombre y, la primera vez que habla, antes se presenta.
## `caminar` lo mueve una casilla (por ejemplo, Steller al apartarse de la salida).

const TAM_CASILLA: int = 16
const SEGUNDOS_POR_CASILLA: float = 0.25
const SEGUNDOS_CORRER: float = 0.12
## Donde se ve bien a quien habla: dentro de la pantalla y por encima de la caja de texto (Dialogo.RECT_CAJA).
const ZONA_VISIBLE: Rect2 = Rect2(8, 8, 224, 96)
const CORRIDO_MAXIMO: float = 64.0
const SEGUNDOS_ENCUADRE: float = 0.25
const META_ENCUADRE: StringName = &"encuadre"
const FILA_DIRECCION: Dictionary[Vector2i, int] = {
	Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3,
}

## Índices de la hoja opcional de poses (grilla 4x2 = 8 poses).
enum Pose {
	SENTADO = 0,
	ARRODILLADO = 1,
	CAIDO = 2,
	CELEBRANDO = 3,
	TRABAJANDO_1 = 4,
	TRABAJANDO_2 = 5,
	SORPRESA = 6,
	HERRAMIENTA = 7,
}

@export var textura: Texture2D
## Hoja opcional de poses (4x2 = 8 poses). Si es null, las poses usan la hoja 3x4 normal.
@export var textura_poses: Texture2D
## Retrato opcional (48x48) para mostrar junto a la caja de diálogo. No se busca solo: los de
## personajes/retratos/ son los de combate (unos 88 px de alto) y no caben en el marco.
@export var retrato: Texture2D
## Emote opcional que se dispara sobre el NPC justo antes de hablar.
@export var emote_al_hablar: StringName = &""
@export var direccion: Vector2i = Vector2i.DOWN
## Si es false, no se gira al hablarle.
@export var mirar_al_jugador: bool = true
## Quién habla en la caja de texto.
@export var nombre: String = ""
## Lo primero que dice en toda la partida (vacío = no se presenta).
@export var presentacion: String = ""

var casilla: Vector2i = Vector2i.ZERO
var caminando: bool = false
var _pasos: int = 0
var _tween_bucle: Tween
var _tween_emote: Tween
## La hoja 3x4 que tenía el sprite al ponerse una pose.
var _hoja_normal: Texture2D

@onready var sprite: Sprite2D = $Sprite
@onready var emote: Sprite2D = get_node_or_null("Emote") as Sprite2D


func _ready() -> void:
	if textura != null:
		sprite.texture = textura
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# La hoja HD (cuatro veces más detalle a la misma medida) si la tiene: se le ven la cara y la ropa.
	TexturaHD.usar_hd(sprite)
	if emote == null:
		emote = _crear_emote()
	BurbujaEmote.crear_sombra(self)
	position = position.round()
	casilla = Vector2i((position / TAM_CASILLA).floor())
	_mostrar_cuadro(0)


func colocar(p_casilla: Vector2i, p_direccion: Vector2i) -> void:
	detener_bucle()
	casilla = p_casilla
	position = _a_posicion(casilla).round()
	mirar(p_direccion)


func mirar(p_direccion: Vector2i) -> void:
	detener_bucle()
	if FILA_DIRECCION.has(p_direccion):
		direccion = p_direccion
	_mostrar_cuadro(0)


## Camina una casilla hacia `p_direccion` (no revisa obstáculos: lo usan las escenas).
func caminar(p_direccion: Vector2i) -> void:
	await _mover_casilla(p_direccion, SEGUNDOS_POR_CASILLA)


## Corre una casilla hacia `p_direccion` (0.12 s por casilla).
func correr(p_direccion: Vector2i) -> void:
	await _mover_casilla(p_direccion, SEGUNDOS_CORRER)


## Recorre una secuencia de pasos por casillas (caminando o corriendo).
func seguir_ruta(pasos: Array[Vector2i], correr_ruta: bool = false) -> void:
	for paso: Vector2i in pasos:
		if paso == Vector2i.ZERO:
			continue
		if correr_ruta:
			await correr(paso)
		else:
			await caminar(paso)


## Aplica una pose de `textura_poses` (4x2). Con índice < 0 o sin hoja de poses, vuelve a la hoja 3x4.
func poner_pose(indice: int, voltear_h: bool = false) -> void:
	detener_bucle()
	_aplicar_pose(indice, voltear_h)


## Cicla en bucle una lista de poses ambientales (tallar piedra, avivar hoguera, etc.).
func bucle_accion(cuadros: Array[int], segundos: float) -> void:
	detener_bucle()
	if cuadros.is_empty() or textura_poses == null or segundos <= 0.0:
		_aplicar_pose(-1, false)
		return
	_aplicar_pose(cuadros[0], false)
	if cuadros.size() == 1:
		return
	_tween_bucle = create_tween().set_loops()
	for i: int in cuadros.size():
		var cuadro: int = cuadros[i]
		_tween_bucle.tween_callback(_aplicar_pose.bind(cuadro, false))
		_tween_bucle.tween_interval(segundos)


## Detiene cualquier bucle de acción ambiental activo.
func detener_bucle() -> void:
	if _tween_bucle != null and _tween_bucle.is_valid():
		_tween_bucle.kill()
	_tween_bucle = null


## Muestra una burbuja de emoción sobre la cabeza (!, ?, ..., sudor, corazon, enojo).
func mostrar_emote(tipo: StringName, duracion: float = 0.9) -> void:
	if emote == null:
		emote = _crear_emote()
	_tween_emote = BurbujaEmote.animar(self, emote, tipo, duracion, _tween_emote)
	await _tween_emote.finished


func _mover_casilla(p_direccion: Vector2i, duracion: float) -> void:
	mirar(p_direccion)
	caminando = true
	casilla += p_direccion
	_pasos += 1
	_mostrar_cuadro(1 if _pasos % 2 == 1 else 2)
	var tween: Tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", _a_posicion(casilla), duracion)
	tween.parallel().tween_callback(_mostrar_cuadro.bind(0)).set_delay(duracion * 0.5)
	await tween.finished
	position = _a_posicion(casilla).round()
	caminando = false


func _aplicar_pose(indice: int, voltear_h: bool) -> void:
	if sprite == null:
		return
	if indice < 0 or textura_poses == null:
		_restaurar_hoja_normal()
		_mostrar_cuadro(0)
		return
	if sprite.texture != textura_poses:
		_hoja_normal = sprite.texture
	sprite.texture = textura_poses
	sprite.hframes = 4
	sprite.vframes = 2
	sprite.frame = clampi(indice, 0, 7)
	sprite.flip_h = voltear_h


func _restaurar_hoja_normal() -> void:
	if sprite == null:
		return
	# Vuelve a la hoja que tenía antes de la pose (puede haberla puesto una escena, no solo `textura`).
	if sprite.texture == textura_poses or sprite.texture == null:
		sprite.texture = _hoja_normal if _hoja_normal != null else textura
	sprite.hframes = 3
	sprite.vframes = 4
	sprite.flip_h = false


func _crear_emote() -> Sprite2D:
	var nodo: Sprite2D = Sprite2D.new()
	nodo.name = "Emote"
	nodo.offset = Vector2(0, -24)
	nodo.z_index = 5
	nodo.visible = false
	add_child(nodo)
	return nodo


## Saltito para que se note quién habla.
func saltar() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "position:y", -4.0, 0.09)
	tween.tween_property(sprite, "position:y", 0.0, 0.09)


func interactuar(jugador: Node) -> void:
	if mirar_al_jugador and jugador != null and "direccion" in jugador:
		mirar(-(jugador.direccion as Vector2i))
	revisado.emit(jugador)
	if accion.is_valid():
		await accion.call(jugador)
	elif not textos.is_empty():
		await decir(Array(textos))


func decir(lineas: Variant) -> void:
	_encuadrar()
	await presentarse()
	await Dialogo.decir(lineas, nombre, retrato, self, emote_al_hablar)
	_soltar_encuadre()


func preguntar(texto: String, opciones: PackedStringArray) -> int:
	_encuadrar()
	await presentarse()
	var eleccion: int = await Dialogo.preguntar(texto, opciones, true, nombre)
	_soltar_encuadre()
	return eleccion


## Quien habla siempre se ve: si queda debajo de la caja de texto (o casi fuera de la pantalla), la cámara se corre
## lo justo mientras habla. Si está lejos (una voz) o una escena ya mueve la cámara, no se toca.
func _encuadrar() -> void:
	var camara: Camera2D = get_viewport().get_camera_2d() if is_inside_tree() else null
	if camara == null or not is_visible_in_tree():
		return
	var actual: Vector2 = camara.offset
	if actual != Vector2.ZERO and not camara.has_meta(META_ENCUADRE):
		return
	var medio: Vector2 = get_viewport_rect().size / camara.zoom / 2.0
	var p: Vector2 = global_position - (camara.get_screen_center_position() - actual) + medio
	var a: Vector2 = p.clamp(ZONA_VISIBLE.position, ZONA_VISIBLE.end)
	var corrido: Vector2 = (p - a).round()
	if absf(corrido.x) > CORRIDO_MAXIMO or absf(corrido.y) > CORRIDO_MAXIMO:
		corrido = Vector2.ZERO
	if corrido != actual:
		_correr_camara(camara, corrido)


func _soltar_encuadre() -> void:
	var camara: Camera2D = get_viewport().get_camera_2d() if is_inside_tree() else null
	if camara != null and camara.has_meta(META_ENCUADRE):
		_correr_camara(camara, Vector2.ZERO)


## El tween queda en la cámara (no en el NPC, que puede irse mientras tanto).
static func _correr_camara(camara: Camera2D, hasta: Vector2) -> void:
	var antes: Tween = camara.get_meta(META_ENCUADRE) if camara.has_meta(META_ENCUADRE) else null
	if antes != null and antes.is_valid():
		antes.kill()
	var tween: Tween = camara.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camara.set_meta(META_ENCUADRE, tween)
	tween.tween_property(camara, "offset", hasta, SEGUNDOS_ENCUADRE)
	if hasta == Vector2.ZERO:
		tween.tween_callback(camara.remove_meta.bind(META_ENCUADRE))


## Dice su presentación si todavía no lo ha hecho en esta partida. True si la dijo ahora.
func presentarse() -> bool:
	var bandera: StringName = StringName("presentado_" + nombre.to_lower())
	if presentacion.is_empty() or EstadoJuego.bandera(bandera):
		return false
	EstadoJuego.poner_bandera(bandera)
	await Dialogo.decir(presentacion, nombre)
	return true


func _a_posicion(c: Vector2i) -> Vector2:
	return Vector2(c * TAM_CASILLA) + Vector2.ONE * (TAM_CASILLA / 2.0)


func _mostrar_cuadro(columna: int) -> void:
	if sprite != null:
		if sprite.hframes != 3 or sprite.vframes != 4 or (textura_poses != null and sprite.texture == textura_poses):
			_restaurar_hoja_normal()
		sprite.frame = FILA_DIRECCION.get(direccion, 0) * 3 + columna
