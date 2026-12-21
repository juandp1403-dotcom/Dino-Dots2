extends PruebaNivel
## Hito 33 (Dino-dots 2): Cima de las gemas (historia.md, capítulo 6, escenas 3-4; mundo.md 13, mapa 3). Del Camino
## alto se sale a la cima por la boca de la cueva. Al mirar la piedra roja, los premios salen de la mochila, se forma
## el espejismo de Sekita y reta al combate final (6 dinos a nivel 30, el primero fuerte contra el inicial del
## jugador). Si se pierde, los premios vuelven y Sekita espera; si se gana, los premios quedan al pie de la piedra.

const ESCENA_CAMINO: String = "res://scenes/niveles/camino_alto.tscn"
const ESCENA_CIMA: String = "res://scenes/niveles/cima_de_las_gemas.tscn"
const RUTA_PRUEBA: String = "user://prueba_cima.json"


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 33
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	estado.equipo[0].nivel = 30
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_lumbre_vencida", "trofeo_brasa_eterna",
			"senales_de_humo_vistas", "vuelta_a_casa", "mapa_espejismo_marcado", "espejismo_alcanzado",
			"rival_espejismo_hecho", "camino_alto_alcanzado", "guardian_gemas", "guardiana_gemas", "eco_del_espejismo_oido",
			"final_visto"]:
		estado.poner_bandera(StringName(bandera))
	for premio: StringName in load("res://scripts/niveles/cima_de_las_gemas.gd").PREMIOS:
		estado.agregar_objeto(premio)
	_datos()
	await _llegada()
	await _pierde()
	await _gana()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("cima_de_las_gemas", "")).ends_with("Cima de las gemas"),
		"La cima tiene nombre para Continuar")
	for imagen: String in ["mapas/cima_de_las_gemas", "ui/combate_cima", "personajes/sekita", "personajes/retratos/sekita"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)


## Por la salida de arriba del Camino alto se llega a la cima, por la boca de la cueva.
func _llegada() -> void:
	estado.punto_entrada = &"Norte"
	await _cargar_nivel(ESCENA_CAMINO)
	nivel.prob_encuentro = 0
	var cima: Node = nivel.get_node("Salidas/SalidaCima")
	comprobar(cima.activa and cima.destino == ESCENA_CIMA and cima.punto_destino == &"Sur", "El Camino alto sale a la cima")
	jugador.colocar(Vector2i(14, 3), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_CIMA and jugador.casilla == Vector2i(14, 17),
		"Se llega a la cima por la boca de la cueva (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"cima_gemas_alcanzada"), "Queda apuntado que se llegó a la cima")
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_CAMINO and sur.punto_destino == &"Norte", "Por la cueva se baja al Camino alto")
	var equipo: Array = nivel.equipo_sekita()
	comprobar(equipo.size() == 6 and equipo[0] == &"t_doom" and equipo[5] == &"tundruthus",
		"Sekita abre con T-Doom contra Trice y cierra con Tundruthus (%s)" % [equipo])
	comprobar(not nivel.sekita.visible, "Antes de mirar la piedra, Sekita no está")


## Perder: Sekita se ríe, los premios vuelven a la mochila y el equipo se cura.
func _pierde() -> void:
	_fuerza(false)
	await _hablar_desde(nivel.CASILLA_ANTE_RUBI, Vector2i.UP)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.DERROTA], "Sekita gana la primera vez")
	await _hasta_libre()
	comprobar(estado.bandera(&"espejismo_de_sekita_visto") and estado.bandera(&"sekita_te_vencio")
		and not estado.bandera(&"sekita_vencido"), "Queda apuntado que Sekita ganó y que sigue esperando")
	comprobar(estado.cantidad_objeto(Objetos.BRASA_ETERNA) == 1 and nivel._premios.is_empty(), "Los premios vuelven a la mochila")
	comprobar(estado.equipo.all(func(d: RefCounted) -> bool: return d.ps_actual == d.ps_max()), "El equipo se cura")
	comprobar(nivel.sekita.visible, "Sekita se queda esperando junto a la piedra")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_CIMA)
	comprobar(nivel.has_node("HumoTova/Humo") and nivel.has_node("HumoTova/Brasas"), "Tova respira al fondo")
	await _fisica(4)
	comprobar(nivel.sekita.visible, "Al volver a la cima, Sekita sigue allí, donde estaba")


## Ganar: Sekita se desvanece y los ocho premios quedan al pie de la piedra.
func _gana() -> void:
	nivel.resultados_entrenadores.clear()
	_fuerza(true)
	await _hablar_desde(nivel.CASILLA_ANTE_RUBI, Vector2i.UP)
	comprobar(await _jugar_combate(&"resultados_entrenadores", true) == [MotorCombate.Resultado.VICTORIA], "Se vence a Sekita")
	for i: int in 12000:
		if current_scene != null and current_scene.scene_file_path.ends_with("vuelo_a_casa.tscn"):
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	comprobar(estado.bandera(&"sekita_vencido"), "Queda apuntado que se venció a Sekita")
	comprobar(estado.cantidad_objeto(Objetos.BRASA_ETERNA) == 0, "Los premios dejan la mochila")
	comprobar(load("res://scripts/cinematicas/pantalla_final.gd").pendiente == &"ganar", "Empieza el final de ganar: el vuelo a casa")
	load("res://scripts/cinematicas/pantalla_final.gd").pendiente = &""
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_CIMA)
	comprobar(not nivel.sekita.visible and nivel._premios.size() == 8, "Vencido Sekita, en la cima ya no hay nadie: solo los premios al pie")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_CIMA)
	comprobar(nivel._premios.size() == 8, "Al volver, los premios siguen al pie de la piedra")


func _hasta_libre() -> void:
	for i: int in 9000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)


func _hablar_desde(casilla: Vector2i, direccion: Vector2i) -> void:
	jugador.colocar(casilla, direccion)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(6)
