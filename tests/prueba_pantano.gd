extends PruebaNivel
## Hito 16 (Dino-dots 2): Pantano Relámpago (historia.md, capítulo 3, escenas 5-7; mundo.md 10, mapa 4). Se llega
## montado desde el Río Grande. A oscuras: solo brilla el escenario de los Estruendo y el jugador ve a su
## alrededor. Bombo no lucha antes que Matraca y Pandero; vencido, replantan los hongos y el pantano se ilumina.
## Entonces vigilan los 2 guerreros de la Tormenta y, vencidos, Centella (líder 5) da el Rayo de ámbar. Después,
## el concierto: todos vuelven a su sitio al acabar.

const ESCENA_RIO: String = "res://scenes/niveles/rio_grande.tscn"
const ESCENA_PANTANO: String = "res://scenes/niveles/pantano_relampago.tscn"
const ESCENA_BOCA: String = "res://scenes/niveles/boca_gran_lago.tscn"
const RUTA_PRUEBA: String = "user://prueba_pantano.json"
const MATRACA: Vector2i = Vector2i(21, 14)
const PANDERO: Vector2i = Vector2i(22, 16)
const BOMBO: Vector2i = Vector2i(24, 14)
const CAZADOR: Vector2i = Vector2i(13, 13)
const VECINA: Vector2i = Vector2i(4, 9)
const CENTELLA: Vector2i = Vector2i(22, 6)
const GUERRERO: Vector2i = Vector2i(16, 8)
const GUERRERA: Vector2i = Vector2i(20, 9)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 16
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.equipo.append(estado.crear_dino(&"dunkletipus", 18))
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "trofeo_hoja_roble", "banda_terron_vencido",
			"semilla_juntos", "lider_aira_vencida", "trofeo_pluma_viento", "semilla_plantada", "rival_puerto_hecho",
			"estruendo_se_fue", "lider_caudal_vencido", "trofeo_escama_rio", "habilidad_montar_acuatico"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _a_oscuras()
	await _estruendo()
	await _centella()
	await _volver()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for mapa: String in ["pantano_relampago", "pantano_carpa_rufina", "pantano_carpa_harry"]:
		comprobar(String(estado.ESCENARIOS.get(mapa, "")).begins_with("Ríos · "), "%s tiene nombre para Continuar" % mapa)
	for imagen: String in ["mapas/pantano_relampago", "mapas/pantano_relampago_luz", "mapas/pantano_relampago_hongos",
			"ui/objetos/rayo_ambar", "ui/combate_pantano", "ui/combate_centella"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	comprobar(Objetos.DATOS[Objetos.RAYO_AMBAR].get("clave", false) and Objetos.RAYO_AMBAR in Objetos.ORDEN, "El Rayo de ámbar es un objeto clave")
	for tabla: String in ["pantano_relampago", "pantano_relampago_agua"]:
		for entrada: Dictionary in Salvajes.tabla(tabla, Vector2i.ZERO):
			comprobar(autoload("Catalogo").obtener_especie(entrada["especie"]) != null and entrada["min"] >= 18 and entrada["max"] <= 21,
				"%s: %s existe y sale entre 18 y 21" % [tabla, entrada["especie"]])
	var juncos: Array = Salvajes.tabla("pantano_relampago", Vector2i.ZERO).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"lambeaurorus" in juncos and &"glacitaurus" in juncos, "En los juncos salen, raros, Lambeaurorus y Glacitaurus")


## Del Río Grande se baja a la Boca del Gran Lago, y de ella por el agua al canal del pantano, ya
## montado; por el mismo canal se vuelve a la Boca.
func _llegada() -> void:
	await _cargar_nivel(ESCENA_RIO)
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_BOCA and sur.punto_destino == &"Norte", "El Río Grande baja a la Boca del Gran Lago")
	await _cargar_nivel(ESCENA_BOCA)
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.destino == ESCENA_PANTANO and este.punto_destino == &"Rio", "La Boca desemboca en el pantano")
	estado.punto_entrada = &"Rio"
	await _cargar_nivel(ESCENA_PANTANO)
	nivel.prob_encuentro = 0
	comprobar(jugador.casilla == Vector2i(1, 9) and jugador.montado, "Se llega montado por el canal (%s)" % jugador.casilla)
	var oeste: Node = nivel.get_node("Salidas/SalidaOeste2")
	comprobar(oeste.destino == ESCENA_BOCA and oeste.punto_destino == &"Este", "…y por el canal se vuelve a la Boca")
	comprobar(nivel.get_node("Salidas/SalidaSur").destino.ends_with("dunas_blancas.tscn"), "La orilla del sur baja a las Dunas Blancas")
	await _caminar(Vector2i.RIGHT)
	await _caminar(Vector2i.RIGHT)
	comprobar(jugador.casilla == Vector2i(3, 9) and not jugador.montado, "En el muelle se baja del dino")
	var pasarela: bool = true
	for casilla: Vector2i in [Vector2i(6, 10), Vector2i(10, 11), Vector2i(12, 12), Vector2i(16, 12), Vector2i(19, 14), Vector2i(17, 9),
			Vector2i(21, 7), Vector2i(10, 15), Vector2i(8, 18)]:
		pasarela = pasarela and jugador.casilla_libre(casilla)
	comprobar(pasarela, "Las pasarelas llevan al escenario, a la cabaña de Centella y a la orilla de abajo")
	comprobar(nivel.en_agua(Vector2i(16, 18)) and not jugador.casilla_libre(Vector2i(16, 18)), "El agua no se pisa a pie")


func _a_oscuras() -> void:
	comprobar(nivel.oscuridad.color == nivel.COLOR_OSCURO and nivel.luz_jugador != null and nivel.luces.size() == 3,
		"A oscuras: el jugador ve a su alrededor y solo brilla el escenario")
	comprobar(not nivel.guerrero.visible and not nivel.guerrera.visible, "Los guerreros no están mientras esté a oscuras")
	comprobar(nivel._escenario_combate() == "pantano", "Se lucha con el fondo del pantano")
	await _hablar_con(VECINA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Dónde estoy"), "La vecina está perdida (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_con(CENTELLA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("a oscuras"), "Centella no lucha a oscuras (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func _estruendo() -> void:
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["Cazador", "Matraca", "Pandero"], "Vigilan Matraca, Pandero y el cazador (%s)" % [vigilan])
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in ["Matraca", "Pandero", "Bombo", "Cazador", "Centella", "Guerrero", "Guerrera"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	await _hablar_con(BOMBO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Matraca y Pandero"), "Bombo no lucha antes que Matraca y Pandero (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	# Matraca te ve al llegar a la entrada del escenario (19,14), viene a retarte y, vencido, vuelve a su sitio:
	# si se quedara en (20,14) taparía el único paso a la tarima.
	jugador.colocar(Vector2i(18, 13), Vector2i.RIGHT)
	await _caminar(Vector2i.RIGHT)
	await _caminar(Vector2i.DOWN)
	var pc_vista: Node = null
	for i: int in 900:
		pc_vista = nivel.get_node_or_null("PantallaCombate")
		if pc_vista != null and pc_vista.motor != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	comprobar(pc_vista != null and pc_vista.motor != null, "Matraca te ve en la entrada del escenario y te reta")
	if pc_vista != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _esperar(func() -> bool: return not jugador.bloqueado and nivel.get_node("Entidades/Matraca").casilla == MATRACA)
	comprobar(nivel.get_node("Entidades/Matraca").casilla == MATRACA and jugador.casilla_libre(Vector2i(20, 14)),
		"…y vencido vuelve a su sitio: la entrada a la tarima queda libre (%s)" % nivel.get_node("Entidades/Matraca").casilla)
	for casilla: Vector2i in [PANDERO, CAZADOR]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "Lucha el de %s" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	var pc: Node = await _empezar_combate(BOMBO)
	comprobar(pc != null, "Bombo lucha")
	if pc == null:
		return
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["ictiorey 19", "ferroboa 20"], "Bombo: Ictiorey 19 y Ferroboa 20")
	comprobar(pc.motor.textos_entre_dinos.get(1, []).size() == 2, "Antes de Ferroboa, «¡¡Que se apaguen las luces!!»")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores", true)
	comprobar(not resultados.is_empty() and resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Bombo")
	var dijo: Array[String] = []
	for i: int in 6000:
		if estado.bandera(nivel.BANDERA_LUZ) and not jugador.bloqueado:
			break
		if dialogo.activo:
			var texto: String = _texto_dialogo()
			if dijo.is_empty() or dijo.back() != texto:
				dijo.append(texto)
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
	comprobar(estado.bandera(nivel.BANDERA_LUZ), "Los Estruendo replantan los hongos")
	comprobar(_dijo(dijo, "nadie encuentra el camino") and _dijo(dijo, "verde y azul"),
		"Bombo lo entiende y el pantano se ilumina")
	comprobar(nivel.luces.is_empty() and nivel.luz_jugador == null and nivel.oscuridad.color == nivel.COLOR_NOCHE and nivel.hongos != null,
		"Se apagan los focos y brillan los hongos")
	comprobar(TexturaHD.ruta_de(nivel.get_node("Fondo").texture) == nivel.RUTA_LUZ, "El dibujo pasa al pantano con luz")
	comprobar(nivel.guerrero.visible and nivel.guerrera.visible, "Salen los guerreros de Centella")
	var ahora: Array = nivel.vigias.keys().filter(func(n: Node) -> bool: return n.visible).map(func(n: Node) -> String: return n.name)
	comprobar("Guerrero" in ahora and "Guerrera" in ahora, "Los guerreros vigilan (%s)" % [ahora])


func _centella() -> void:
	await _hablar_con(CENTELLA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("guerreros"), "Centella no lucha antes que sus guerreros (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	for casilla: Vector2i in [GUERRERO, GUERRERA]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "El guerrero de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	comprobar(nivel.guerreros_vencidos(), "El jugador vence a los dos guerreros")
	_fuerza(true)   # al subir de nivel, las estadísticas vuelven a las de verdad
	var monedas: int = estado.monedas
	var pc: Node = await _empezar_combate(CENTELLA)
	comprobar(pc != null, "Centella lucha")
	if pc == null:
		return
	comprobar(nivel._escenario_combate() == "centella", "Delante de su cabaña se lucha con los relámpagos")
	comprobar(pc.motor.modo_ia == "lider", "Centella lucha como líder")
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel])
		== ["fulgopetauro 19", "gigactopus 20", "uthabite 20", "tormentoboa 21"], "Fulgopetauro 19, Gigactopus 20, Uthabite 20 y Tormentoboa 21")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores", true)
	comprobar(not resultados.is_empty() and resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Centella")
	var dijo: Array[String] = []
	for i: int in 8000:
		if estado.bandera(nivel.BANDERA_CONCIERTO) and not jugador.bloqueado:
			break
		if dialogo.activo:
			var texto: String = _texto_dialogo()
			if dijo.is_empty() or dijo.back() != texto:
				dijo.append(texto)
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
	comprobar(estado.cantidad_objeto(Objetos.RAYO_AMBAR) == 1, "Centella da el Rayo de ámbar")
	comprobar(estado.monedas - monedas >= Balance.MONEDAS_LIDER, "…y paga como líder")
	comprobar(estado.ultimo_rival == "Centella", "Continuar cuenta que venció a Centella")
	comprobar(_dijo(dijo, "zumba"), "La piedrita del rayo zumba")
	comprobar(estado.bandera(nivel.BANDERA_CONCIERTO) and _dijo(dijo, "va por ti")
		and _dijo(dijo, "Y corriente"), "El concierto: Bombo saluda y el jugador responde")
	comprobar(nivel.centella.casilla == CENTELLA and nivel.get_node_or_null("Ritmo") == null and jugador.casilla != nivel.SITIO_JUGADOR_CONCIERTO,
		"Al acabar el concierto, cada uno vuelve a su sitio")
	await _hablar_con(CENTELLA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("arena"), "Después, Centella ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.RAYO_AMBAR) == 1, "…ni da otro rayo")


## Al volver al mapa, el pantano sigue con luz y los guerreros en su sitio.
func _volver() -> void:
	estado.punto_entrada = &"Rio"
	await _cargar_nivel(ESCENA_PANTANO)
	comprobar(nivel.luces.is_empty() and nivel.hongos != null and nivel.guerrero.visible, "Al volver, el pantano sigue iluminado")
	await _hablar_con(VECINA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("camino"), "La vecina ya encuentra el camino (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func _caminar(direccion: Vector2i) -> void:
	var accion: StringName = {Vector2i.UP: &"mover_arriba", Vector2i.DOWN: &"mover_abajo",
		Vector2i.LEFT: &"mover_izquierda", Vector2i.RIGHT: &"mover_derecha"}[direccion]
	jugador.direccion = direccion
	Input.action_press(accion)
	await _fisica(20)
	Input.action_release(accion)
	await _fisica(4)


func _hablar_con(npc: Vector2i) -> void:
	for intento: int in 3:
		await super(npc)
		if dialogo.activo or jugador.bloqueado or nivel.get_node_or_null("PantallaCombate") != null:
			return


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


## Lo dicho, unido: un texto largo se parte en páginas.
func _dijo(dijo: Array[String], frase: String) -> bool:
	return " ".join(dijo).replace("\n", " ").replace("  ", " ").contains(frase)
