extends PruebaNivel
## Hito 21 (Dino-dots 2): Cañón de los Huesos (historia.md, capítulo 4, escena 5; mundo.md 11, mapa 3). Se baja
## del oasis por el este (solo con el permiso de Ocre). La Cazadora de huesos pide su Hieratorei. Salitre y Cardo
## defienden la guarida; Espina no lucha hasta que caen los dos. Vencida, abre las jaulas: los dinos salen
## corriendo y la Cazadora, con su Hieratorei, da la Red de hueso. Al este, la Forja.

const ESCENA_OASIS: String = "res://scenes/niveles/oasis_hueso.tscn"
const ESCENA_CANON: String = "res://scenes/niveles/canon_huesos.tscn"
const RUTA_PRUEBA: String = "user://prueba_canon.json"
const CAZADORA: Vector2i = Vector2i(2, 13)
const ESPINA: Vector2i = Vector2i(23, 4)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 21
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "rival_dunas_hecho", "oasis_presa_abierta",
			"lider_ocre_vencida", "trofeo_sol_arena"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _cerrado_sin_ocre()
	await _llegada()
	await _espina_espera()
	await _buitres()
	await _volver()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("canon_huesos", "")).begins_with("Desierto · "), "El cañón tiene nombre para Continuar")
	for imagen: String in ["mapas/canon_huesos", "mapas/canon_huesos_abierto", "mapas/canon_huesos_barrotes",
			"ui/combate_canon", "personajes/cazadora_de_huesos", "personajes/cazador_de_huesos", "personajes/salitre", "personajes/cardo", "personajes/espina"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies: Array = Salvajes.tabla("canon_huesos", Vector2i(12, 4)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"carnivex" in especies and &"titanis" in especies and &"meganflow" in especies and &"ankylomaza" in especies,
		"Entre los huesos salen Carnivex, Titanis y, raros, Meganflow y Ankylomaza (%s)" % [especies])


## Sin vencer a Ocre, la tribu no deja bajar al cañón.
func _cerrado_sin_ocre() -> void:
	estado.poner_bandera(&"lider_ocre_vencida", false)
	estado.punto_entrada = &"Este"
	await _cargar_nivel(ESCENA_OASIS)
	comprobar(not nivel.get_node("Salidas/SalidaEste").activa, "Sin el permiso de Ocre, el camino al cañón está cerrado")
	estado.poner_bandera(&"lider_ocre_vencida")


func _llegada() -> void:
	estado.punto_entrada = &"Este"
	await _cargar_nivel(ESCENA_OASIS)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(28, 12), Vector2i.RIGHT)
	await _fisica(2)
	await _salir_hacia(&"mover_derecha")
	comprobar(current_scene.scene_file_path == ESCENA_CANON and jugador.casilla == Vector2i(1, 12),
		"Del oasis se baja al cañón por el oeste (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"canon_alcanzado"), "Queda apuntado que se llegó al cañón")
	nivel.prob_encuentro = 0
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc and npc.visible:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in ["Cazador", "Nomada", "Salitre", "Cardo", "Espina"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	comprobar(nivel.get_node_or_null("Jaulas") != null and nivel.get_node("Jaulas").get_child_count() == 5,
		"En las jaulas hay cuatro dinos robados, tras sus barrotes")
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.activa and este.destino == "res://scenes/niveles/forja_obsidiana.tscn" and este.punto_destino == &"Oeste",
		"Al este se va a la Forja de Obsidiana")
	await _hablar_con(CAZADORA)
	comprobar(_texto_dialogo().contains("Hieratorei"), "La Cazadora pide su Hieratorei (%s)" % _texto_dialogo())
	await _hasta_libre()


func _espina_espera() -> void:
	await _hablar_con(ESPINA)
	comprobar(_texto_dialogo().contains("Primero"), "Espina no lucha antes que sus Buitres (%s)" % _texto_dialogo())
	await _hasta_libre()


## Salitre y Cardo; luego Espina, que habla antes de su último dino y abre las jaulas.
func _buitres() -> void:
	var pc: Node = await _empezar_combate_desde(Vector2i(19, 8), Vector2i.UP)
	comprobar(pc != null, "Salitre lucha")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate_desde(Vector2i(23, 6), Vector2i.RIGHT)
	comprobar(pc != null, "Cardo lucha")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate(ESPINA)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 2, "Espina lucha con Carnivex y Titanis")
	if pc != null:
		comprobar(pc._opciones.get("escenario", "") == "canon", "…delante del fondo del cañón")
		comprobar(pc._opciones.has("textos_entre_dinos"), "…y habla antes de sacar a su último dino")
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	comprobar(estado.bandera(&"buitre_espina_vencida") and estado.bandera(&"canon_jaulas_abiertas"), "Vencida Espina, las jaulas se abren")
	comprobar(nivel.get_node_or_null("Jaulas") == null, "…y los dinos se van")
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar("res://assets/sprites/mapas/canon_huesos_abierto.png"),
		"…con el dibujo de las jaulas abiertas")
	comprobar(estado.cantidad_objeto(Objetos.RED_HUESO) == 1, "La Cazadora da una Red de hueso")
	comprobar(nivel.get_node("Entidades/Cazadora").casilla == CAZADORA and nivel.get_node_or_null("Entidades/Hieratorei") != null,
		"…y vuelve a la entrada con su Hieratorei")
	comprobar(not jugador.bloqueado, "El jugador vuelve a moverse")


## Al volver, las jaulas siguen abiertas y la Cazadora sigue con su Hieratorei.
func _volver() -> void:
	estado.punto_entrada = &"Oeste"
	await _cargar_nivel(ESCENA_CANON)
	comprobar(nivel.get_node_or_null("Jaulas") == null and nivel.get_node_or_null("Entidades/Hieratorei") != null,
		"Las jaulas siguen vacías y el Hieratorei, con la Cazadora")
	await _hablar_con(CAZADORA)
	comprobar(_texto_dialogo().contains("Titanis"), "La Cazadora ya solo habla de su red (%s)" % _texto_dialogo())
	await _hasta_libre()
	comprobar(estado.cantidad_objeto(Objetos.RED_HUESO) == 1, "La red se da una sola vez")


func _hablar_desde(casilla: Vector2i, direccion: Vector2i) -> void:
	jugador.colocar(casilla, direccion)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)


func _empezar_combate(casilla: Vector2i) -> Node:
	await _hablar_con(casilla)
	return await _esperar_combate()


func _empezar_combate_desde(casilla: Vector2i, direccion: Vector2i) -> Node:
	await _hablar_desde(casilla, direccion)
	return await _esperar_combate()


func _esperar_combate() -> Node:
	_fuerza(true)
	for i: int in 1500:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			return pc
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	return null


## Pasa los textos hasta que el jugador vuelve a moverse.
func _hasta_libre() -> void:
	for i: int in 6000:
		if not jugador.bloqueado and not dialogo.activo and not autoload("Transicion").ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
