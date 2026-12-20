extends PruebaNivel
## Hito 26 (Dino-dots 2): Risco de las Fumarolas (historia.md, capítulo 5, escena 4; mundo.md 12, mapa 3). Se sube
## desde la escalera de arriba de las Termas y se llega por el camino de abajo. Tres entrenadores vigilan la subida;
## Céfira, arriba en la meseta, lucha solo si se lo pides y regala una Raíz vigorosa. Los voladores juegan en el
## aire de las fumarolas. Arriba a la derecha, Ciudad Ceniza.

const ESCENA_TERMAS: String = "res://scenes/niveles/termas_del_vapor.tscn"
const ESCENA_RISCO: String = "res://scenes/niveles/risco_fumarolas.tscn"
const RUTA_PRUEBA: String = "user://prueba_risco_fumarolas.json"
const CEFIRA: Vector2i = Vector2i(9, 4)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 26
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"mozza")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_oxido_vencido", "termas_alcanzadas", "termas_abiertas"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _entrenadores()
	await _cefira()
	await _voladores()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("risco_fumarolas", "")).begins_with("Volcanes · "), "El Risco tiene nombre para Continuar")
	for imagen: String in ["mapas/risco_fumarolas", "ui/combate_fumarolas", "ui/objetos/raiz_vigorosa",
			"personajes/domador_del_viento", "personajes/vigia_fumarolas", "personajes/banista_risco", "personajes/cefira",
			"personajes/retratos/domador_del_viento", "personajes/retratos/vigia_fumarolas",
			"personajes/retratos/banista_risco", "personajes/retratos/cefira"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var lejos: Array = _especies(Vector2i(10, 11))
	var junto: Array = _especies(Vector2i(8, 11))
	comprobar(&"hieratorei" in lejos and &"titanis" in lejos and &"dracobeast" in lejos and not &"argelenken" in lejos,
		"En la hierba del Risco salen Hieratorei, Titanis y Dracobeast (%s)" % [lejos])
	comprobar(&"argelenken" in junto and &"argelenken" in _especies(Vector2i(22, 16)),
		"Pegado a las fumarolas, además, el Argelenken (%s)" % [junto])
	# La Raíz vigorosa: en la mochila de curas, en combate y en la tienda de Harry desde el 5.º líder.
	var bolsillos: Array = load("res://scripts/ui/pantalla_mochila.gd").CONTENIDO
	comprobar(Objetos.RAIZ_VIGOROSA in Objetos.EN_COMBATE and Objetos.RAIZ_VIGOROSA in bolsillos[0],
		"La Raíz vigorosa va en el bolsillo de curas y se usa en combate")
	for id: StringName in [Objetos.SOL_ARENA, Objetos.MARTILLO_OBSIDIANA]:
		comprobar(id in bolsillos[2], "El trofeo %s se ve en el bolsillo de objetos" % id)
	var termas: GDScript = load("res://scripts/niveles/termas_del_vapor.gd")
	comprobar(termas.ARTICULOS_HARRY.any(func(a: Dictionary) -> bool: return a["id"] == Objetos.RAIZ_VIGOROSA),
		"Harry vende la Raíz vigorosa en las Termas")
	var dino: DinoInstancia = estado.equipo[0]
	comprobar(not Objetos.sirve(Objetos.RAIZ_VIGOROSA, dino), "Con los PA llenos, la Raíz no sirve")
	for i: int in dino.pa_actuales.size():
		dino.pa_actuales[i] = 0
	comprobar(Objetos.sirve(Objetos.RAIZ_VIGOROSA, dino), "Si faltan PA, sí")
	dino.restaurar_todos_pa()
	comprobar(not dino.faltan_pa(), "La Raíz llena los PA de todos los ataques")


## Desde la escalera de arriba de las Termas se llega por el camino de abajo del Risco.
func _llegada() -> void:
	estado.punto_entrada = &"Norte"
	await _cargar_nivel(ESCENA_TERMAS)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(27, 1), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_RISCO and jugador.casilla == Vector2i(4, 18),
		"De las Termas se sube al Risco y se llega por abajo (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"risco_alcanzado"), "Queda apuntado que se llegó al Risco")
	nivel.prob_encuentro = 0
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_TERMAS and sur.punto_destino == &"Norte", "Por abajo se vuelve a las Termas, por su escalera")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.activa and norte.destino == "res://scenes/niveles/ciudad_ceniza.tscn" and norte.punto_destino == &"Sur",
		"Arriba se sube a Ciudad Ceniza y se llega por abajo")
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)


func _entrenadores() -> void:
	for datos: Array in [[Vector2i(18, 13), Vector2i.RIGHT, &"risco_vigia"], [Vector2i(24, 8), Vector2i.RIGHT, &"risco_domador"],
			[Vector2i(24, 15), Vector2i.RIGHT, &"risco_banista"]]:
		await _hablar_desde(datos[0], datos[1])
		comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA],
			"Se vence a %s" % datos[2])
		comprobar(estado.bandera(datos[2]), "Queda apuntado %s" % datos[2])
		await _hasta_libre()


## Céfira solo lucha si se lo pides; al perder, regala la Raíz vigorosa.
func _cefira() -> void:
	await _hablar_con(CEFIRA)
	comprobar(_texto().contains("aire caliente"), "Céfira habla de las corrientes (%s)" % _texto_dialogo())
	await _hasta_pregunta()
	await _responder(1)
	comprobar(_texto().contains("Cuando quieras"), "Si no se quiere, no lucha (%s)" % _texto_dialogo())
	await _hasta_libre()
	comprobar(not estado.bandera(&"risco_cefira_vencida"), "Sin pelear, sigue sin vencer")
	var antes: int = estado.cantidad_objeto(Objetos.RAIZ_VIGOROSA)
	await _hablar_con(CEFIRA)
	await _hasta_pregunta()
	await _responder(0)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence a Céfira")
	await _hasta_libre()
	comprobar(estado.cantidad_objeto(Objetos.RAIZ_VIGOROSA) == antes + 1, "Céfira regala una Raíz vigorosa")
	await _hablar_con(CEFIRA)
	await _hasta_ultimo_texto()
	comprobar(_texto().contains("montaña helada"), "Después, mira el paisaje (%s)" % _texto_dialogo())
	await _hasta_libre()
	comprobar(estado.cantidad_objeto(Objetos.RAIZ_VIGOROSA) == antes + 1, "La Raíz se regala una sola vez")


## Los voladores suben con el aire de las fumarolas.
func _voladores() -> void:
	comprobar(nivel.voladores.size() == 3, "Hay voladores en las corrientes")
	var antes: Vector2 = nivel.voladores[0].position
	await _fisica(60)
	comprobar(nivel.voladores[0].position != antes, "Se mueven con el aire")


func _especies(casilla: Vector2i) -> Array:
	return Salvajes.tabla("risco_fumarolas", casilla).map(func(e: Dictionary) -> StringName: return e["especie"])


func _texto() -> String:
	return _texto_dialogo().replace("\n", " ")


func _hasta_libre() -> void:
	for i: int in 6000:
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
