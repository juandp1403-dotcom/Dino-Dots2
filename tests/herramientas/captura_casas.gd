extends SceneTree
## Herramienta: techos y casas abiertas (Hito 11). Captura al jugador pasando por detrás de las puntas de las
## carpas (Refugio y Aldea), la repisa de Aira con el guerrero a un lado y el interior de cada casa abierta.
## Uso: godot --path . -s res://tests/herramientas/captura_casas.gd -- <carpeta>

const NIVELES: String = "res://scenes/niveles/"
## [escena, casilla, mirada, nombre de la captura].
const TOMAS: Array = [
	["refugio_risco", Vector2i(5, 10), Vector2i.RIGHT, "01_refugio_tras_carpa_rufina"],
	["refugio_risco", Vector2i(11, 9), Vector2i.RIGHT, "02_refugio_tras_carpa_harry"],
	["aldea_raiz", Vector2i(5, 11), Vector2i.RIGHT, "03_aldea_tras_carpa_rufina"],
	["aldea_raiz", Vector2i(25, 11), Vector2i.LEFT, "04_aldea_tras_carpa_harry"],
	["risco_cima", Vector2i(15, 8), Vector2i.RIGHT, "05_cima_guerrero"],
	["aldea_carpa_rufina", Vector2i(7, 6), Vector2i.UP, "10_aldea_carpa_rufina"],
	["aldea_carpa_harry", Vector2i(7, 6), Vector2i.UP, "11_aldea_carpa_harry"],
	["refugio_carpa_rufina", Vector2i(9, 6), Vector2i.UP, "12_refugio_carpa_rufina"],
	["refugio_carpa_harry", Vector2i(7, 6), Vector2i.UP, "13_refugio_carpa_harry"],
	["refugio_cueva_1", Vector2i(9, 6), Vector2i.UP, "14_refugio_cueva_1"],
	["refugio_cueva_2", Vector2i(8, 6), Vector2i.UP, "15_refugio_cueva_2"],
	["refugio_cueva_3", Vector2i(9, 6), Vector2i.UP, "16_refugio_cueva_3"],
]

var carpeta: String
var nivel: Node
var jugador: Node


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	estado.nueva_partida("mujer", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "entrenador_risco_pastor"]:
		estado.poner_bandera(StringName(bandera))
	for toma: Array in TOMAS:
		change_scene_to_file(NIVELES + toma[0] + ".tscn")
		await _cuadros(40)
		nivel = current_scene
		nivel.prob_encuentro = 0
		jugador = nivel.get_node("Entidades/Jugador")
		jugador.colocar(toma[1], toma[2])
		await _cuadros(50)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, toma[3]])
	quit()


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
