class_name NivelBosque
extends NivelDD2
## Base de los mapas del bosque (mundo.md 9; historia.md, capítulo 2): la música y el fondo de combate del
## bosque, polen dorado y hojas que caen con el viento entre los árboles gigantes.

const ESCENA_TIENDA: PackedScene = preload("res://scenes/ui/tienda.tscn")
const OPCIONES_RUFINA: PackedStringArray = ["CURAR", "CORRAL", "SALIR"]
const OPCIONES_HARRY: PackedStringArray = ["COMPRAR", "SALIR"]

var atmosfera: AtmosferaNivel


func _ready() -> void:
	super()
	atmosfera = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(_bioma(), Rect2(Vector2.ZERO, Vector2(480, 320)))


## El bioma de la atmósfera (la ladera del Risco cambia las hojas por polvo y plumas al viento).
func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.BOSQUE


func _zona() -> String:
	return "bosque"


func _escenario_combate() -> String:
	return "bosque"


# ------------------------------------------------------------------ RUFINA Y HARRY (aldea y Refugio)

## Rufina cura (la primera vez, sin preguntar), abre el corral o se despide. `cura`: lo que dice antes y después.
func atender_rufina(rufina: Npc, pregunta: String, cura: Array[String], adios: String, punto: StringName) -> void:
	var nueva: bool = await rufina.presentarse()
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_RUFINA_CONOCIDA)
	if nueva:
		await _curar(rufina, cura, punto)
	while true:
		var eleccion: int = await rufina.preguntar(pregunta, OPCIONES_RUFINA)
		match eleccion:
			0:
				await _curar(rufina, cura, punto)
			1:
				var corral: PantallaCorral = PantallaCorral.new()
				add_child(corral)
				await corral.abrir()
				corral.queue_free()
			_:
				await rufina.decir(adios)
				return


func _curar(rufina: Npc, cura: Array[String], punto: StringName) -> void:
	await rufina.decir(cura[0])
	var curacion: Curacion = Curacion.new()
	add_child(curacion)
	await curacion.curar()
	curacion.queue_free()
	apuntar_curacion(punto)
	await rufina.decir(cura[1])


func atender_harry(harry: Npc, pregunta: String, adios: String, articulos: Array[Dictionary]) -> void:
	await harry.presentarse()
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_HARRY_CONOCIDO)
	if await harry.preguntar(pregunta, OPCIONES_HARRY) == 0:
		var tienda: Tienda = ESCENA_TIENDA.instantiate()
		tienda.vendedor = harry.nombre
		add_child(tienda)
		var lista: Array[Dictionary] = articulos.duplicate()
		# Postgame: la Red de hierro, que ya no falla, en todas las tiendas de Harry.
		if EstadoJuego.traje_espejismo():
			lista = lista.filter(func(a: Dictionary) -> bool: return a["id"] != Objetos.RED_METALICA)
			lista.append({"id": Objetos.RED_METALICA, "precio": Balance.PRECIO_RED_METALICA_POSTGAME})
		await tienda.abrir(lista)
		tienda.queue_free()
	await harry.decir(adios)
