extends PruebaNivel
## Hito 15 (Dino-dots 2): Río Grande (historia.md, capítulo 3, escena 4; mundo.md 10, mapa 3) y montar un dino
## acuático (mundo.md 7). A pie no se entra al agua; con la habilidad de Caudal y un dino de Agua, `aceptar`
## frente al agua pregunta si montar y salta con él; al pisar tierra se baja. De Aldea Tres Ríos se baja por el
## río (la red de los Estruendo lo cierra hasta que se van). En el agua profunda salen dinos de agua; en las
## balsas y las islas, 4 entrenadores; la pirámide del Gran Lago está cerrada por sus guardianes.

const ESCENA_ALDEA: String = "res://scenes/niveles/aldea_tres_rios.tscn"
const ESCENA_RIO: String = "res://scenes/niveles/rio_grande.tscn"
const RUTA_PRUEBA: String = "user://prueba_rio_grande.json"
## En Tres Ríos: la balsa de abajo a la izquierda, mirando al agua del río.
const ORILLA_ALDEA: Vector2i = Vector2i(11, 16)
const REMERA: Vector2i = Vector2i(12, 4)
const PESCADOR: Vector2i = Vector2i(21, 7)
const CHAMAN: Vector2i = Vector2i(17, 12)
const REMERA_2: Vector2i = Vector2i(24, 13)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 15
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "trofeo_hoja_roble", "banda_terron_vencido",
			"semilla_juntos", "lider_aira_vencida", "trofeo_pluma_viento", "semilla_plantada", "rival_puerto_hecho"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _montar_en_la_aldea()
	await _rio()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("rio_grande", "")).begins_with("Ríos · "), "rio_grande tiene nombre para Continuar")
	for imagen: String in ["mapas/rio_grande", "personajes/chaman_de_la_tormenta", "personajes/retratos/chaman_de_la_tormenta",
			"personajes/remera", "personajes/retratos/remera"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var juncos: Array = Salvajes.tabla("rio_grande", Vector2i(16, 10)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(juncos == [&"manglespino", &"diploquake", &"stygiferro"], "En los juncos: Manglespino, Diploquake y Stygiferro (%s)" % [juncos])
	var agua: Array = Salvajes.tabla("rio_grande_agua", Vector2i(5, 11)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(agua == [&"ictiorey", &"dunkletipus", &"spirokraken", &"shastatitan"], "En el agua profunda: Ictiorey, Dunkletipus, Spirokraken y Shastatitan (%s)" % [agua])
	for tabla: String in ["rio_grande", "rio_grande_agua"]:
		for entrada: Dictionary in Salvajes.tabla(tabla, Vector2i.ZERO):
			comprobar(autoload("Catalogo").obtener_especie(entrada["especie"]) != null and entrada["min"] >= 17 and entrada["max"] <= 20,
				"%s: %s existe y sale entre 17 y 20" % [tabla, entrada["especie"]])


## La red cierra el río; ya sin los Estruendo, sin la habilidad o sin un dino de Agua no se monta.
func _montar_en_la_aldea() -> void:
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_RIO and sur.punto_destino == &"Norte", "Por el río de abajo se baja al Río Grande")
	comprobar(nivel.en_agua(Vector2i(12, 16)) and not nivel.en_agua(ORILLA_ALDEA) and not nivel.en_agua(Vector2i(20, 16)), "Entre las balsas hay agua; la balsa y la orilla son tierra")
	comprobar(not jugador.casilla_libre(Vector2i(14, 17)), "Mientras sigan los Estruendo, su red cierra el río")
	await _pedir_montar()
	comprobar(_texto_dialogo() == nivel.TEXTO_AGUA, "Sin la habilidad de Caudal, el agua solo se mira (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(not jugador.montado and jugador.casilla == ORILLA_ALDEA, "…y a pie no se entra")
	await _caminar(Vector2i.RIGHT)
	comprobar(jugador.casilla == ORILLA_ALDEA, "Caminando hacia el agua, choca con la orilla")
	for bandera: String in ["entrenador_estruendo_platillo", "entrenador_estruendo_cascabel", "entrenador_estruendo_bombo",
			"estruendo_se_fue", "entrenador_rio_guerrero", "entrenador_rio_guerrera", "lider_caudal_vencido",
			"trofeo_escama_rio", "habilidad_montar_acuatico"]:
		estado.poner_bandera(StringName(bandera))
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	comprobar(jugador.casilla_libre_montado(Vector2i(14, 17)), "Sin los Estruendo, la red ya no está")
	await _pedir_montar()
	comprobar(_texto_dialogo().contains("dino de Agua"), "Sin un dino de Agua no se monta (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	estado.equipo.append(estado.crear_dino(&"ictiorey", 18))
	await _pedir_montar()
	await _hasta_pregunta()
	comprobar(_texto_dialogo().contains("ICTIOREY"), "Pregunta si montar al dino de Agua del equipo (%s)" % _texto_dialogo())
	await _tocar(&"aceptar")
	await _pasar_hasta(func() -> bool: return jugador.montado and not jugador.moviendo and not jugador.bloqueado, 600)
	comprobar(jugador.montado and jugador.casilla == ORILLA_ALDEA + Vector2i.RIGHT, "Salta al agua montado (%s)" % jugador.casilla)
	comprobar(jugador.montura != null and jugador.montura.frame == 3, "Va de pie sobre el dino, que mira hacia donde va")
	await _caminar(Vector2i.LEFT)
	comprobar(not jugador.montado and jugador.casilla.x <= ORILLA_ALDEA.x and jugador.montura == null, "Al pisar la orilla, se baja (%s)" % jugador.casilla)
	jugador.colocar(Vector2i(14, 18), Vector2i.DOWN)
	jugador.montar(false)
	var aldea: Node = nivel
	jugador.direccion = Vector2i.DOWN
	Input.action_press(&"mover_abajo")
	for i: int in 600:
		if current_scene != aldea and current_scene != null and current_scene.has_node("Entidades/Jugador"):
			break
		await process_frame
	Input.action_release(&"mover_abajo")
	await _fisica(10)
	comprobar(current_scene.scene_file_path == ESCENA_RIO, "Nadando río abajo se llega al Río Grande")


func _rio() -> void:
	await _cargar_nivel(ESCENA_RIO)
	nivel.prob_encuentro = 0
	comprobar(jugador.casilla == Vector2i(15, 1) and jugador.montado, "Se llega por el arroyo, ya montado")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.destino == ESCENA_ALDEA and norte.punto_destino == &"Sur", "…y por él se vuelve a la aldea")
	comprobar(nivel.get_node("Salidas/SalidaSur").destino == "res://scenes/niveles/pantano_relampago.tscn", "Río abajo se llega al Pantano Relámpago")
	comprobar(nivel.en_hierba_alta(Vector2i(5, 11)) and nivel.en_agua(Vector2i(5, 11)), "El agua oscura es profunda (salen salvajes)")
	comprobar(not nivel.en_hierba_alta(Vector2i(15, 3)), "…y la clara, no")
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["Chaman", "Pescador", "Remera", "Remera2"], "Los 4 entrenadores vigilan (%s)" % [vigilan])
	comprobar(nivel.vigias[nivel.get_node("Entidades/Remera")][1] == 1, "Los de las balsas no se tiran al agua: solo ven delante")
	for nombre: String in ["Remera", "Pescador", "Chaman", "Remera2"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	var equipos: Dictionary = {REMERA: ["ictiorey 17"], PESCADOR: ["dunkletipus 17", "manglespino 18"],
		CHAMAN: ["voltardilla 18", "ferroboa 18"], REMERA_2: ["spirokraken 19"]}
	for casilla: Vector2i in equipos:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "Lucha el de %s" % casilla)
		if pc == null:
			continue
		comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == equipos[casilla],
			"%s: %s" % [casilla, equipos[casilla]])
		await _jugar_combate(&"resultados_entrenadores")
	jugador.colocar(Vector2i(10, 14), Vector2i.LEFT)
	jugador.montar(false)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("pirámide"), "La pirámide se mira desde el agua (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	jugador.colocar(Vector2i(12, 15), Vector2i.DOWN)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("guardián") or _texto_dialogo().contains("fuerte de verdad"), "Los guardianes no dejan pasar (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	jugador.colocar(Vector2i(17, 14), Vector2i.DOWN)
	await _caminar(Vector2i.DOWN)
	await _pasar_hasta(func() -> bool: return estado.bandera(&"rio_grande_tambores_oidos") and not jugador.bloqueado, 600)
	comprobar(estado.bandera(&"rio_grande_tambores_oidos"), "Río abajo se oyen los tambores")
	nivel.prob_encuentro = 100
	jugador.colocar(Vector2i(17, 15), Vector2i.DOWN)
	await _caminar(Vector2i.DOWN)
	var pc: Node = null
	for i: int in 600:
		pc = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	comprobar(pc != null and pc.motor != null, "En el agua profunda sale un dino salvaje")
	if pc != null and pc.motor != null:
		var especie: StringName = pc.motor.dinos_rivales[0].especie.id
		comprobar(especie in [&"ictiorey", &"dunkletipus", &"spirokraken", &"shastatitan"], "…de agua (%s)" % especie)


## Mirando al agua desde la orilla de la aldea, pulsa `aceptar`.
func _pedir_montar() -> void:
	jugador.colocar(ORILLA_ALDEA, Vector2i.RIGHT)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)
	await _hasta_ultimo_texto()


func _caminar(direccion: Vector2i) -> void:
	var accion: StringName = {Vector2i.UP: &"mover_arriba", Vector2i.DOWN: &"mover_abajo",
		Vector2i.LEFT: &"mover_izquierda", Vector2i.RIGHT: &"mover_derecha"}[direccion]
	jugador.direccion = direccion
	Input.action_press(accion)
	await _fisica(20)
	Input.action_release(accion)
	await _fisica(4)


func _empezar_combate(casilla: Vector2i) -> Node:
	await _hablar_con(casilla)
	for i: int in 900:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			return pc
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	return null


func _pasar_hasta(condicion: Callable, maximo: int) -> void:
	for i: int in maximo:
		if condicion.call():
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
