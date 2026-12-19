extends PruebaNivel
## Hito 12 (Dino-dots 2): el Bosque Hondo (historia.md, escena 7; mundo.md 9, mapa 3). Del Refugio del Risco se
## baja al Bosque Hondo cuando Aira ya está vencida. A la entrada, Bellota y Terrón plantan la Semilla Madre y le
## dan las gracias al jugador; sale un brote. Cuatro entrenadores de paso, helechos con Uthabite y Quetzalodon
## raros a nivel 14, y el río que se pierde en la niebla del Bosque encantado. Abajo, los ríos: próximamente.

const ESCENA_REFUGIO: String = "res://scenes/niveles/refugio_risco.tscn"
const ESCENA_CIMA: String = "res://scenes/niveles/risco_cima.tscn"
const ESCENA_HONDO_1: String = "res://scenes/niveles/bosque_hondo_1.tscn"
const ESCENA_HONDO_2: String = "res://scenes/niveles/bosque_hondo_2.tscn"
const RUTA_PRUEBA: String = "user://prueba_hondo.json"
const EXPLORADOR: Vector2i = Vector2i(7, 6)
const CAZADOR: Vector2i = Vector2i(17, 13)
const NINA: Vector2i = Vector2i(15, 7)
const RECOLECTORA: Vector2i = Vector2i(22, 13)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 12
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "trofeo_hoja_roble", "entrenador_risco_pastor",
			"banda_terron_vencido", "semilla_juntos"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _refugio()
	await _entrada()
	await _niebla()
	await _cima_despues()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for mapa: String in ["bosque_hondo_1", "bosque_hondo_2"]:
		comprobar(String(estado.ESCENARIOS.get(mapa, "")).begins_with("Bosque Hondo · "), "%s tiene nombre para Continuar" % mapa)
		comprobar(ResourceLoader.exists("res://assets/sprites/mapas/%s.png" % mapa), "%s tiene su mapa" % mapa)
		var especies: Array = Salvajes.tabla(mapa, Vector2i(6, 12)).map(func(e: Dictionary) -> StringName: return e["especie"])
		comprobar(&"parasiphon" in especies and &"brontopress" in especies and &"saberbeast" in especies,
			"%s: en los helechos salen Parasiphon, Brontopress y SaberBeast" % mapa)
		var raros: Array = Salvajes.tabla(mapa, Vector2i(6, 12)).filter(func(e: Dictionary) -> bool:
			return e["especie"] in [&"uthabite", &"quetzalodon"])
		comprobar(raros.size() == 2 and raros.all(func(e: Dictionary) -> bool: return e["min"] == 14 and e["peso"] <= 10),
			"%s: Uthabite y Quetzalodon, raros y a nivel 14" % mapa)
	comprobar(ResourceLoader.exists("res://assets/sprites/ui/combate_hondo.png"), "Existe el fondo de combate del Hondo")
	comprobar(ResourceLoader.exists("res://assets/sprites/mapas/objetos/semilla_brote.png"), "Existe el brote de la Semilla")


## La bajada del Refugio se abre al vencer a Aira.
func _refugio() -> void:
	await _cargar_nivel(ESCENA_REFUGIO)
	var salida: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(salida.destino == ESCENA_HONDO_1 and salida.punto_destino == &"Oeste", "La salida del Refugio baja al Bosque Hondo")
	comprobar(not salida.activa and salida.mensaje_bloqueada.contains("Aira"), "…cerrada mientras Aira no esté vencida")
	estado.poner_bandera(&"lider_aira_vencida")
	estado.poner_bandera(&"trofeo_pluma_viento")
	await _cargar_nivel(ESCENA_REFUGIO)
	salida = nivel.get_node("Salidas/SalidaEste")
	comprobar(salida.activa, "…y abierta después")
	jugador.colocar(Vector2i(25, 13), Vector2i.RIGHT)
	await _fisica(2)
	await _salir_hacia(&"mover_derecha")
	comprobar(current_scene.scene_file_path == ESCENA_HONDO_1 and jugador.casilla == Vector2i(1, 7),
		"Se llega a la entrada del Bosque Hondo (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])


func _entrada() -> void:
	nivel.prob_encuentro = 0
	_hojas_y_retratos(["Explorador", "Cazador"])
	comprobar(not nivel.brote.visible, "Antes de la escena, el hoyo está vacío")
	# Al acercarse al claro empieza la escena: discuten, dan las gracias y plantan la Semilla.
	jugador.colocar(Vector2i(10, 7), Vector2i.RIGHT)
	await _fisica(2)
	await _mantener(&"mover_derecha", 6)
	comprobar(nivel.en_escena, "Al acercarse al claro, Bellota y Terrón discuten")
	var textos: Array[String] = []
	for i: int in 400:
		if not nivel.en_escena:
			break
		if dialogo.activo:
			var texto: String = _texto_dialogo()
			if not texto in textos:
				textos.append(texto)
			await _tocar(&"aceptar")
		await _fisica(3)
	comprobar(textos.any(func(t: String) -> bool: return t.contains("Más hondo")) and textos.any(func(t: String) -> bool: return t.contains("Más sol")),
		"Bellota dice «Más hondo» y Terrón «Más sol»")
	comprobar(textos.any(func(t: String) -> bool: return t.contains("¡Gracias, forastero!")), "Le dan las gracias al forastero")
	comprobar(estado.bandera(&"semilla_plantada") and nivel.brote.visible and not jugador.bloqueado, "La Semilla queda plantada y sale el brote")
	comprobar(nivel.get_node_or_null("Entidades/Cosa_20_7") != null, "El brote se puede mirar")
	await _hablar_con(Vector2i(18, 8))
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("regar"), "Después, Bellota habla de regarla (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	# Al volver, el brote sigue ahí y no se repite la escena.
	await _cargar_nivel(ESCENA_HONDO_1)
	nivel.prob_encuentro = 0
	comprobar(nivel.brote.visible and not nivel.en_escena, "Al volver, el brote sigue y la escena no se repite")
	for casilla: Vector2i in [EXPLORADOR, CAZADOR]:
		await _luchar(casilla)
	comprobar(estado.bandera(&"entrenador_hondo_explorador") and estado.bandera(&"entrenador_hondo_cazador"), "Vence al Explorador y al Cazador")
	jugador.colocar(Vector2i(14, 18), Vector2i.DOWN)
	await _fisica(2)
	await _salir_hacia(&"mover_abajo")
	comprobar(current_scene.scene_file_path == ESCENA_HONDO_2 and jugador.casilla == Vector2i(13, 1),
		"El camino baja al bosque de la niebla (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])


func _niebla() -> void:
	nivel.prob_encuentro = 0
	_hojas_y_retratos(["Nina", "Recolectora"])
	comprobar(nivel.get_node("Niebla").get_child_count() >= 5, "La niebla del río se mueve")
	for casilla: Vector2i in [NINA, RECOLECTORA]:
		await _luchar(casilla)
	comprobar(estado.bandera(&"entrenador_hondo_nina") and estado.bandera(&"entrenador_hondo_recolectora"), "Vence a la Niña del bosque y a la Recolectora")
	await _hablar_con(RECOLECTORA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("bosque que camina"), "La Recolectora habla del bosque que camina (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	# La niebla se mira desde la orilla.
	jugador.colocar(Vector2i(23, 12), Vector2i.RIGHT)
	await _fisica(2)
	for intento: int in 3:
		await _tocar(&"aceptar")
		await _fisica(4)
		if dialogo.activo:
			break
	comprobar(dialogo.activo and _texto_dialogo().contains("niebla"), "La niebla se mira desde la orilla")
	await _cerrar_dialogo()
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == "res://scenes/niveles/puerto_junco.tscn", "Abajo, los ríos: Puerto Junco")
	jugador.colocar(Vector2i(13, 1), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_HONDO_1 and jugador.casilla == Vector2i(14, 18), "Y se vuelve a subir a la entrada")


## Con la Semilla plantada abajo, Bellota y Terrón ya no están en lo alto del Risco.
func _cima_despues() -> void:
	await _cargar_nivel(ESCENA_CIMA)
	comprobar(not nivel.get_node("Entidades/Bellota").visible and not nivel.get_node("Entidades/Terron").visible,
		"Bellota y Terrón bajaron de lo alto del Risco")


func _luchar(casilla: Vector2i) -> void:
	var pc: Node = await _empezar_combate(casilla)
	comprobar(pc != null, "El entrenador de %s lucha" % casilla)
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _cerrar_dialogo()


func _hablar_con(npc: Vector2i) -> void:
	for intento: int in 3:
		await super(npc)
		if dialogo.activo or jugador.bloqueado or nivel.get_node_or_null("PantallaCombate") != null:
			return


func _hojas_y_retratos(luchan: Array) -> void:
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc and npc.visible:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in luchan:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)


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
