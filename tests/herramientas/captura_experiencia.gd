extends SceneTree
## Herramienta: un combate corto en el que el dino del jugador gana experiencia y sube de nivel.
## Pulsa aceptar cada poco y guarda una captura cada CADA cuadros (GDD 6.1 y 10).
## Uso: godot --audio-driver Dummy --path . -s res://tests/herramientas/captura_experiencia.gd -- <carpeta_salida>

const CUADROS: int = 1300
const CADA: int = 20
const PULSAR_CADA: int = 45


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	estado.nueva_partida("hombre", "", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.agregar_dino(&"mozza")
	var t_rey: DinoInstancia = estado.dino_principal()
	t_rey.ganar_experiencia(60)
	for stat: String in DinoEspecie.STATS:
		t_rey.stats[stat] = 200
	t_rey.curar_todo()
	t_rey.ps_actual -= 20
	var rival: DinoInstancia = estado.crear_dino(&"trice", 20)
	rival.ps_actual = 1
	var pantalla: Node = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	pantalla.combatir(estado.equipo, [rival] as Array[DinoInstancia], {"modo_ia": "suave", "nombre_entrenador": "Chispa"}, rng)
	for cuadro: int in CUADROS:
		await process_frame
		if cuadro % PULSAR_CADA == 0:
			_tecla("aceptar", true)
			await process_frame
			_tecla("aceptar", false)
		if cuadro % CADA == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%04d.png" % [carpeta, cuadro])
	quit()


func _tecla(accion: String, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
