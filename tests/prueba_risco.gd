extends PruebaNivel
## Hito 11 (Dino-dots 2): el Refugio del Risco (historia.md, escenas 4-6). De la Aldea Raíz se sube por el
## Sendero del Risco (2 entrenadores, hierba alta y un rincón de rocas) al refugio de Rufina y Harry, y de ahí
## a lo alto: Terrón guarda la Semilla Madre; vencido, llega Bellota y deciden plantarla juntos. Solo entonces
## la tribu del Cielo acepta combates: sus 2 guerreros y Aira, líder 3, que da la Pluma de viento.

const ESCENA_ALDEA: String = "res://scenes/niveles/aldea_raiz.tscn"
const ESCENA_SENDERO: String = "res://scenes/niveles/risco_sendero.tscn"
const ESCENA_REFUGIO: String = "res://scenes/niveles/refugio_risco.tscn"
const ESCENA_CIMA: String = "res://scenes/niveles/risco_cima.tscn"
const RUTA_PRUEBA: String = "user://prueba_risco.json"
const PASTOR: Vector2i = Vector2i(11, 14)
const VIGIA: Vector2i = Vector2i(25, 5)
const RUFINA: Vector2i = Vector2i(7, 13)
const HARRY: Vector2i = Vector2i(11, 14)
const NINO: Vector2i = Vector2i(18, 9)
const TERRAZA_HOMBRE: Vector2i = Vector2i(3, 14)
const TERRAZA_MUJER: Vector2i = Vector2i(12, 15)
const TERRON: Vector2i = Vector2i(10, 5)
const GUERRERO: Vector2i = Vector2i(17, 7)
const GUERRERA: Vector2i = Vector2i(21, 7)
const AIRA: Vector2i = Vector2i(26, 8)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 11
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "trofeo_hoja_roble"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _sendero()
	await _refugio()
	await _cima_antes()
	await _cima_terron()
	await _cima_aira()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	var pluma: StringName = Objetos.PLUMA_VIENTO
	comprobar(Objetos.es_clave(pluma) and Objetos.nombre(pluma) == "Pluma de viento", "La Pluma de viento es un objeto clave")
	var mochila: GDScript = load("res://scripts/ui/pantalla_mochila.gd")
	comprobar(pluma in mochila.CONTENIDO[mochila.Bolsillo.OBJETOS] and ResourceLoader.exists(mochila.RUTA_ICONO % pluma), "Va en OBJETOS y tiene icono")
	for mapa: String in ["risco_sendero", "refugio_risco", "risco_cima"]:
		comprobar(String(estado.ESCENARIOS.get(mapa, "")).begins_with("Ladera · "), "%s tiene nombre para Continuar" % mapa)
		comprobar(ResourceLoader.exists("res://assets/sprites/mapas/%s.png" % mapa), "%s tiene su mapa" % mapa)
	for fondo: String in ["risco", "aira"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/ui/combate_%s.png" % fondo), "Existe el fondo de combate %s" % fondo)
	var especies: Array = Salvajes.tabla("risco_sendero", Vector2i(5, 6)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"pterocatcher" in especies and &"brontopress" in especies, "En la hierba del sendero salen Pterocatcher y Brontopress")
	var rocas: Array = Salvajes.tabla("risco_sendero", Vector2i(22, 2)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"mamuthus" in rocas and not &"mamuthus" in especies, "El rincón de rocas esconde un Mamuthus")


func _sendero() -> void:
	var aldea: Node = (load(ESCENA_ALDEA) as PackedScene).instantiate()
	var este: Node = aldea.get_node("Salidas/SalidaEste")
	comprobar(este.destino == ESCENA_SENDERO and este.punto_destino == &"Oeste", "La aldea sale al Sendero del Risco")
	aldea.free()
	await _cargar_nivel(ESCENA_SENDERO)
	nivel.prob_encuentro = 0
	comprobar(nivel._zona() == "bosque" and nivel._escenario_combate() == "risco", "Música de la región y combates en el Risco")
	comprobar(nivel.en_hierba_alta(Vector2i(5, 6)) and nivel.en_hierba_alta(Vector2i(22, 12)) and not nivel.en_hierba_alta(Vector2i(16, 4)), "Hierba a los lados, no en el camino")
	var salidas: Dictionary = {}
	for s: Node in nivel.get_node("Salidas").get_children():
		salidas[s.destino] = s.punto_destino
	comprobar(salidas.get(ESCENA_ALDEA) == &"Este" and salidas.get(ESCENA_REFUGIO) == &"Sur", "El sendero une la aldea con el refugio")
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["Pastor", "Vigia"], "El pastor y la vigía vigilan el sendero")
	_hojas_y_retratos(["Pastor", "Vigia"])
	for casilla: Vector2i in [PASTOR, VIGIA]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "Lucha el entrenador de %s" % casilla)
		if pc != null:
			comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "…y el jugador gana")
	comprobar(estado.bandera(&"entrenador_risco_pastor") and estado.bandera(&"entrenador_risco_vigia"), "Los dos quedan vencidos")
	await _hablar_con(VIGIA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("cima"), "Después, la vigía habla de la cima (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func _refugio() -> void:
	await _cargar_nivel(ESCENA_REFUGIO)
	nivel.prob_encuentro = 0
	comprobar(nivel._escenario_combate() == "risco", "En el refugio también se lucha en el Risco")
	var salidas: Dictionary = {}
	for s: Node in nivel.get_node("Salidas").get_children():
		salidas[s.name] = [s.destino, s.punto_destino]
	comprobar(salidas.values().has([ESCENA_SENDERO, &"Norte"]) and salidas.values().has([ESCENA_CIMA, &"Sur"]), "Baja al sendero y sube a lo alto")
	var hondo: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(hondo.destino.ends_with("bosque_hondo_1.tscn") and not hondo.activa, "El paso al Bosque Hondo se abre al vencer a Aira")
	comprobar(nivel.rufina.accion.is_valid() and nivel.get_node_or_null("Puntos/JuntoRufina") != null, "Rufina cura y apunta su sitio")
	var vende: Array = nivel.ARTICULOS_HARRY.map(func(a: Dictionary) -> StringName: return a["id"])
	comprobar(Objetos.ANTIDOTO in vende and Objetos.AMBAR in vende, "Harry subió Ámbar y Antídotos")
	_hojas_y_retratos([])
	await _hablar_con(NINO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("coles"), "El niño cuenta lo de los nidos (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	# Rufina cura al equipo.
	estado.equipo[0].ps_actual = 1
	await _hablar_con(RUFINA)
	await _hasta_pregunta()
	await _responder(0)
	await _pasar_hasta(func() -> bool: return not dialogo.activo and not jugador.bloqueado and not transicion.ocupada, 1200)
	comprobar(estado.equipo[0].ps_actual == estado.equipo[0].ps_max(), "Rufina cura al equipo en el refugio")
	comprobar(estado.lugar_curacion == [ESCENA_REFUGIO, "JuntoRufina"], "…y el refugio queda como punto de curación")


func _cima_antes() -> void:
	await _cargar_nivel(ESCENA_CIMA)
	nivel.prob_encuentro = 0
	comprobar(nivel._escenario_combate() == "aira", "En lo alto se lucha en la repisa de Aira")
	comprobar(not nivel.bellota.visible, "Bellota aún no ha subido")
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["TerrazaHombre", "TerrazaMujer"], "Solo las Terrazas vigilan la subida")
	_hojas_y_retratos(["TerrazaHombre", "TerrazaMujer", "Terron", "Guerrero", "Guerrera", "Aira"])
	for casilla: Vector2i in [TERRAZA_MUJER, TERRAZA_HOMBRE]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "La Terraza de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	for casilla: Vector2i in [GUERRERO, AIRA]:
		await _hablar_con(casilla)
		await _hasta_ultimo_texto()
		comprobar(_texto_dialogo().contains("posarse"), "Con los nidos plantados, %s no lucha (%s)" % [casilla, _texto_dialogo()])
		await _cerrar_dialogo()
	comprobar(nivel.get_node_or_null("PantallaCombate") == null, "…y no empieza ningún combate")


func _cima_terron() -> void:
	var pc: Node = await _empezar_combate(TERRON)
	comprobar(pc != null, "Terrón lucha por la Semilla")
	if pc == null:
		return
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["minmetal 13", "saberbeast 14"], "Terrón: Minmetal 13 y SaberBeast 14")
	comprobar(pc.motor.textos_entre_dinos.get(1, []).size() == 2, "Antes de SaberBeast, Terrón habla")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores", true)
	comprobar(not resultados.is_empty() and resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Terrón")
	# Llega Bellota, sube entre los bancales y deciden plantarla juntos.
	var dijo: Array[String] = []
	for i: int in 6000:
		if estado.bandera(&"semilla_juntos") and not jugador.bloqueado:
			break
		if dialogo.activo:
			var texto: String = _texto_dialogo()
			if dijo.is_empty() or dijo.back() != texto:
				dijo.append(texto)
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
	comprobar(estado.bandera(&"semilla_juntos"), "Bellota y Terrón deciden plantarla juntos")
	comprobar(nivel.bellota.visible and nivel.bellota.casilla == nivel.CASILLA_BELLOTA, "Bellota llega junto a la Semilla (%s)" % nivel.bellota.casilla)
	comprobar(dijo.any(func(t: String) -> bool: return t.contains("en medio")) and dijo.any(func(t: String) -> bool: return t.contains("nidos")), "Se oye el trato y que los nidos quedan libres")
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	comprobar("Guerrero" in vigilan and "Guerrera" in vigilan, "Ahora los guerreros del Cielo vigilan")
	await _cargar_nivel(ESCENA_CIMA)
	nivel.prob_encuentro = 0
	comprobar(nivel.bellota.visible and nivel.bellota.casilla == nivel.CASILLA_BELLOTA, "Al volver, Bellota sigue junto a la Semilla")
	await _hablar_con(TERRON)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("cavo"), "Después, Terrón ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func _cima_aira() -> void:
	await _hablar_con(AIRA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("guerreros"), "Aira no lucha antes que sus guerreros (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	for casilla: Vector2i in [GUERRERO, GUERRERA]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "El guerrero de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	comprobar(nivel.guerreros_vencidos(), "El jugador vence a los dos guerreros")
	var monedas: int = estado.monedas
	var pc: Node = await _empezar_combate(AIRA)
	comprobar(pc != null, "Aira lucha")
	if pc == null:
		return
	comprobar(pc.motor.modo_ia == "lider", "Aira lucha como líder")
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["pterocatcher 13", "hieratorei 14", "quetzalodon 15"], "Pterocatcher 13, Hieratorei 14 y Quetzalodon 15")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Aira")
	await _pasar_hasta(func() -> bool: return not jugador.bloqueado and estado.bandera(&"trofeo_pluma_viento"), 1200)
	comprobar(estado.cantidad_objeto(Objetos.PLUMA_VIENTO) == 1, "Aira da la Pluma de viento")
	comprobar(estado.monedas - monedas >= Balance.MONEDAS_LIDER, "…y paga como líder")
	comprobar(estado.ultimo_rival == "Aira", "Continuar cuenta que venció a Aira")
	await _hablar_con(AIRA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("levantas"), "Después, Aira ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.PLUMA_VIENTO) == 1, "…ni da otra pluma")
	await _cargar_nivel(ESCENA_REFUGIO)
	await _hablar_con(NINO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("vuelven"), "En el refugio, el niño celebra que los voladores vuelven (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


## Como un jugador que vuelve a pulsar: si la pulsación cae en un cuadro sin paso de física, Godot no la
## cuenta como "recién pulsada" (pasa a veces en el mapa HD más pesado) y no se abre nada.
func _hablar_con(npc: Vector2i) -> void:
	for intento: int in 3:
		await super(npc)
		if dialogo.activo or jugador.bloqueado or nivel.get_node_or_null("PantallaCombate") != null:
			return


## Cada NPC tiene su hoja; los que luchan, su retrato de combate.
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


func _pasar_hasta(condicion: Callable, maximo: int) -> void:
	for i: int in maximo:
		if condicion.call():
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
