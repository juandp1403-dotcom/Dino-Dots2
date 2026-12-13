extends NivelBosque
## Afueras de Aldea Raíz (mundo.md 9, mapa 1; historia.md, escena 1): la nieve se acaba de golpe y empieza
## el bosque. Helechos altos a los dos lados del camino (salvajes de 9 a 11) y 2 entrenadores de paso.

## Entrenadores (mundo.md 9): [bandera, equipo, textos].
const RECOLECTORA: Array = [&"entrenador_raiz_recolectora", [[&"parasiphon", 9]], {
	"reto": "¡Eh! Estos helechos son míos. Bueno, de todos… ¡pero hoy, míos!",
	"vencido": "Tus dinos pisan fuerte. Se nota que vienen de la nieve.",
	"despues": "En los helechos sale Veloraz. Corre como el fuego… y quema como el fuego.",
	"gana": "Vuelve cuando quieras. Sin prisa.",
}]
const CAZADOR: Array = [&"entrenador_raiz_cazador", [[&"veloraz", 9], [&"saberbeast", 10]], {
	"reto": "Vengo siguiendo a un Veloraz desde la tundra. ¿No lo viste? Pues lucha.",
	"ultimo": "¡SaberBeast, a por ellos!",
	"vencido": "Eres más rápido que un Veloraz.",
	"despues": "En la aldea de arriba nadie corre. Ni para cazar.",
	"gana": "La caza es paciencia. Y tú tienes poca.",
}]

@onready var recolectora: Npc = $Entidades/Recolectora
@onready var cazador: Npc = $Entidades/Cazador


func _ready() -> void:
	super()
	for datos: Array in [[recolectora, RECOLECTORA], [cazador, CAZADOR]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
		vigilar(npc, entrenador[0])
