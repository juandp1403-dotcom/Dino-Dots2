extends PruebaNivel
## Hito 32 (Dino-dots 2): Camino alto (historia.md, capítulo 6, escena 3; mundo.md 13, mapa 2). El túnel de arriba
## de Pueblo Espejismo sube al Camino alto, que se entra por abajo a la izquierda. Los dos Guardianes de las gemas
## vigilan el camino; en los parches de cristales salen Ankylomaza, Stygiferro, Glacitaurus y Argelenken. Las gemas
## brillan más cuanto más se sube y, cerca de la cima, se oye el eco del espejismo.

const ESCENA_PUEBLO: String = "res://scenes/niveles/pueblo_espejismo.tscn"
const ESCENA_CAMINO: String = "res://scenes/niveles/camino_alto.tscn"
const RUTA_PRUEBA: String = "user://prueba_camino_alto.json"


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 32
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	estado.equipo[0].nivel = 30
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_lumbre_vencida", "trofeo_brasa_eterna",
			"senales_de_humo_vistas", "vuelta_a_casa", "mapa_espejismo_marcado", "espejismo_alcanzado",
			"rival_espejismo_hecho"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _gemas_y_eco()
	await _guardianes()
	await _vuelta()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("camino_alto", "")).ends_with("Camino alto"), "El Camino alto tiene nombre para Continuar")
	for imagen: String in ["mapas/camino_alto", "personajes/guardian_de_las_gemas", "personajes/guardiana_de_las_gemas",
			"personajes/retratos/guardian_de_las_gemas", "personajes/retratos/guardiana_de_las_gemas"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies: Array = Salvajes.tabla("camino_alto", Vector2i(8, 5)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"ankylomaza" in especies and &"stygiferro" in especies and &"glacitaurus" in especies and &"argelenken" in especies,
		"En los cristales salen Ankylomaza, Stygiferro, Glacitaurus y Argelenken (%s)" % [especies])


## Por el túnel de arriba de Pueblo Espejismo se llega al Camino alto, por el túnel de abajo a la izquierda.
func _llegada() -> void:
	estado.punto_entrada = &"CaminoAlto"
	await _cargar_nivel(ESCENA_PUEBLO)
	nivel.prob_encuentro = 0
	var tunel: Node = nivel.get_node("Salidas/SalidaCamino")
	comprobar(tunel.activa and tunel.destino == ESCENA_CAMINO and tunel.punto_destino == &"Sur",
		"El túnel de arriba del pueblo sube al Camino alto")
	jugador.colocar(Vector2i(21, 4), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_CAMINO and jugador.casilla == Vector2i(3, 16),
		"Se llega al Camino alto por abajo a la izquierda (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	nivel.prob_encuentro = 0
	comprobar(estado.bandera(&"camino_alto_alcanzado"), "Queda apuntado que se llegó al Camino alto")
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_PUEBLO and sur.punto_destino == &"CaminoAlto", "Por abajo se vuelve al pueblo")
	for npc: String in ["Guardian", "Guardiana"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + npc)) != null, "%s tiene retrato de combate" % npc)


## Las gemas brillan más arriba que abajo; al llegar a la última subida se oye el eco una sola vez.
func _gemas_y_eco() -> void:
	var abajo: float = nivel.brillo_gemas()
	jugador.colocar(Vector2i(14, 5), Vector2i.UP)
	comprobar(nivel.brillo_gemas() > abajo + 0.4, "Arriba las gemas brillan más (%.2f → %.2f)" % [abajo, nivel.brillo_gemas()])
	jugador.colocar(Vector2i(13, 6), Vector2i.RIGHT)
	await _fisica(2)
	await _mantener(&"mover_derecha", 10)
	_tecla(&"mover_derecha", false)
	await _fisica(4)
	comprobar(dialogo.activo and _texto().contains("eco"), "Cerca de la cima se oye el eco (%s)" % _texto())
	await _hasta_libre()
	comprobar(estado.bandera(&"eco_del_espejismo_oido"), "El eco se oye una sola vez")


## Los dos guardianes luchan y quedan apuntados.
func _guardianes() -> void:
	for datos: Array in [[Vector2i(14, 15), Vector2i.UP, &"guardian_gemas"], [Vector2i(11, 11), Vector2i.LEFT, &"guardiana_gemas"]]:
		await _hablar_desde(datos[0], datos[1])
		comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence a %s" % datos[2])
		await _hasta_libre()
		comprobar(estado.bandera(datos[2]), "Queda apuntado %s" % datos[2])


## Por el túnel de abajo se vuelve a Pueblo Espejismo, junto al túnel de arriba.
func _vuelta() -> void:
	jugador.colocar(Vector2i(3, 16), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_PUEBLO and jugador.casilla == Vector2i(21, 4),
		"Se vuelve al pueblo junto al túnel (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])


func _texto() -> String:
	return _texto_dialogo().replace("\n", " ")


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
