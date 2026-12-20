extends PruebaNivel
## Regla de los mapas (desde el Hito 11): todo lo que tenga algo debe ser accesible. En cada mapa de Dino-dots 2
## se recorre desde el punto de inicio todo lo que se puede caminar (sin pasar por obstáculos ni por los NPC, y
## sin cruzar salidas, que cambian de mapa) y se comprueba que se llega a:
##   - cada punto de llegada (al entrar por cualquier puerta no se queda encerrado),
##   - cada salida,
##   - una casilla junto a cada NPC visible y a cada cosa que se mira o se recoge,
##   - cada casilla de hierba alta.
## Así no vuelve a pasar que una punta de carpa, una estructura o un NPC corten el paso.

const CARPETA: String = "res://scenes/niveles/"
const RUTA_PRUEBA: String = "user://prueba_accesos.json"
const VECINAS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const TAM_CASILLA: int = 16
## Por ruta: una prueba lanzada con -s no puede nombrar clases que usan los autoloads.
## Se cargan después de los autoloads (en ejecutar).
var script_nivel_dd2: Script
var script_npc: Script
var script_interactuable: Script


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 1
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	# Los mapas se revisan enteros: con los caminos de los santuarios abiertos (cerrados, la cuerda de la Boca
	# y la niebla del Bosque Hondo tapan a propósito su parte; eso lo prueba prueba_santuarios).
	estado.poner_bandera(&"santuarios_abiertos")
	# Con todo abierto: la cueva de los cristales de Ciudad Ceniza y el puente de Tova se abren al vencer a Lumbre.
	estado.poner_bandera(&"lider_lumbre_vencida")
	script_nivel_dd2 = load("res://scripts/niveles/nivel_dd2.gd")
	script_npc = load("res://scripts/entidades/npc.gd")
	script_interactuable = load("res://scripts/entidades/interactuable.gd")
	for archivo: String in DirAccess.get_files_at(CARPETA):
		if not archivo.ends_with(".tscn"):
			continue
		var escena: PackedScene = load(CARPETA + archivo)
		var prueba: Node = escena.instantiate()
		var es_dd2: bool = _es(prueba, script_nivel_dd2)
		prueba.free()
		if es_dd2:
			await _revisar(CARPETA + archivo)
	_limpiar(RUTA_PRUEBA)


func _revisar(ruta: String) -> void:
	await _cargar_nivel(ruta)
	var nombre: String = ruta.get_file().get_basename()
	var obstaculos: TileMapLayer = nivel.get_node("Obstaculos")
	var area: Rect2i = (nivel.get_node("Suelo") as TileMapLayer).get_used_rect()
	var ocupadas: Dictionary = {}
	var cosas: Array = []   # [nombre, casilla]: se habla o se mira desde una casilla vecina
	for nodo: Node in nivel.get_node("Entidades").get_children():
		if nodo == jugador or not (nodo is Node2D) or not (nodo as CanvasItem).visible:
			continue
		var casilla: Vector2i = _casilla((nodo as Node2D).position)
		if not area.has_point(casilla):
			continue
		if _es(nodo, script_npc):
			ocupadas[casilla] = true
			cosas.append([String(nodo.name), casilla])
		elif _es(nodo, script_interactuable):
			cosas.append([String(nodo.name), casilla])
	var salidas: Dictionary = {}   # casilla -> nombre
	var grupos: Dictionary = {}    # casilla -> destino: una salida ancha basta con alcanzarla por una casilla
	for salida: Node in nivel.get_node("Salidas").get_children():
		var c: Vector2i = _casilla((salida as Node2D).position)
		salidas[c] = String(salida.name)
		grupos[c] = "%s|%s" % [salida.get("destino"), salida.get("punto_destino")]
	var libre: Callable = func(c: Vector2i) -> bool:
		if not area.has_point(c) or ocupadas.has(c):
			return false
		var datos: TileData = obstaculos.get_cell_tile_data(c)
		return datos == null or datos.get_collision_polygons_count(0) == 0
	# Recorrido desde el inicio; las salidas se alcanzan pero no se cruzan.
	var inicio: Vector2i = _casilla((nivel.get_node("Puntos/Inicio") as Node2D).position)
	var alcanzadas: Dictionary = {inicio: true}
	var cola: Array[Vector2i] = [inicio]
	while not cola.is_empty():
		var c: Vector2i = cola.pop_front()
		if salidas.has(c) and c != inicio:
			continue
		for d: Vector2i in VECINAS:
			var v: Vector2i = c + d
			if not alcanzadas.has(v) and libre.call(v):
				alcanzadas[v] = true
				cola.append(v)
	var fallos: Array[String] = []
	for punto: Node in nivel.get_node("Puntos").get_children():
		var c: Vector2i = _casilla((punto as Node2D).position)
		if not alcanzadas.has(c):
			fallos.append("punto %s %s" % [punto.name, c])
	var grupos_alcanzados: Dictionary = {}
	for c: Vector2i in salidas:
		if alcanzadas.has(c):
			grupos_alcanzados[grupos[c]] = true
	for c: Vector2i in salidas:
		if not grupos_alcanzados.has(grupos[c]):
			fallos.append("salida %s %s" % [salidas[c], c])
	for cosa: Array in cosas:
		if not VECINAS.any(func(d: Vector2i) -> bool: return alcanzadas.has(cosa[1] + d)):
			fallos.append("%s %s" % cosa)
	var hierba: TileMapLayer = nivel.get_node_or_null("HierbaAlta")
	if hierba != null:
		for c: Vector2i in hierba.get_used_cells():
			if not alcanzadas.has(c) and not ocupadas.has(c):
				fallos.append("hierba %s" % c)
	comprobar(fallos.is_empty(), "%s: todo es accesible%s" % [nombre, "" if fallos.is_empty() else " — no se llega a: " + ", ".join(fallos)])


static func _casilla(posicion: Vector2) -> Vector2i:
	return Vector2i((posicion / TAM_CASILLA).floor())


static func _es(nodo: Object, base: Script) -> bool:
	var script: Script = nodo.get_script()
	while script != null:
		if script == base:
			return true
		script = script.get_base_script()
	return false
