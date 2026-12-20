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


## El tipo raro vuelve, frente a la cueva del jugador.
func _tipo_raro() -> void:
	estado.punto_entrada = &"Cueva"
	await _cargar_nivel(ESCENA_VELECIUM)
	var tipo_raro: Node = nivel.get_node("Entidades/TipoRaro")
	comprobar(tipo_raro.visible, "El tipo raro está en Velecium")
	jugador.colocar(tipo_raro.casilla + Vector2i.UP, Vector2i.DOWN)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(6)
	var texto: String = ""
	for i: int in 12:
		texto += _texto_dialogo() + " "
		await _tocar(&"aceptar")
		await _fisica(8)
	comprobar(texto.contains("Me faltan cinco"), "El tipo raro cuenta lo que le falta")
	await _hasta_libre()


func _hasta_libre() -> void:
	for i: int in 9000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
