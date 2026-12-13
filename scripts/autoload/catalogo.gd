extends Node
## Autoload `Catalogo`: carga todas las especies y movimientos de res://data/.

const RUTA_ESPECIES: String = "res://data/especies/"
const RUTA_MOVIMIENTOS: String = "res://data/movimientos/"
const ID_FORCEJEO: StringName = &"forcejeo"
## Las 15 especies de Dino-dots 1. El contenido heredado (niveles, líderes y regalos de la primera
## parte) solo sortea entre ellas hasta que lo reemplacen los niveles nuevos (GDD 15.1, hito 0).
## Ya no se sabe por el número: la Dinorecorder pone cada evolución detrás de su dino.
const IDS_DINO_DOTS_1: Array[StringName] = [&"t_rey", &"trice", &"mozza", &"veloraz", &"carnivex", &"dracobeast",
		&"ictiorey", &"dunkletipus", &"spirokraken", &"parasiphon", &"brontopress", &"estegostrius", &"saberbeast",
		&"mamuthus", &"arctodus"]
## Imagen de cada dino; si hay versión en alta resolución, la carga TexturaHD.
const RUTA_DINOS: String = "res://assets/sprites/dinos/%s.png"

var _especies: Dictionary[StringName, DinoEspecie] = {}
var _movimientos: Dictionary[StringName, Movimiento] = {}


func _ready() -> void:
	cargar()


func cargar() -> void:
	_especies.clear()
	_movimientos.clear()
	for recurso: Resource in _cargar_carpeta(RUTA_MOVIMIENTOS):
		var movimiento: Movimiento = recurso as Movimiento
		if movimiento == null:
			push_error("Catalogo: %s no es un Movimiento" % recurso.resource_path)
			continue
		_movimientos[movimiento.id] = movimiento
	for recurso: Resource in _cargar_carpeta(RUTA_ESPECIES):
		var especie: DinoEspecie = recurso as DinoEspecie
		if especie == null:
			push_error("Catalogo: %s no es una DinoEspecie" % recurso.resource_path)
			continue
		_especies[especie.id] = especie
		var dibujo: Texture2D = textura_dino(especie.id)
		if TexturaHD.escala_de(dibujo) > 1.0:
			especie.sprite_frente = dibujo


## La imagen de un dino: la de alta resolución si la hay; si no, la de siempre.
func textura_dino(id: StringName) -> Texture2D:
	return TexturaHD.cargar(RUTA_DINOS % id)


func obtener_especie(id: StringName) -> DinoEspecie:
	if not _especies.has(id):
		push_error("Catalogo: especie desconocida '%s'" % id)
		return null
	return _especies[id]


func obtener_movimiento(id: StringName) -> Movimiento:
	if not _movimientos.has(id):
		push_error("Catalogo: movimiento desconocido '%s'" % id)
		return null
	return _movimientos[id]


func existe_especie(id: StringName) -> bool:
	return _especies.has(id)


func existe_movimiento(id: StringName) -> bool:
	return _movimientos.has(id)


func ids_especies() -> Array[StringName]:
	var ids: Array[StringName] = _especies.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return ids


func ids_movimientos() -> Array[StringName]:
	var ids: Array[StringName] = _movimientos.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return ids


## Las especies cuyo tipo principal es `tipo`.
func especies_de_tipo(tipo: String, solo_dino_dots_1: bool = false) -> Array[DinoEspecie]:
	var lista: Array[DinoEspecie] = []
	for id: StringName in ids_especies():
		if _especies[id].tipo == tipo and (not solo_dino_dots_1 or es_de_dino_dots_1(_especies[id])):
			lista.append(_especies[id])
	return lista


static func es_de_dino_dots_1(especie: DinoEspecie) -> bool:
	return especie.id in IDS_DINO_DOTS_1


func movimiento_forcejeo() -> Movimiento:
	return obtener_movimiento(ID_FORCEJEO)


## La especie que evoluciona en `especie` (null si es la primera forma).
func preevolucion(especie: DinoEspecie) -> DinoEspecie:
	for otra: DinoEspecie in _especies.values():
		if otra.evoluciona_a == especie.id:
			return otra
	return null


## Los ataques que sabe un dino de `especie` creado a `nivel` (aprendizaje.md): los 4 últimos que
## le tocan, contando los de su forma anterior. Al nivel 5 son los dos primeros. Los legendarios
## (y una especie sin aprendizaje) traen sus 4 ataques.
func ataques_por_nivel(especie: DinoEspecie, nivel: int) -> Array[Movimiento]:
	var lista: Array[Movimiento] = []
	if especie.es_legendario or especie.aprendizaje.is_empty():
		lista.assign(especie.movimientos)
		return lista
	var formas: Array[DinoEspecie] = [especie]
	var anterior: DinoEspecie = preevolucion(especie)
	while anterior != null and not formas.has(anterior):
		formas.push_front(anterior)
		anterior = preevolucion(anterior)
	for forma: DinoEspecie in formas:
		for entrada: Dictionary in forma.aprendizaje:
			var mov: Movimiento = obtener_movimiento(StringName(entrada["movimiento"])) if existe_movimiento(StringName(entrada["movimiento"])) else null
			if mov == null or int(entrada["nivel"]) > nivel:
				continue
			lista.erase(mov)
			lista.append(mov)
	if lista.is_empty():
		lista.assign(especie.movimientos)
	return lista.slice(maxi(0, lista.size() - DinoInstancia.MAX_ATAQUES))


## Carga los .tres de una carpeta. ResourceLoader.list_directory también
## funciona en el juego exportado (donde los .tres se reasignan a binario).
func _cargar_carpeta(ruta: String) -> Array[Resource]:
	var recursos: Array[Resource] = []
	var archivos: PackedStringArray = ResourceLoader.list_directory(ruta)
	archivos.sort()
	for archivo: String in archivos:
		if not archivo.ends_with(".tres") and not archivo.ends_with(".res"):
			continue
		var recurso: Resource = load(ruta + archivo)
		if recurso != null:
			recursos.append(recurso)
	return recursos
