extends PruebaNivel
## Hito 14 (Dino-dots 2): Aldea Tres Ríos (historia.md, capítulo 3, escena 2; mundo.md 10, mapa 2). Por la
## pasarela de Puerto Junco se llega a la aldea: los Estruendo tienen tomada la plataforma (escenario y red).
## Bombo no lucha hasta vencer a Platillo y Cascabel; vencido, se van y Caudal sube a su plataforma. Sus 2
## guerreros vigilan y, vencidos, Caudal (líder 4) da la Escama de río y enseña a montar un dino acuático.

const ESCENA_PUERTO: String = "res://scenes/niveles/puerto_junco.tscn"
const ESCENA_ALDEA: String = "res://scenes/niveles/aldea_tres_rios.tscn"
const RUTA_PRUEBA: String = "user://prueba_tres_rios.json"
const PLATILLO: Vector2i = Vector2i(7, 9)
const CASCABEL: Vector2i = Vector2i(13, 12)
const BOMBO: Vector2i = Vector2i(15, 11)
const TEJEDOR: Vector2i = Vector2i(24, 8)
const NINO: Vector2i = Vector2i(8, 8)
const CAUDAL_ORILLA: Vector2i = Vector2i(22, 9)
const CAUDAL_PLATAFORMA: Vector2i = Vector2i(15, 11)
const GUERRERO: Vector2i = Vector2i(13, 12)
const GUERRERA: Vector2i = Vector2i(17, 12)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 14
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "trofeo_hoja_roble", "banda_terron_vencido",
			"semilla_juntos", "lider_aira_vencida", "trofeo_pluma_viento", "semilla_plantada", "rival_puerto_hecho"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _estruendo()
	await _caudal()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for mapa: String in ["aldea_tres_rios", "tres_rios_carpa_rufina", "tres_rios_carpa_harry"]:
		comprobar(String(estado.ESCENARIOS.get(mapa, "")).begins_with("Ríos · "), "%s tiene nombre para Continuar" % mapa)
	for imagen: String in ["mapas/aldea_tres_rios", "mapas/objetos/escenario_estruendo", "mapas/objetos/red_estruendo",
			"ui/combate_caudal", "ui/objetos/escama_rio", "personajes/caudal", "personajes/bombo", "personajes/platillo",
			"personajes/cascabel", "personajes/guerrero_del_rio", "personajes/guerrera_del_rio",
			"personajes/tejedor_de_redes", "personajes/nino_de_la_aldea"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	comprobar(Objetos.es_clave(Objetos.ESCAMA_RIO), "La Escama de río es un objeto clave")
	var especies: Array = Salvajes.tabla("aldea_tres_rios", Vector2i(0, 14)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"manglespino" in especies and &"ferroboa" in especies and &"fulgopetauro" in especies,
		"En los juncos salen Manglespino, Ferroboa y Fulgopetauro (%s)" % [especies])
	var script_aldea: Script = load("res://scripts/niveles/aldea_tres_rios.gd")
	for datos: Array in [script_aldea.PLATILLO, script_aldea.CASCABEL, script_aldea.BOMBO, script_aldea.TEJEDOR,
			script_aldea.GUERRERO, script_aldea.GUERRERA, script_aldea.CAUDAL]:
		for par: Array in datos[1]:
			comprobar(autoload("Catalogo").obtener_especie(par[0]) != null, "Existe %s (%s)" % [par[0], datos[0]])


func _llegada() -> void:
	await _cargar_nivel(ESCENA_PUERTO)
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.destino == ESCENA_ALDEA and este.punto_destino == &"Oeste", "La pasarela de Puerto Junco lleva a Tres Ríos")
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	comprobar(jugador.casilla == Vector2i(1, 10), "Se llega por la pasarela de la izquierda (%s)" % jugador.casilla)
	var oeste: Node = nivel.get_node("Salidas/SalidaOeste")
	comprobar(oeste.destino == ESCENA_PUERTO and oeste.punto_destino == &"Este", "…y por ella se vuelve al puerto")
	comprobar(nivel.get_node_or_null("Entidades/Escenario") != null and nivel.get_node_or_null("Entidades/Red") != null,
		"El escenario y la red de los Estruendo están puestos")
	comprobar(not jugador.casilla_libre(Vector2i(15, 9)), "Los tambores están al fondo de la plataforma")
	var pasarela: bool = true
	for x: int in range(0, 30):
		pasarela = pasarela and jugador.casilla_libre(Vector2i(x, 10))
	comprobar(pasarela, "La pasarela cruza entera: se pasa por delante de los tambores")
	comprobar(jugador.casilla_libre(Vector2i(14, 11)) and jugador.casilla_libre(Vector2i(16, 11)), "A Bombo se llega por los dos lados")
	comprobar(not nivel.guerrero.visible and not nivel.guerrera.visible, "Los guerreros no están mientras sigan los Estruendo")
	jugador.colocar(Vector2i(15, 12), Vector2i.UP)
	comprobar(nivel._escenario_combate() == "caudal", "En la plataforma se lucha en el círculo de la tribu")
	jugador.colocar(Vector2i(22, 12), Vector2i.UP)
	comprobar(nivel._escenario_combate() == "rio", "…y en las orillas, en el río")
	for casilla_texto: Array in [[NINO, "pez"], [CAUDAL_ORILLA, "plataforma"]]:
		await _hablar_con(casilla_texto[0])
		await _hasta_ultimo_texto()
		comprobar(_texto_dialogo().contains(casilla_texto[1]), "%s: %s" % [casilla_texto[0], _texto_dialogo()])
		await _cerrar_dialogo()


func _estruendo() -> void:
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["Cascabel", "Platillo", "Tejedor"], "Vigilan Platillo, Cascabel y el Tejedor (%s)" % [vigilan])
	_hojas_y_retratos(["Platillo", "Cascabel", "Bombo", "Tejedor", "Caudal"])
	await _hablar_con(BOMBO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("teloneros"), "Bombo no lucha antes que Platillo y Cascabel (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	for casilla: Vector2i in [PLATILLO, CASCABEL, TEJEDOR]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "Lucha el de %s" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	var pc: Node = await _empezar_combate(BOMBO)
	comprobar(pc != null, "Bombo lucha")
	if pc == null:
		return
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["manglespino 16", "ictiorey 17"], "Bombo: Manglespino 16 e Ictiorey 17")
	comprobar(pc.motor.textos_entre_dinos.get(1, []).size() == 2, "Antes de Ictiorey, el redoble")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores", true)
	comprobar(not resultados.is_empty() and resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Bombo")
	var dijo: Array[String] = []
	for i: int in 6000:
		if estado.bandera(&"estruendo_se_fue") and not jugador.bloqueado:
			break
		if dialogo.activo:
			var texto: String = _texto_dialogo()
			if dijo.is_empty() or dijo.back() != texto:
				dijo.append(texto)
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
	comprobar(estado.bandera(&"estruendo_se_fue"), "Los Estruendo se van")
	comprobar(dijo.any(func(t: String) -> bool: return t.contains("Nadie nos escuchaba")) and dijo.any(func(t: String) -> bool: return t.contains("peces vuelven")),
		"Bombo confiesa y los peces vuelven")
	comprobar(nivel.get_node_or_null("Entidades/Escenario") == null and nivel.get_node_or_null("Entidades/Red") == null,
		"Se llevan el escenario y la red")
	comprobar(jugador.casilla_libre(Vector2i(14, 10)) and jugador.casilla_libre(Vector2i(16, 10)), "La plataforma queda libre")
	comprobar(nivel.caudal.casilla == CAUDAL_PLATAFORMA and nivel.guerrero.visible and nivel.guerrera.visible,
		"Caudal sube a su plataforma y salen sus guerreros")
	var ahora: Array = nivel.vigias.keys().filter(func(n: Node) -> bool: return n.visible).map(func(n: Node) -> String: return n.name)
	comprobar("Guerrero" in ahora and "Guerrera" in ahora, "Los guerreros vigilan (%s)" % [ahora])


func _caudal() -> void:
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	comprobar(not nivel.bombo.visible and nivel.get_node_or_null("Entidades/Escenario") == null, "Al volver, los Estruendo ya no están")
	comprobar(nivel.caudal.casilla == CAUDAL_PLATAFORMA, "…y Caudal sigue en su plataforma")
	await _hablar_con(NINO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("peces"), "El niño celebra que vuelven los peces (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_con(CAUDAL_PLATAFORMA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("guerreros"), "Caudal no lucha antes que sus guerreros (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	for casilla: Vector2i in [GUERRERO, GUERRERA]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "El guerrero de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	comprobar(nivel.guerreros_vencidos(), "El jugador vence a los dos guerreros")
	var monedas: int = estado.monedas
	var pc: Node = await _empezar_combate(CAUDAL_PLATAFORMA)
	comprobar(pc != null, "Caudal lucha")
	if pc == null:
		return
	comprobar(pc.motor.modo_ia == "lider", "Caudal lucha como líder")
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel])
		== ["dunkletipus 16", "manglespino 17", "spirokraken 17", "shastatitan 18"], "Dunkletipus 16, Manglespino 17, Spirokraken 17 y Shastatitan 18")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Caudal")
	await _pasar_hasta(func() -> bool: return not jugador.bloqueado and estado.bandera(&"trofeo_escama_rio"), 1500)
	comprobar(estado.cantidad_objeto(Objetos.ESCAMA_RIO) == 1, "Caudal da la Escama de río")
	comprobar(estado.bandera(&"habilidad_montar_acuatico"), "…y enseña a montar un dino acuático")
	comprobar(estado.monedas - monedas >= Balance.MONEDAS_LIDER, "…y paga como líder")
	comprobar(estado.ultimo_rival == "Caudal", "Continuar cuenta que venció a Caudal")
	await _hablar_con(CAUDAL_PLATAFORMA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("corriente"), "Después, Caudal ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.ESCAMA_RIO) == 1, "…ni da otra escama")


func _hablar_con(npc: Vector2i) -> void:
	for intento: int in 3:
		await super(npc)
		if dialogo.activo or jugador.bloqueado or nivel.get_node_or_null("PantallaCombate") != null:
			return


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
