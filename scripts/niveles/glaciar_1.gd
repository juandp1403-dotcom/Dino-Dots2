extends PasoGlaciar
## Paso del Glaciar 1 · Entrada (mundo.md 8.3): un lago de hielo azul con grietas que dejan pasar la luz.
## El suelo resbala: el jugador patina hasta chocar con una roca o pisar suelo firme (puzle sencillo). Los
## cráneos del hielo (2 Pociones y 2 Redes) solo se alcanzan patinando hasta quedar a su lado.

const CRANEOS: Array = [
	[Vector2i(3, 6), Objetos.POCION, &"craneo_glaciar_1_pocion_a"],
	[Vector2i(10, 12), Objetos.POCION, &"craneo_glaciar_1_pocion_b"],
	[Vector2i(8, 6), Objetos.RED, &"craneo_glaciar_1_red_a"],
	[Vector2i(22, 6), Objetos.RED, &"craneo_glaciar_1_red_b"],
]


func _craneos() -> Array:
	return CRANEOS
