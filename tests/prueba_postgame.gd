extends PruebaNivel
## Hito 35 (Dino-dots 2): el postgame (historia.md, capítulo 6, escena 5). Tras ver un final, el protagonista y su
## madre visten la ropa de Espejismo. Vencido Sekita, cada líder acepta revancha con su equipo en su última
## evolución y a nivel 30 (monedas, sin trofeo), el rival se queda en Pueblo Espejismo para retarlo cuando se
## quiera y el tipo raro vuelve a Velecium, frente a la cueva del jugador.

const ESCENA_RISCO: String = "res://scenes/niveles/risco_cima.tscn"
const ESCENA_PUEBLO: String = "res://scenes/niveles/pueblo_espejismo.tscn"
const ESCENA_VELECIUM: String = "res://scenes/niveles/velecium.tscn"
const ESCENA_CUEVA: String = "res://scenes/niveles/velecium_cueva.tscn"
const RUTA_PRUEBA: String = "user://prueba_postgame.json"
const AIRA: Vector2i = Vector2i(26, 8)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 35
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	estado.equipo[0].nivel = 30
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "tipo_raro_velecium", "mapa_de_madre", "habilidad_volar",
			"lider_lumbre_vencida", "senales_de_humo_vistas", "vuelta_a_casa", "espejismo_alcanzado", "rival_espejismo_hecho",
			"semilla_juntos", "lider_aira_vencida", "trofeo_pluma_viento", "sekita_vencido", "final_visto"]:
		estado.poner_bandera(StringName(bandera))
	_datos()
	await _trajes()
	await _revancha_lider()
	await _revancha_rival()
	await _tipo_raro()
	await _legendarios()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for hoja: String in ["jugador_espejismo", "jugadora_espejismo", "madre_espejismo", "jugador_espejismo_reacciones",
			"jugadora_espejismo_reacciones"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/personajes/%s.png" % hoja), "Existe %s" % hoja)
	var nivel_dd2: GDScript = load("res://scripts/niveles/nivel_dd2.gd")
	var equipo: Array = nivel_dd2.equipo_revancha([[&"pterocatcher", 13], [&"hieratorei", 14]])
	var catalogo: Node = autoload("Catalogo")
	comprobar(equipo.all(func(par: Array) -> bool: return par[1] == 30 and not catalogo.obtener_especie(par[0]).evoluciona()),
		"La revancha va en la última evolución y a nivel 30 (%s)" % [equipo])


## Con el final visto, la chica y su madre llevan la ropa de Espejismo.
func _trajes() -> void:
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_CUEVA)
	comprobar(jugador.sprite.texture.resource_path.contains("jugadora_espejismo")
		or String(jugador.sprite.texture.get_meta(&"ruta", "")).contains("jugadora_espejismo"),
		"La jugadora va con la ropa de Espejismo")
	var madre: Node = nivel.get_node("Entidades/Madre")
	comprobar(madre.textura.resource_path.contains("madre_espejismo"), "La madre va con la ropa de Espejismo")
	await _hablar_con(madre.casilla)
	var texto: String = _texto_dialogo()
	comprobar(texto.contains("Espejismo"), "La madre comenta la ropa nueva (%s)" % texto)
	await _hasta_libre()
	var hoja: Texture2D = load("res://scripts/niveles/vuelo.gd").hoja()
	comprobar(hoja != null, "Hay hoja de vuelo")


## Aira: "Lo dejaste allá arriba…", "¿Revancha?" y el combate con su equipo evolucionado; da monedas, no trofeo.
func _revancha_lider() -> void:
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_RISCO)
	nivel.prob_encuentro = 0
	_fuerza(true)
	var antes: int = estado.monedas
	jugador.colocar(AIRA + Vector2i.LEFT, Vector2i.RIGHT)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)
	comprobar(_texto_dialogo().contains("allá arriba"), "Aira sabe que los premios se quedaron en la cima")
	await _hasta_pregunta()
	comprobar(_texto_dialogo().contains("Revancha"), "Aira ofrece la revancha")
	await _responder(0)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se gana la revancha")
	await _hasta_libre()
	comprobar(estado.monedas > antes and estado.cantidad_objeto(Objetos.PLUMA_VIENTO) == 0,
		"La revancha da monedas, pero no trofeo (%d → %d)" % [antes, estado.monedas])
	nivel.resultados_entrenadores.clear()
	jugador.colocar(AIRA + Vector2i.LEFT, Vector2i.RIGHT)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _hasta_pregunta()
	comprobar(_texto_dialogo().contains("Revancha"), "La revancha se puede repetir")
	await _responder(1)
	await _hasta_libre()
	comprobar(nivel.resultados_entrenadores.is_empty(), "Si se dice que no, no hay combate")


## El rival se queda en Pueblo Espejismo y acepta otra, todos a nivel 30.
func _revancha_rival() -> void:
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_PUEBLO)
	nivel.prob_encuentro = 0
	_fuerza(true)
	var rival: Node = nivel.rival
	jugador.colocar(rival.casilla + Vector2i.LEFT, Vector2i.RIGHT)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _hasta_pregunta()
	comprobar(_texto_dialogo().contains("nivel 30"), "El rival ofrece otra, a nivel 30")
	await _responder(0)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se gana al rival otra vez")
	await _hasta_libre()
	comprobar(not jugador.bloqueado, "El jugador queda libre")


## Hito 36: al empezar el postgame el tipo raro sale solo a contar lo que le falta y se va a la tienda; allí, junto al
## profesor, enseña ataques. El profesor evalúa la Dinorecorder.
func _tipo_raro() -> void:
	estado.punto_entrada = &"Cueva"
	await _cargar_nivel(ESCENA_VELECIUM)
	var tipo_raro: Node = nivel.get_node("Entidades/TipoRaro")
	comprobar(tipo_raro.visible, "El tipo raro está en Velecium")
	# Lejos de la cueva, como al volver volando o por el sur: llega corriendo y se le ve mientras habla.
	jugador.colocar(Vector2i(14, 15), Vector2i.UP)
	var texto: String = ""
	await _esperar(func() -> bool: return dialogo.activo, 900)
	await _fisica(24)
	comprobar((tipo_raro.casilla - jugador.casilla).length() == 1.0, "Llega corriendo hasta el jugador (%s)" % tipo_raro.casilla)
	var en_pantalla: Vector2 = tipo_raro.get_global_transform_with_canvas().origin
	comprobar(Rect2(8, 8, 224, 97).has_point(en_pantalla), "Se ve al que habla, por encima de la caja de texto %s" % en_pantalla)
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/raro.png")
	for i: int in 600:
		if dialogo.activo:
			texto += _texto_dialogo() + " "
			await _tocar(&"aceptar")
			await _fisica(8)
		else:
			await process_frame
		if estado.bandera(&"tipo_raro_postgame") and not dialogo.activo:
			break
	comprobar(texto.contains("Me faltan cinco"), "El tipo raro cuenta solo lo que le falta")
	await _fisica(120)
	comprobar(not is_instance_valid(tipo_raro) or not tipo_raro.visible, "Después se va a la tienda")
	await _cargar_nivel(ESCENA_VELECIUM)
	tipo_raro = nivel.get_node_or_null("Entidades/TipoRaro")
	comprobar(tipo_raro == null or not tipo_raro.visible, "El aviso sale una sola vez")

	estado.poner_bandera(&"entrenador_oasis_tipo_raro")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel("res://scenes/niveles/velecium_tienda.tscn")
	tipo_raro = nivel.get_node("Entidades/TipoRaro")
	comprobar(tipo_raro.visible and tipo_raro.casilla == Vector2i(11, 4), "En la tienda, junto al profesor")
	var dino: Variant = estado.equipo[0]
	var tutor: GDScript = load("res://scripts/ui/pantalla_tutor.gd")
	var linea: Array = tutor.ataques_de_linea(dino)
	comprobar(not linea.is_empty() and linea.all(func(m: Variant) -> bool: return not dino.sabe(m)),
			"La lista trae ataques de la línea que no sabe")
	while dino.ataques.size() < 4:
		dino.aprender(linea.pop_back())
	jugador.colocar(tipo_raro.casilla + Vector2i.DOWN, Vector2i.UP)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(8)
	texto = _texto_dialogo()
	comprobar(texto.contains("le enseño a moverse"), "El tipo raro ofrece enseñar")
	await _tocar(&"aceptar")
	await _fisica(10)
	await _tocar(&"aceptar")
	await _fisica(10)
	var pantalla: Node = get_first_node_in_group(&"pantalla_aprender")
	comprobar(pantalla != null and pantalla.get_script() == tutor, "Sale la lista de ataques del tipo raro")
	await _tocar(&"aceptar")
	await _fisica(20)
	comprobar(_texto_dialogo().contains("qué movimiento olvidamos"), "Pregunta qué movimiento olvidar")
	var nuevo: Variant = linea[0]
	await _tocar(&"aceptar")
	await _fisica(10)
	await _tocar(&"aceptar")
	await _fisica(20)
	await _hasta_libre()
	comprobar(dino.sabe(nuevo) and dino.ataques.size() == 4, "Aprende el ataque y olvida otro")

	var farmsworth: Node = nivel.get_node("Entidades/Farmsworth")
	jugador.colocar(farmsworth.casilla + Vector2i.DOWN, Vector2i.UP)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(8)
	comprobar(_texto_dialogo().contains("Llevas %d de" % estado.dinos_capturados.size()), "Farmsworth evalúa la Dinorecorder")
	await _hasta_libre()


## Hito 37: con un legendario en la Dinorecorder, Farmsworth grita y el rival viene a pedir verlo; con él en el
## equipo, al volver a Velecium el rival reta a un combate para verlo. Una sola vez por legendario.
func _legendarios() -> void:
	estado.anotar_capturado(&"lavasuchus")
	var farmsworth: Node = nivel.get_node("Entidades/Farmsworth")
	jugador.colocar(farmsworth.casilla + Vector2i.DOWN, Vector2i.UP)
	await _fisica(2)
	await _tocar(&"aceptar")
	var texto: String = await _leer_hasta_libre()
	comprobar(texto.contains("LEGENDARIO") and texto.contains("LAVASUCHUS"), "Farmsworth grita al ver un legendario en la Dinorecorder")
	comprobar(estado.bandera(&"farmsworth_grito_lavasuchus"), "…una sola vez")
	comprobar(not nivel.get_node("Entidades/Rival").visible, "El rival viene, pide verlo y se va")
	await _tocar(&"aceptar")
	texto = await _leer_hasta_libre()
	comprobar(not texto.contains("LEGENDARIO"), "La segunda vez ya no grita")

	estado.equipo.append(estado.crear_dino(&"lavasuchus", 30))
	estado.punto_entrada = &"Cueva"
	await _cargar_nivel(ESCENA_VELECIUM)
	nivel.prob_encuentro = 0
	await _esperar(func() -> bool: return dialogo.activo, 600)
	comprobar(nivel.get_node_or_null("Entidades/Rival") != null, "En Velecium, el rival aparece a ver el legendario")
	comprobar(_texto_dialogo() != "", "…y habla (%s)" % _texto_dialogo())
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Reta a un combate y se le gana")
	await _hasta_libre()
	comprobar(estado.bandera(&"rival_vio_lavasuchus"), "El rival ya vio el Lavasuchus")
	await _fisica(40)
	comprobar(nivel.get_node_or_null("Entidades/Rival") == null, "Después se va")
	await _cargar_nivel(ESCENA_VELECIUM)
	await _fisica(120)
	comprobar(nivel.get_node_or_null("Entidades/Rival") == null and not dialogo.activo, "Con el mismo legendario no vuelve a retar")

	# Con otro legendario: en Velecium ya no viene; espera en Pueblo Espejismo, dice «¿otro?» y reta otra vez.
	estado.equipo.append(estado.crear_dino(&"silvatherium", 30))
	await _cargar_nivel(ESCENA_VELECIUM)
	await _fisica(120)
	comprobar(nivel.get_node_or_null("Entidades/Rival") == null and not dialogo.activo, "Con el segundo legendario el rival ya no va a Velecium")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_PUEBLO)
	nivel.prob_encuentro = 0
	await _esperar(func() -> bool: return dialogo.activo, 600)
	comprobar(_texto_dialogo().contains("SILVATHERIUM"), "En Pueblo Espejismo el rival ve el legendario nuevo (%s)" % _texto_dialogo())
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "…y reta otra vez")
	await _hasta_libre()
	comprobar(estado.bandera(&"rival_vio_silvatherium"), "El rival ya vio el Silvatherium")
	await _cargar_nivel(ESCENA_PUEBLO)
	await _fisica(120)
	comprobar(not dialogo.activo and not jugador.bloqueado, "Sin legendarios nuevos no vuelve a retar al llegar")


func _leer_hasta_libre() -> String:
	var texto: String = ""
	for i: int in 9000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			texto += _texto_dialogo() + " "
			await _tocar(&"aceptar")
			await _fisica(6)
		await process_frame
	await _fisica(4)
	return texto


func _hasta_libre() -> void:
	for i: int in 9000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
