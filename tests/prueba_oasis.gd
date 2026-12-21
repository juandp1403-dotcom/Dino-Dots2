extends PruebaNivel
## Hito 20 (Dino-dots 2): Oasis Hueso (historia.md, capítulo 4, escenas 2-4; mundo.md 11, mapa 2). Se llega de
## las Dunas; el tipo raro reta con seis dinos; la Abuela Arena cuenta Dino-dots 1 dibujando en la arena. Ocre
## no lucha con el oasis seco. Vencidos Polvo y Grava, la presa se abre: el agua llena el cauce y el oasis, la
## Aguadora da la Megapoción y aparecen los guerreros de la Arena. Vencidos, Ocre da el Sol de arena, Tova tiembla
## y la tribu enseña a volar.

const ESCENA_DUNAS: String = "res://scenes/niveles/dunas_blancas.tscn"
const ESCENA_OASIS: String = "res://scenes/niveles/oasis_hueso.tscn"
const ESCENA_CARPA_RUFINA: String = "res://scenes/niveles/oasis_carpa_rufina.tscn"
const RUTA_PRUEBA: String = "user://prueba_oasis.json"
const ABUELA: Vector2i = Vector2i(13, 9)
const AGUADORA: Vector2i = Vector2i(16, 14)
const POLVO: Vector2i = Vector2i(5, 5)
const GRAVA: Vector2i = Vector2i(3, 6)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 20
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_centella_vencida", "rival_dunas_hecho"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _abuela()
	await _ocre_seco()
	await _presa()
	await _ocre()
	await _volver_con_agua()
	await _carpas()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("oasis_hueso", "")).begins_with("Desierto · "), "El oasis tiene nombre para Continuar")
	for imagen: String in ["mapas/oasis_hueso", "mapas/oasis_hueso_agua", "mapas/tienda_desierto", "mapas/almacen_desierto",
			"ui/combate_ocre", "ui/objetos/megapocion", "ui/objetos/sol_arena", "cinematica/dd2_dibujos_arena",
			"personajes/rufina_desierto", "personajes/harry_desierto", "personajes/abuela_arena", "personajes/aguadora",
			"personajes/nino_del_oasis", "personajes/polvo", "personajes/grava", "personajes/ocre",
			"personajes/guerrero_de_la_arena", "personajes/guerrera_de_la_arena"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies: Array = Salvajes.tabla("oasis_hueso", Vector2i(2, 4)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"phorusrhacos" in especies and &"minmetal" in especies and &"carnivex" in especies,
		"En el matorral de la presa salen Phorusrhacos, Minmetal y Carnivex (%s)" % [especies])
	comprobar(Objetos.cura(Objetos.MEGAPOCION) >= 999 and Objetos.MEGAPOCION in Objetos.EN_COMBATE, "La Megapoción cura todo y sirve en combate")
	comprobar(Objetos.es_clave(Objetos.SOL_ARENA), "El Sol de arena es un trofeo (objeto clave)")


## Desde las Dunas se baja al oasis; el tipo raro reta al pasar y, vencido, se va.
func _llegada() -> void:
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_DUNAS)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(22, 18), Vector2i.DOWN)
	await _fisica(2)
	await _salir_hacia(&"mover_abajo")
	comprobar(current_scene.scene_file_path == ESCENA_OASIS and jugador.casilla == Vector2i(14, 1),
		"Se llega al oasis por el norte (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"oasis_alcanzado"), "Queda apuntado que se llegó al oasis")
	nivel.prob_encuentro = 0
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc and npc.visible:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in ["TipoRaro", "Polvo", "Grava", "Ocre", "Guerrero", "Guerrera"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	comprobar(not nivel.get_node("Entidades/Guerrero").visible, "Con el oasis seco, la tribu no tiene guerreros")
	await _mantener(&"mover_abajo", 2)
	var pc: Node = await _esperar_combate()
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 6, "El tipo raro reta con seis dinos")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	comprobar(estado.bandera(&"entrenador_oasis_tipo_raro") and not nivel.get_node("Entidades/TipoRaro").visible,
		"Vencido, el tipo raro se va")


## La Abuela Arena cuenta Dino-dots 1 con sus dibujos en la arena.
func _abuela() -> void:
	await _hablar_con(ABUELA)
	comprobar(_texto_dialogo().contains("Siéntate"), "La Abuela Arena empieza su historia (%s)" % _texto_dialogo())
	var vio_dibujo: bool = false
	for i: int in 4000:
		if not jugador.bloqueado and not dialogo.activo:
			break
		for hijo: Node in nivel.get_children():
			if hijo is CanvasLayer and hijo.get_child_count() > 0 and hijo.get_child(0) is TextureRect:
				vio_dibujo = true
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			await _tocar(&"aceptar")
		await process_frame
	comprobar(vio_dibujo, "Mientras habla, se ven sus dibujos en la arena")
	comprobar(estado.bandera(&"oasis_abuela_contado"), "La Abuela termina la historia")


func _ocre_seco() -> void:
	await _hablar_desde(Vector2i(19, 13), Vector2i.LEFT)
	comprobar(_texto_dialogo().contains("forasteros"), "Con el oasis seco, Ocre no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	# La gente que solo habla (sus `textos`) también se oye: la Aguadora.
	await _hablar_desde(Vector2i(16, 13), Vector2i.DOWN)
	comprobar(_texto_dialogo().contains("El agua ya no llega"), "La Aguadora habla con el oasis seco (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


## Polvo y Grava en la presa; al vencerlos el agua vuelve y la Aguadora regala la Megapoción.
func _presa() -> void:
	comprobar(not nivel.en_agua(Vector2i(14, 11)), "El oasis está seco")
	for casilla: Vector2i in [POLVO, GRAVA]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "El Buitre de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
		await _hasta_libre()
	comprobar(estado.bandera(&"oasis_presa_abierta"), "Vencidos los dos Buitres, la presa se abre")
	comprobar(nivel.en_agua(Vector2i(14, 11)) and nivel.en_agua(Vector2i(7, 7)), "El agua llena el cauce y el oasis")
	comprobar(not nivel.get_node("Entidades/Polvo").visible and not nivel.get_node("Entidades/Grava").visible, "Los Buitres huyen")
	comprobar(estado.cantidad_objeto(Objetos.MEGAPOCION) == 1, "La Aguadora regala una Megapoción")
	comprobar(nivel.get_node("Entidades/Aguadora").casilla == AGUADORA, "…y vuelve a su sitio")
	comprobar(nivel.get_node("Entidades/Guerrero").visible and nivel.get_node("Entidades/Guerrera").visible,
		"Con el agua, aparecen los guerreros de la Arena")


func _ocre() -> void:
	var pc: Node = await _empezar_combate_desde(Vector2i(19, 8), Vector2i.RIGHT)
	comprobar(pc != null, "El guerrero de la Arena lucha")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate(Vector2i(17, 15))
	comprobar(pc != null, "La guerrera de la Arena lucha")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate_desde(Vector2i(19, 13), Vector2i.LEFT)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 5, "Ocre lucha con sus cinco dinos")
	if pc != null:
		comprobar(pc._opciones.get("escenario", "") == "ocre", "…delante de su fondo (%s)" % pc._opciones.get("escenario", ""))
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	comprobar(estado.bandera(&"lider_ocre_vencida") and estado.cantidad_objeto(Objetos.SOL_ARENA) == 1, "Ocre da el Sol de arena")
	comprobar(estado.bandera(&"habilidad_volar") and estado.bandera(&"santuarios_abiertos"),
		"Tova tiembla, se abren los santuarios y la tribu enseña a volar")


## Al volver, el oasis sigue lleno y el dibujo es el del agua.
func _volver_con_agua() -> void:
	estado.punto_entrada = &"Este"
	await _cargar_nivel(ESCENA_OASIS)
	nivel.prob_encuentro = 0
	comprobar(nivel.en_agua(Vector2i(14, 11)) and not nivel.en_agua(Vector2i(14, 13 + 1)), "El oasis sigue lleno")
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar("res://assets/sprites/mapas/oasis_hueso_agua.png"), "…con el dibujo del agua")
	# Lo que queda al otro lado del arroyo deja de pisarse; el oeste se alcanza por detrás de la carpa de Rufina.
	var obstaculos: TileMapLayer = nivel.get_node("Obstaculos")
	comprobar(nivel.CASILLAS_CORTADAS.all(func(c: Vector2i) -> bool: return obstaculos.get_cell_source_id(c) != -1),
		"Las orillas cortadas por el agua son obstáculo")
	comprobar(obstaculos.get_cell_source_id(Vector2i(6, 8)) == -1 and obstaculos.get_cell_source_id(Vector2i(8, 9)) == -1,
		"…y se sigue pasando por detrás de la carpa de Rufina")
	comprobar(TexturaHD.ruta_de(nivel.get_node("Entidades/Objeto1").texture).ends_with("oasis_hueso_agua_objetos.png"),
		"Las palmeras por las que se pasa por detrás también reverdecen")
	comprobar(nivel.abuela.casilla == nivel.SITIO_ABUELA_AGUA, "La Abuela se sienta en la orilla seca")
	comprobar(not nivel.get_node("Salidas/SalidaSur").activa, "Al sur todavía no se va")
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.activa and este.destino == "res://scenes/niveles/canon_huesos.tscn" and este.punto_destino == &"Oeste",
		"Vencida Ocre, al este se baja al Cañón de los Huesos")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.destino == ESCENA_DUNAS and norte.punto_destino == &"Sur", "Al norte se vuelve a las Dunas")


func _carpas() -> void:
	for datos: Array in [[ESCENA_CARPA_RUFINA, &"CarpaRufina"], ["res://scenes/niveles/oasis_carpa_harry.tscn", &"CarpaHarry"]]:
		estado.punto_entrada = &"Sur"
		await _cargar_nivel(datos[0])
		var salida: Node = nivel.get_node("Salidas/Salida")
		comprobar(salida.destino == ESCENA_OASIS and salida.punto_destino == datos[1], "La tienda %s sale al oasis" % datos[1])
		comprobar(nivel._zona() == "desierto", "…y suena el desierto")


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
