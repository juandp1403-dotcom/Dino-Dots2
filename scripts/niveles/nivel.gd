class_name Nivel
extends Node2D
## Base de los niveles del mapa. Estructura esperada de la escena:
##   Fondo (Sprite2D)            el nivel pintado (tests/herramientas/pintar_mapas.py)
##   Suelo (TileMapLayer)        pasto, camino y agua; oculta, solo colisiones
##   Obstaculos (TileMapLayer)   árboles, rocas, huesos… (capa 1, Muros); oculta, solo colisiones
##   Entidades (Node2D, y_sort)  Jugador y objetos/NPC
##   Puntos (Node2D)             Marker2D de aparición (meta "direccion": Vector2i)
## Coloca al jugador, ajusta la cámara y atiende interacciones, salidas y el menú de pausa.

const ESCENA_MENU_PAUSA: PackedScene = preload("res://scenes/ui/menu_pausa.tscn")
const ESCENA_COMBATE: PackedScene = preload("res://scenes/combate/pantalla_combate.tscn")
const PUNTO_INICIO: StringName = &"Inicio"
const TEXTO_PROXIMAMENTE: String = "Próximamente…"

var menu_abierto: bool = false
var _primer_plano: Node2D

@onready var suelo: TileMapLayer = $Suelo
@onready var jugador: Jugador = $Entidades/Jugador
@onready var puntos: Node2D = $Puntos


func _ready() -> void:
	if _zona().is_empty():
		Sonido.escena(scene_file_path.get_file().get_basename())
	else:
		Sonido.zona(_zona())
	var punto: StringName = EstadoJuego.punto_entrada
	EstadoJuego.punto_entrada = &""
	if punto == &"" and EstadoJuego.escena_actual == scene_file_path and not _bloqueada(EstadoJuego.posicion_jugador):
		jugador.colocar(EstadoJuego.posicion_jugador, EstadoJuego.direccion_jugador)
	else:
		var marcador: Marker2D = puntos.get_node_or_null(String(punto)) as Marker2D
		if marcador == null:
			marcador = puntos.get_node(String(PUNTO_INICIO)) as Marker2D
		jugador.colocar(Jugador.a_casilla(marcador.position), marcador.get_meta(&"direccion", Vector2i.UP))
	EstadoJuego.escena_actual = scene_file_path
	EstadoJuego.visitar_lugar(scene_file_path)
	_guardar_posicion()

	var rect: Rect2i = suelo.get_used_rect()
	jugador.limites = rect
	jugador.ajustar_camara(Rect2i(rect.position * Jugador.TAM_CASILLA, rect.size * Jugador.TAM_CASILLA))
	jugador.paso_terminado.connect(_al_terminar_paso)
	jugador.interaccion_pedida.connect(_al_pedir_interaccion)
	jugador.salida_pisada.connect(_al_pisar_salida)
	jugador.menu_pedido.connect(abrir_menu_pausa)
	_primer_plano = get_node_or_null("PrimerPlano") as Node2D
	if _primer_plano != null:
		_primer_plano.z_index = maxi(_primer_plano.z_index, 6)
	_asegurar_coherencia_entidades()


func _process(delta: float) -> void:
	if _primer_plano == null or jugador == null:
		return
	var alfa_objetivo: float = 0.45 if _jugador_bajo_primer_plano() else 1.0
	_primer_plano.modulate.a = move_toward(_primer_plano.modulate.a, alfa_objetivo, delta * 4.0)


func _jugador_bajo_primer_plano() -> bool:
	if _primer_plano is TileMapLayer:
		var capa: TileMapLayer = _primer_plano as TileMapLayer
		return capa.get_cell_source_id(jugador.casilla) != -1
	var pos_jugador: Vector2 = jugador.global_position
	for hijo: Node in _primer_plano.get_children():
		if hijo is Sprite2D and not String(hijo.name).begins_with("Valla"):
			var spr: Sprite2D = hijo as Sprite2D
			if spr.texture != null and spr.get_rect().has_point(spr.to_local(pos_jugador)):
				return true
	return false


func _asegurar_coherencia_entidades() -> void:
	var entidades: Node2D = get_node_or_null("Entidades") as Node2D
	if entidades == null:
		return
	entidades.y_sort_enabled = true
	for hijo: Node in entidades.get_children():
		if not (hijo is Node2D):
			continue
		var nodo: Node2D = hijo as Node2D
		nodo.position = nodo.position.round()
		var spr: Sprite2D = nodo.get_node_or_null("Sprite") as Sprite2D
		if spr != null:
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if not (nodo is Jugador) and not (nodo is Npc) and spr != null:
			BurbujaEmote.crear_sombra(nodo)


## Zona de Dino-dots 2 del nivel (Sonido.ZONAS): su música sigue sonando al pasar de un mapa a otro
## de la misma zona. Vacío = los sonidos de su escena (niveles de Dino-dots 1).
func _zona() -> String:
	return ""


## Una partida guardada antes de un cambio del mapa puede quedar sobre un obstáculo nuevo.
func _bloqueada(casilla: Vector2i) -> bool:
	var datos: TileData = ($Obstaculos as TileMapLayer).get_cell_tile_data(casilla)
	return datos != null and datos.get_collision_polygons_count(0) > 0


func _guardar_posicion() -> void:
	EstadoJuego.posicion_jugador = jugador.casilla
	EstadoJuego.direccion_jugador = jugador.direccion


func _al_terminar_paso(_casilla: Vector2i) -> void:
	_guardar_posicion()


func _al_pedir_interaccion(objeto: Node) -> void:
	jugador.bloqueado = true
	_guardar_posicion()
	await objeto.interactuar(jugador)
	jugador.bloqueado = false


func _al_pisar_salida(salida: Node) -> void:
	jugador.bloqueado = true
	if not salida.activa:
		if not salida.mensaje_bloqueada.is_empty():
			await Dialogo.decir(salida.mensaje_bloqueada)
		await jugador.paso_forzado(-jugador.direccion)
		jugador.bloqueado = false
		return
	if salida.destino.is_empty():
		await Dialogo.decir(TEXTO_PROXIMAMENTE)
		jugador.bloqueado = false
		return
	EstadoJuego.punto_entrada = salida.punto_destino
	Sonido.efecto(&"paso")
	await Transicion.cambiar_escena(salida.destino)


## Muestra el combate y devuelve su resultado. Si el jugador pierde, la pantalla se queda en
## negro: el nivel decide qué mostrar después. (Huir o atrapar a un salvaje vuelven al mapa.)
func _combatir(rivales: Array[DinoInstancia], opciones: Dictionary) -> int:
	var pantalla: PantallaCombate = ESCENA_COMBATE.instantiate()
	add_child(pantalla)
	var resultado: int = await pantalla.combatir(EstadoJuego.equipo, rivales, opciones)
	if resultado == MotorCombate.Resultado.DERROTA:
		await Transicion.a_negro(0.0)
	pantalla.queue_free()
	return resultado


func _caminar(npc: Npc, direccion: Vector2i, casillas: int) -> void:
	for i: int in casillas:
		await npc.caminar(direccion)


## Ejecuta múltiples acciones o corrutinas en paralelo y espera a que todas terminen.
func en_paralelo(callables: Array[Callable]) -> void:
	if callables.is_empty():
		return
	var estado: Dictionary = {"pendientes": callables.size()}
	for c: Callable in callables:
		_ejecutar_paralelo(c, estado)
	while estado["pendientes"] > 0:
		await get_tree().process_frame


func _ejecutar_paralelo(c: Callable, estado: Dictionary) -> void:
	await c.call()
	estado["pendientes"] -= 1


func abrir_menu_pausa() -> void:
	if menu_abierto:
		return
	menu_abierto = true
	jugador.bloqueado = true
	_guardar_posicion()
	Sonido.efecto(&"menu")
	var menu: MenuPausa = ESCENA_MENU_PAUSA.instantiate()
	add_child(menu)
	await menu.abrir()
	var destino_vuelo: StringName = menu.destino_vuelo if is_instance_valid(menu) else &""
	if is_instance_valid(menu):
		menu.queue_free()
	menu_abierto = false
	if destino_vuelo != &"" and has_method(&"volar_a"):
		await call(&"volar_a", destino_vuelo)
		return
	jugador.bloqueado = false
