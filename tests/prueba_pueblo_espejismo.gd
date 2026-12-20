extends PruebaNivel
## Hito 31 (Dino-dots 2): Pueblo Espejismo (historia.md, capítulo 6, escenas 1-2; mundo.md 13, mapa 1). Vencida
## Lumbre, la cueva de los cristales de Ciudad Ceniza lleva al pueblo y se llega por abajo, por la boca de la cueva.
## Ahí espera el rival (6 dinos, as 30) y, gane o pierda, se queda cuidando la entrada. La gente cuenta la leyenda
## de Sekita; Rufina cura y Harry vende. El túnel de arriba a la derecha sube al Camino alto.

const ESCENA_CIUDAD: String = "res://scenes/niveles/ciudad_ceniza.tscn"
const ESCENA_PUEBLO: String = "res://scenes/niveles/pueblo_espejismo.tscn"
const RUTA_PRUEBA: String = "user://prueba_pueblo_espejismo.json"


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 31
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"mozza")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_oxido_vencido", "termas_alcanzadas",
			"termas_abiertas", "risco_alcanzado", "ciudad_ceniza_alcanzada", "rival_ceniza_hecho", "lava_guerrero",
			"lava_guerrera", "lider_lumbre_vencida", "trofeo_brasa_eterna", "senales_de_humo_vistas", "vuelta_a_casa",
			"mapa_espejismo_marcado"]:
		estado.poner_bandera(StringName(bandera))
	estado.equipo[0].nivel = 30
	_fuerza(true)
	_datos()
	await _llegada()
	await _rival()
	await _gente()
	await _rufina()
	await _vuelta()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("pueblo_espejismo", "")).ends_with("Pueblo Espejismo"),
		"Pueblo Espejismo tiene nombre para Continuar")
	for imagen: String in ["mapas/pueblo_espejismo", "ui/combate_espejismo", "personajes/anciano_de_las_gemas",
			"personajes/anciana_tejedora", "personajes/pulidor", "personajes/nina_de_la_cueva",
			"personajes/guardiana_del_camino_alto", "personajes/rufina_espejismo", "personajes/harry_espejismo"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)


## Por la cueva de los cristales de Ciudad Ceniza se llega al pueblo, por la boca de abajo.
func _llegada() -> void:
	estado.punto_entrada = &"Cueva"
	await _cargar_nivel(ESCENA_CIUDAD)
	nivel.prob_encuentro = 0
	var cueva: Node = nivel.get_node("Salidas/SalidaCueva")
	comprobar(cueva.activa and cueva.destino == ESCENA_PUEBLO and cueva.punto_destino == &"Sur",
		"Vencida Lumbre, la cueva de Ciudad Ceniza lleva al pueblo")
	jugador.colocar(Vector2i(28, 9), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_PUEBLO and jugador.casilla == Vector2i(14, 17),
		"Se llega a Pueblo Espejismo por la boca de la cueva (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"espejismo_alcanzado"), "Queda apuntado que se llegó al pueblo")
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_CIUDAD and sur.punto_destino == &"Cueva", "Por la boca de la cueva se vuelve a Ciudad Ceniza")
	comprobar(not nivel.get_node("Salidas/SalidaCamino").activa, "El Camino alto, aún no")
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)


## Al dar el primer paso fuera de la boca de la cueva, el rival reta (6 dinos, as 30) y se queda en la entrada.
func _rival() -> void:
	var equipo: Array = nivel.equipo_rival()
	var catalogo: Node = autoload("Catalogo")
	var as_rival: Array = equipo[equipo.size() - 1]
	comprobar(equipo.size() == 6 and as_rival[1] == 30 and catalogo.obtener_especie(as_rival[0]).evoluciona_a == &"",
		"El rival lleva 6 dinos y su inicial, del todo evolucionado, de as a nivel 30 (%s)" % [equipo])
	await _mantener(&"mover_abajo", 12)
	_tecla(&"mover_abajo", false)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence al rival")
	await _hasta_libre()
	comprobar(estado.bandera(&"rival_espejismo_hecho") and nivel.rival.casilla.y == nivel.SITIO_RIVAL.y,
		"El rival se queda cuidando la entrada (%s)" % nivel.rival.casilla)


## La gente habla del espejismo y cuenta la leyenda de Sekita.
func _gente() -> void:
	for datos: Array in [[Vector2i(11, 11), Vector2i.RIGHT, "figura"], [Vector2i(5, 9), Vector2i.RIGHT, "caos"],
			[Vector2i(26, 11), Vector2i.RIGHT, "brillan"], [Vector2i(14, 14), Vector2i.RIGHT, "fantasma"],
			[Vector2i(21, 4), Vector2i.RIGHT, "cima"]]:
		await _hablar_desde(datos[0], datos[1])
		comprobar(_texto().contains(datos[2]), "Desde %s se oye «%s» (%s)" % [datos[0], datos[2], _texto()])
		await _hasta_libre()


## Rufina cura bajo su toldo y apunta su sitio.
func _rufina() -> void:
	comprobar(nivel.rufina.accion.is_valid() and nivel.get_node_or_null("Puntos/JuntoRufina") != null, "Rufina cura y apunta su sitio")
	await _fisica(1)


## Por la boca de la cueva se vuelve a Ciudad Ceniza, junto a la cueva de los cristales.
func _vuelta() -> void:
	jugador.colocar(Vector2i(14, 17), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_CIUDAD and jugador.casilla == Vector2i(28, 9),
		"Se vuelve a Ciudad Ceniza junto a la cueva (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])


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
