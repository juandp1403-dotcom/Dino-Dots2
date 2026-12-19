extends SceneTree
## Herramienta: el Mapa de la madre (PantallaMapa). Captura el mapa en Aldea Tres Ríos (cursor en el pueblo, la
## meta y la flecha del jugador), el cursor abajo (la caja sube) y el modo volar.
## Uso: godot --path . -s res://tests/herramientas/captura_mapa.gd -- <carpeta>

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("mujer", "", rng)
	for bandera: String in ["lena_tribu_recibida", "lider_nevra_vencida", "rival_glaciar_hecho", "banda_bellota_vencida",
			"lider_olmo_vencido", "semilla_juntos", "lider_aira_vencida", "semilla_plantada", "rival_puerto_hecho",
			"estruendo_se_fue", "mapa_de_madre"]:
		estado.poner_bandera(StringName(bandera))
	for escena: String in ["velecium", "deshielo", "barranco", "colmillo_blanco", "glaciar_1", "raiz_afueras", "aldea_raiz",
			"gran_arbol_copa", "risco_sendero", "refugio_risco", "risco_cima", "bosque_hondo_1", "puerto_junco", "aldea_tres_rios"]:
		estado.visitar_lugar("res://scenes/niveles/%s.tscn" % escena)
	estado.escena_actual = "res://scenes/niveles/aldea_tres_rios.tscn"
	var capa: CanvasLayer = CanvasLayer.new()
	root.add_child(capa)
	var mapa: Control = load("res://scripts/ui/pantalla_mapa.gd").new()
	capa.add_child(mapa)
	mapa.abrir()
	await _cuadros(40)
	await _captura("01_tres_rios")
	for i: int in 3:
		mapa.mover(Vector2.DOWN)
	await _cuadros(20)
	await _captura("02_abajo")
	mapa.mover(Vector2.UP)
	mapa.mover(Vector2.UP)
	mapa.mover(Vector2.UP)
	mapa.mover(Vector2.UP)
	await _cuadros(20)
	await _captura("03_arriba")
	quit()


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame
