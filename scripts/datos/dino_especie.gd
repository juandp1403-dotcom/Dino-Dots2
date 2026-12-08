class_name DinoEspecie
extends Resource
## Datos fijos de una especie (GDD 8.2-8.4). Los valores viven en res://data/especies/*.tres.
## Las estadísticas concretas NO están aquí: se generan por partida (generador_stats.gd).

const STATS: Array[String] = ["ps", "atq", "def", "atqe", "defe", "vel"]
const NOMBRES_STATS: Dictionary[String, String] = {
	"ps": "PS", "atq": "Atq", "def": "Def", "atqe": "AtqE", "defe": "DefE", "vel": "Vel",
}
const CATEGORIA_ALTA: String = "alta"
const CATEGORIA_NORMAL: String = "normal"
const CATEGORIA_BAJA: String = "baja"
const MOVIMIENTOS_POR_ESPECIE: int = 4

@export var id: StringName
## Su id en la base de datos (despliegue/base_de_datos.sql). No cambiarlo: las partidas guardadas lo usan.
@export var numero: int = 0
@export var nombre: String
## Tipo principal (tipos.md). Ningún dino es de tipo Normal.
@export_enum("Fuego", "Agua", "Planta", "Tierra", "Hielo", "Eléctrico", "Volador", "Lucha", "Hierro", "Dragón") var tipo: String = ""
## Segundo tipo de los tipos combinados (Dino-dots 2). Vacío = un solo tipo.
@export var tipo_secundario: String = ""
@export var total_stats: int = 0
## Categoría de cada estadística: {"ps":"normal", "atq":"alta", ...}
@export var perfil: Dictionary[String, String] = {}
@export var movimientos: Array[Movimiento] = []
@export var es_inicial: bool = false
## Los 4 legendarios: salen a nivel 30 con sus 4 ataques y no aprenden más (aprendizaje.md).
@export var es_legendario: bool = false
## Color usado por el arte provisional (cajas de color) hasta el Hito 10.
@export var color_principal: Color = Color.GRAY
@export var sprite_frente: Texture2D
@export var sprite_espalda: Texture2D
## Evolución (Dino-dots 2, GDD 6.2): la especie siguiente y el nivel al que evoluciona.
## Vacío / 0 = no evoluciona.
@export var evoluciona_a: StringName = &""
@export var nivel_evolucion: int = 0
## Ataques que aprende al subir de nivel (aprendizaje.md), en orden: [{"nivel": 5, "movimiento": &"aranazo"}, ...].
## Una evolución solo lista los de su forma: los de la anterior ya los trae.
@export var aprendizaje: Array[Dictionary] = []


## Sus tipos: uno o dos.
func tipos() -> Array[String]:
	var lista: Array[String] = [tipo]
	if not tipo_secundario.is_empty():
		lista.append(tipo_secundario)
	return lista


func tiene_tipo(un_tipo: String) -> bool:
	return un_tipo in tipos()


## "Fuego" o "Fuego/Hierro".
func texto_tipos() -> String:
	return "/".join(tipos())


func evoluciona() -> bool:
	return evoluciona_a != &"" and nivel_evolucion > 0


## Estadísticas de una categoría ("alta", "normal" o "baja"), en el orden de STATS.
func stats_de_categoria(categoria: String) -> Array[String]:
	var lista: Array[String] = []
	for stat: String in STATS:
		if perfil.get(stat, "") == categoria:
			lista.append(stat)
	return lista
