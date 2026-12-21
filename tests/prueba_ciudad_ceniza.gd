extends PruebaNivel
## Hito 27 (Dino-dots 2): Ciudad Ceniza (historia.md, capítulo 5, escenas 5-7; mundo.md 12, mapa 4). Se llega
## desde lo alto del Risco por la escalera de abajo. La poza de la plaza cura. El rival (5 dinos, as 28) espera en
## la escalera del templo y después se va a bañar. Lumbre no lucha antes que sus dos guerreros; vencida, da la
## Brasa eterna, se encienden las piedritas, abre la cueva de los cristales y en el cielo hay señales de humo.

const ESCENA_RISCO: String = "res://scenes/niveles/risco_fumarolas.tscn"
const ESCENA_CIUDAD: String = "res://scenes/niveles/ciudad_ceniza.tscn"
const ESCENA_TERMAS: String = "res://scenes/niveles/termas_del_vapor.tscn"
const ESCENA_VUELO: String = "res://scenes/cinematicas/vuelo_a_casa.tscn"
const RUTA_PRUEBA: String = "user://prueba_ciudad_ceniza.json"
const LUMBRE: Vector2i = Vector2i(15, 5)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 27
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_oxido_vencido", "termas_alcanzadas",
			"termas_abiertas", "risco_alcanzado"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _bano()
	await _rival()
	await _guerreros()
	await _lumbre()
	await _termas_sin_lumbre()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("ciudad_ceniza", "")).begins_with("Volcanes · "), "Ciudad Ceniza tiene nombre para Continuar")
	for imagen: String in ["mapas/ciudad_ceniza", "mapas/ciudad_ceniza_sin_cueva", "ui/combate_lumbre",
			"ui/objetos/brasa_eterna", "personajes/guerrero_de_la_lava", "personajes/guerrera_de_la_lava",
			"personajes/joven_presumido", "personajes/abuelo_hamaca", "personajes/nina_de_las_pozas",
			"personajes/retratos/guerrero_de_la_lava", "personajes/retratos/guerrera_de_la_lava", "personajes/retratos/lumbre"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies: Array = Salvajes.tabla("ciudad_ceniza", Vector2i(28, 2)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"dracobeast" in especies and &"arctodus" in especies and &"carnopress" in especies,
		"En las afueras salen Dracobeast, Arctodus y Carnopress (%s)" % [especies])
	var bolsillos: Array = load("res://scripts/ui/pantalla_mochila.gd").CONTENIDO
	comprobar(Objetos.es_clave(Objetos.BRASA_ETERNA) and Objetos.BRASA_ETERNA in bolsillos[2], "La Brasa eterna es un trofeo de la mochila")


## Desde lo alto del Risco se llega por la escalera de abajo.
func _llegada() -> void:
	estado.punto_entrada = &"Norte"
	await _cargar_nivel(ESCENA_RISCO)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(27, 1), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_CIUDAD and jugador.casilla == Vector2i(14, 18),
		"Del Risco se sube a Ciudad Ceniza y se llega por abajo (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"ciudad_ceniza_alcanzada"), "Queda apuntado que se llegó a la ciudad")
	nivel.prob_encuentro = 0
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_RISCO and sur.punto_destino == &"Norte", "Por abajo se baja al Risco")
	comprobar(not nivel.get_node("Salidas/SalidaTova").activa and not nivel.get_node("Salidas/SalidaCueva").activa,
		"Tova y la cueva, aún no")
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar(nivel.RUTA_SIN_CUEVA), "Antes de Lumbre, la grieta está tapada")
	comprobar((nivel.get_node("Obstaculos") as TileMapLayer).get_cell_source_id(nivel.CASILLA_CUEVA) != -1,
		"La boca de la cueva es roca")
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)


## La poza de la plaza cura al equipo.
func _bano() -> void:
	for dino: RefCounted in estado.equipo:
		dino.ps_actual = 1
	await _hablar_desde(Vector2i(14, 14), Vector2i.UP)
	await _hasta_pregunta()
	await _responder(0)
	await _hasta_libre()
	comprobar(estado.equipo.all(func(d: RefCounted) -> bool: return d.ps_actual == d.ps_max()), "Bañarse en la poza cura al equipo")


## El rival ve al jugador al pie de la escalera del templo; después se va de la ciudad.
func _rival() -> void:
	var equipo: Array = nivel.equipo_rival()
	var catalogo: Node = autoload("Catalogo")
	var as_rival: Array = equipo[equipo.size() - 1]
	comprobar(equipo.size() == 5 and as_rival[1] == 28 and catalogo.obtener_especie(as_rival[0]).evoluciona_a == &"",
		"El rival lleva 5 dinos y su inicial, del todo evolucionado, de as a nivel 28 (%s)" % [equipo])
	jugador.colocar(Vector2i(12, 10), Vector2i.UP)
	await _fisica(2)
	await _mantener(&"mover_arriba", 12)
	_tecla(&"mover_arriba", false)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence al rival")
	await _hasta_libre()
	comprobar(estado.bandera(&"rival_ceniza_hecho") and not nivel.rival.visible and jugador.casilla_libre(Vector2i(15, 14)),
		"El rival se va de la ciudad y no corta el paso")


func _guerreros() -> void:
	await _hablar_desde(Vector2i(14, 5), Vector2i.RIGHT)
	comprobar(_texto().contains("guerreros"), "Lumbre no lucha antes que sus guerreros (%s)" % _texto_dialogo())
	await _hasta_libre()
	for datos: Array in [[Vector2i(12, 7), Vector2i.LEFT, &"lava_guerrero"], [Vector2i(13, 6), Vector2i.RIGHT, &"lava_guerrera"]]:
		await _hablar_desde(datos[0], datos[1])
		comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence a %s" % datos[2])
		await _hasta_libre()
		comprobar(estado.bandera(datos[2]), "Queda apuntado %s" % datos[2])


func _lumbre() -> void:
	_fuerza(true)
	await _hablar_desde(Vector2i(14, 5), Vector2i.RIGHT)
	comprobar(await _jugar_combate(&"resultados_entrenadores", true) == [MotorCombate.Resultado.VICTORIA], "Se vence a Lumbre")
	await _hasta_el_vuelo()
	comprobar(estado.bandera(&"lider_lumbre_vencida") and estado.cantidad_objeto(Objetos.BRASA_ETERNA) == 1,
		"Lumbre da la Brasa eterna")
	comprobar(estado.bandera(&"senales_de_humo_vistas"), "Se ven las señales de humo del norte")
	comprobar(current_scene != null and current_scene.scene_file_path == ESCENA_VUELO,
		"Después, el pterosaurio lleva al jugador a casa (prueba_vuelta_a_casa)")
	current_scene.queue_free()
	current_scene = null
	await _esperar(func() -> bool: return not transicion.ocupada)
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_CIUDAD)
	nivel.prob_encuentro = 0
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar(nivel.RUTA_CON_CUEVA), "Se ve la cueva de los cristales")
	comprobar((nivel.get_node("Obstaculos") as TileMapLayer).get_cell_source_id(nivel.CASILLA_CUEVA) == -1,
		"La boca de la cueva ya no es roca")
	var mapa: GDScript = load("res://scripts/datos/mapa_mundo.gd")
	var pasos: Array = mapa.GUIA.map(func(paso: Array) -> StringName: return paso[0])
	comprobar(pasos.find(&"vuelta_a_casa") == pasos.find(&"lider_lumbre_vencida") + 1, "Tras Lumbre, la guía manda volver a casa")
	await _hablar_desde(Vector2i(14, 5), Vector2i.RIGHT)
	comprobar(_texto().contains("Tova"), "Después, Lumbre habla de Tova (%s)" % _texto_dialogo())
	await _hasta_libre()
	comprobar(estado.cantidad_objeto(Objetos.BRASA_ETERNA) == 1, "El trofeo se da una sola vez")


## Lumbre ya no está en las Termas: espera en su templo.
func _termas_sin_lumbre() -> void:
	estado.punto_entrada = &"Oeste"
	await _cargar_nivel(ESCENA_TERMAS)
	await _fisica(2)
	var lumbre: Node = nivel.get_node_or_null("Entidades/Lumbre")
	comprobar(lumbre == null or lumbre.is_queued_for_deletion(), "Lumbre ya no toma el sol en las Termas")


func _texto() -> String:
	return _texto_dialogo().replace("\n", " ")


## Pasa los diálogos del trofeo y de las señales de humo hasta que empieza la cinemática del vuelo.
func _hasta_el_vuelo() -> void:
	for i: int in 9000:
		if current_scene != null and current_scene.scene_file_path == ESCENA_VUELO and not transicion.ocupada:
			break
		var combate: Node = current_scene.get_node_or_null("PantallaCombate") if is_instance_valid(current_scene) else null
		if dialogo.activo or combate != null:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(2)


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
