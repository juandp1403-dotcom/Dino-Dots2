extends PruebaNivel
## Hito 23 (Dino-dots 2): Campos de Ceniza (historia.md, capítulo 5, escena 1; mundo.md 12, mapa 1). Vencido
## Óxido, se sale de la Forja por el este. Llanura gris con ceniza, fumarolas que echan vapor y grietas de lava
## que laten. El Bañista, la Excursionista y el Guardián de la lava retan de paso. Tres parches de hierba de
## ceniza; Angusurus, raro, solo en el escondido. Al este, las Termas del Vapor.

const ESCENA_FORJA: String = "res://scenes/niveles/forja_obsidiana.tscn"
const ESCENA_CAMPOS: String = "res://scenes/niveles/campos_de_ceniza.tscn"
const RUTA_PRUEBA: String = "user://prueba_campos.json"


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 23
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"mozza")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "canon_jaulas_abiertas", "forja_hornos_encendidos",
			"forja_herrero_gracias", "entrenador_forja_guerrero", "entrenador_forja_guerrera", "lider_oxido_vencido",
			"forja_mellizos", "trofeo_martillo_obsidiana", "forja_regalo_inicial"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _entrenadores()
	await _volver()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("campos_de_ceniza", "")).begins_with("Volcanes · "), "Los Campos tienen nombre para Continuar")
	for imagen: String in ["mapas/campos_de_ceniza", "ui/combate_ceniza", "personajes/banista", "personajes/excursionista",
			"personajes/guardian_de_la_lava", "personajes/retratos/guardian_de_la_lava"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var comun: Array = Salvajes.tabla("campos_de_ceniza", Vector2i(10, 6)).map(func(e: Dictionary) -> StringName: return e["especie"])
	var escondido: Array = Salvajes.tabla("campos_de_ceniza", Vector2i(7, 12)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"dracobeast" in comun and &"arctodus" in comun and &"carnopress" in comun and &"uthabite" in comun
			and not &"angusurus" in comun, "En la hierba de ceniza salen Dracobeast, Arctodus, Carnopress y Uthabite (%s)" % [comun])
	comprobar(&"angusurus" in escondido, "Angusurus, raro, solo en el parche escondido (%s)" % [escondido])


func _llegada() -> void:
	estado.punto_entrada = &"Este"
	await _cargar_nivel(ESCENA_FORJA)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(28, 17), Vector2i.RIGHT)
	await _fisica(2)
	await _salir_hacia(&"mover_derecha")
	comprobar(current_scene.scene_file_path == ESCENA_CAMPOS and jugador.casilla == Vector2i(1, 11),
		"De la Forja se sale a los Campos de Ceniza por el oeste (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"campos_ceniza_alcanzado"), "Queda apuntado que se llegó a los Campos")
	nivel.prob_encuentro = 0
	comprobar(nivel.atmosfera != null and nivel.atmosfera.bioma == AtmosferaNivel.Bioma.VOLCAN, "Cae ceniza y suben brasas")
	var vapores: int = 0
	var brillos: int = 0
	for hijo: Node in nivel.get_children():
		if hijo is CPUParticles2D:
			vapores += 1
		elif hijo is Sprite2D and hijo.material is CanvasItemMaterial:
			brillos += 1
	comprobar(vapores == 4 and brillos == 2, "Cuatro fumarolas echan vapor y dos grietas de lava laten (%d, %d)" % [vapores, brillos])
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc and npc.visible:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in ["Banista", "Excursionista", "Guardian"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.activa and este.destino == "res://scenes/niveles/termas_del_vapor.tscn" and este.punto_destino == &"Oeste",
		"Al este se llega a las Termas del Vapor")
	await _hablar_con(Vector2i(7, 7))
	comprobar(_texto_dialogo().contains("Termas del Vapor"), "El letrero señala las termas (%s)" % _texto_dialogo())
	await _hasta_libre()


func _entrenadores() -> void:
	var pc: Node = await _empezar_combate_desde(Vector2i(13, 9), Vector2i.UP)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 1, "El Bañista lucha con su Dracobeast")
	if pc != null:
		comprobar(pc._opciones.get("escenario", "") == "ceniza", "…delante del fondo de la ceniza")
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate_desde(Vector2i(21, 13), Vector2i.RIGHT)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 2, "La Excursionista lucha con Carnivex y Arctodus")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate_desde(Vector2i(21, 8), Vector2i.UP)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 1, "El Guardián de la lava lucha con su Carnopress")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	for bandera: String in ["entrenador_campos_banista", "entrenador_campos_excursionista", "entrenador_campos_guardian"]:
		comprobar(estado.bandera(StringName(bandera)), "Queda vencido: %s" % bandera)


## Por el oeste se vuelve a la Forja.
func _volver() -> void:
	jugador.colocar(Vector2i(1, 11), Vector2i.LEFT)
	await _fisica(2)
	await _salir_hacia(&"mover_izquierda")
	comprobar(current_scene.scene_file_path == ESCENA_FORJA and jugador.casilla == Vector2i(28, 17),
		"Por el oeste se vuelve a la Forja (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])


func _hablar_desde(casilla: Vector2i, direccion: Vector2i) -> void:
	jugador.colocar(casilla, direccion)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)


func _empezar_combate_desde(casilla: Vector2i, direccion: Vector2i) -> Node:
	await _hablar_desde(casilla, direccion)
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
