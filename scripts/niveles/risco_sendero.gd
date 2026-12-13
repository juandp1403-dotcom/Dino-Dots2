extends NivelLadera
## Sendero del Risco (mundo.md 9, mapa 2; historia.md, escena 4): la subida por la ladera desde Aldea Raíz,
## entre rocas rojizas, escalones de piedra y helechos. Dos parches de helechos junto al sendero (salvajes de 11
## a 13) y uno escondido detrás de las rocas grandes de arriba a la derecha, donde sale Mamuthus. Dos
## entrenadores de paso: el pastor de cabras abajo, en el camino, y la vigía junto al parche escondido.

## Entrenadores (mundo.md 9): [bandera, equipo, textos].
const PASTOR: Array = [&"entrenador_risco_pastor", [[&"minmetal", 12], [&"brontopress", 12]], {
	"reto": "Se me han escapado las cabras otra vez. ¿Las has espantado tú? ¡Pues lucha!",
	"ultimo": "¡Brontopress, embiste como una cabra!",
	"vencido": "Ni mis cabras saltan tan rápido.",
	"despues": "Arriba, las Terrazas lo han llenado todo de coles. Hasta los nidos.",
	"gana": "Hay que tener pies de cabra para subir aquí.",
}]
const VIGIA: Array = [&"entrenador_risco_vigia", [[&"pterocatcher", 12]], {
	"reto": "¡Alto! Desde aquí lo veo todo. Y a ti te he visto llegar.",
	"vencido": "Vuelas bajo… pero vuelas.",
	"despues": "Esa montaña… nadie ha subido a la cima. Bueno, nadie que haya bajado.",
	"gana": "Desde aquí arriba todo se ve pequeño. Tú también.",
}]

@onready var pastor: Npc = $Entidades/Pastor
@onready var vigia: Npc = $Entidades/Vigia


func _ready() -> void:
	super()
	for datos: Array in [[pastor, PASTOR], [vigia, VIGIA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
		vigilar(npc, entrenador[0])
