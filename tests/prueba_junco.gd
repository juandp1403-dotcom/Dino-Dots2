extends PruebaNivel
## Hito 13 (Dino-dots 2): Puerto Junco (historia.md, capítulo 3, escena 1; mundo.md 10, mapa 1). Del Bosque
## Hondo se baja a la orilla: los tambores a lo lejos, el rival en el muelle (3.ª batalla), dos entrenadores de
## las orillas, Don Cambalache que cambia dinos, el Abuelo Remo que regala un inicial y Rufina y Harry con su
## ropa de los ríos. La pasarela río abajo lleva a Aldea Tres Ríos.

const ESCENA_HONDO_2: String = "res://scenes/niveles/bosque_hondo_2.tscn"
const ESCENA_PUERTO: String = "res://scenes/niveles/puerto_junco.tscn"
const ESCENA_REMO: String = "res://scenes/niveles/puerto_cabana_remo.tscn"
const ESCENA_CARPA_RUFINA: String = "res://scenes/niveles/puerto_carpa_rufina.tscn"
const ESCENA_CARPA_HARRY: String = "res://scenes/niveles/puerto_carpa_harry.tscn"
const RUTA_PRUEBA: String = "user://prueba_junco.json"
const PESCADOR: Vector2i = Vector2i(26, 11)
const NINA: Vector2i = Vector2i(13, 16)
const CAMBALACHE: Vector2i = Vector2i(19, 17)
const REMO: Vector2i = Vector2i(9, 4)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 13
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho",
			"banda_bellota_vencida", "lider_olmo_vencido", "trofeo_hoja_roble", "banda_terron_vencido",
			"semilla_juntos", "lider_aira_vencida", "trofeo_pluma_viento", "semilla_plantada"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _rival()
	await _entrenadores()
	await _cambalache()
	await _salidas()
	await _remo()
	await _remo_equipo_lleno()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for mapa: String in ["puerto_junco", "puerto_carpa_rufina", "puerto_carpa_harry", "puerto_cabana_remo"]:
		comprobar(String(estado.ESCENARIOS.get(mapa, "")).begins_with("Ríos · "), "%s tiene nombre para Continuar" % mapa)
	for imagen: String in ["mapas/puerto_junco", "mapas/tienda_rio", "mapas/cabana_remo", "ui/combate_rio",
			"personajes/rufina_rio", "personajes/harry_rio", "personajes/abuelo_remo", "personajes/don_cambalache"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies: Array = Salvajes.tabla("puerto_junco", Vector2i(10, 12)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"manglespino" in especies and &"dunkletipus" in especies and &"ferroboa" in especies and &"estegostrius" in especies,
		"En la orilla salen Manglespino, Dunkletipus, Ferroboa y Estegostrius (%s)" % [especies])
	var script_puerto: Script = load("res://scripts/niveles/puerto_junco.gd")
	comprobar(script_puerto.que_da_por(&"t_rey") == &"ictiorey" and script_puerto.que_da_por(&"mozza") == &"manglespino"
		and script_puerto.que_da_por(&"trice") == &"pterocatcher", "Don Cambalache cambia los iniciales como dice el diseño")
	comprobar(script_puerto.que_da_por(&"t_doom") == &"" and script_puerto.que_da_por(&"saberbeast") == &"manglespino",
		"…no acepta evoluciones y sí formas base")
	for especie: StringName in script_puerto.CAMBIOS:
		var da: StringName = script_puerto.CAMBIOS[especie]
		comprobar(autoload("Catalogo").obtener_especie(especie) != null and autoload("Catalogo").obtener_especie(da) != null,
			"El cambio %s → %s usa especies que existen" % [especie, da])
	var tienda: Array = script_puerto.ARTICULOS_HARRY.map(func(a: Dictionary) -> StringName: return a["id"])
	comprobar(Objetos.SUPERPOCION in tienda and Objetos.ANTIDOTO in tienda and Objetos.RED_CUERO in tienda,
		"Harry suma la Superpoción, el Antídoto y la Red resistente")


## Del bosque de la niebla se baja al puerto; los tambores se oyen una sola vez.
func _llegada() -> void:
	await _cargar_nivel(ESCENA_HONDO_2)
	nivel.prob_encuentro = 0
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == ESCENA_PUERTO and sur.punto_destino == &"Norte", "La salida sur del Hondo baja a Puerto Junco")
	jugador.colocar(Vector2i(13, 18), Vector2i.DOWN)
	await _fisica(2)
	await _salir_hacia(&"mover_abajo")
	comprobar(current_scene.scene_file_path == ESCENA_PUERTO and jugador.casilla == Vector2i(14, 1),
		"Se llega a Puerto Junco por el norte (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	nivel.prob_encuentro = 0
	await _esperar(func() -> bool: return dialogo.activo, 300)
	comprobar(dialogo.activo and _texto_dialogo().contains("tambores"), "Río abajo se oyen tambores (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.bandera(&"puerto_tambores_oidos") and not jugador.bloqueado, "…una sola vez")
	_hojas_y_retratos(["Pescador", "Nina", "Rival"])
	comprobar(nivel.rival.nombre == estado.nombre_contraparte(), "El rival es el personaje que no se eligió")
	var equipo: Array = nivel.equipo_rival()
	comprobar(equipo.size() == 3 and equipo[2] == [&"styleaf", 16], "El rival trae 3 dinos y su Trice ya es Styleaf a nivel 16 (%s)" % [equipo])
	comprobar(equipo[0][0] == &"mamuthus" and equipo[1][0] == &"dunkletipus", "…y dos que le plantan cara al T-Rey")


## Al bajar al muelle, el rival sube a retar; luchan y se va río abajo por la pasarela.
func _rival() -> void:
	jugador.colocar(Vector2i(15, 12), Vector2i.DOWN)
	await _fisica(2)
	await _mantener(&"mover_abajo", 6)
	var pc: Node = null
	for i: int in 2000:
		pc = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	comprobar(pc != null and pc.motor != null, "En el muelle, el rival reta al jugador")
	if pc == null:
		return
	comprobar(pc.motor.dinos_rivales.size() == 3, "El rival lucha con 3 dinos")
	await _jugar_combate(&"resultados_entrenadores", true)
	await _esperar(func() -> bool: return not jugador.bloqueado or not dialogo.activo, 900)
	for i: int in 2000:
		if not jugador.bloqueado and not dialogo.activo:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(10)
	comprobar(estado.bandera(&"rival_puerto_hecho") and nivel.get_node_or_null("Entidades/Rival") == null,
		"El rival se va río abajo y no vuelve")
	await _cargar_nivel(ESCENA_PUERTO)
	comprobar(nivel.get_node_or_null("Entidades/Rival") == null or nivel.get_node("Entidades/Rival").is_queued_for_deletion(),
		"Al volver al puerto, el rival ya no está")


func _entrenadores() -> void:
	nivel.prob_encuentro = 0
	await _luchar(PESCADOR)
	jugador.colocar(Vector2i(14, 16), Vector2i.LEFT)
	await _fisica(2)
	var pc: Node = await _empezar_combate_mirando()
	comprobar(pc != null, "La Niña de las balsas lucha")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _cerrar_dialogo()
	comprobar(estado.bandera(&"entrenador_puerto_pescador") and estado.bandera(&"entrenador_puerto_nina"),
		"Vence al Pescador del muelle y a la Niña de las balsas")
	await _hablar_con(PESCADOR)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("tambores"), "Después, el Pescador se queja de los tambores (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


## Le ofrece el T-Rey: Don Cambalache da un Ictiorey del mismo nivel.
func _cambalache() -> void:
	var nivel_antes: int = estado.equipo[0].nivel
	jugador.colocar(CAMBALACHE + Vector2i.LEFT, Vector2i.RIGHT)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)
	await _hasta_pregunta()
	comprobar(_texto_dialogo().contains("cambio"), "Don Cambalache pregunta si hacemos un cambio (%s)" % _texto_dialogo())
	await _responder(0)
	var pantalla: Node = null
	for i: int in 600:
		pantalla = _pantalla_equipo()
		if pantalla != null and pantalla.lista.activo:
			break
		await process_frame
	comprobar(pantalla != null, "Se abre el equipo para elegir qué dino ofrecer")
	if pantalla == null:
		return
	await _fisica(3)
	await _tocar(&"aceptar")
	var oferta: String = await _paginas_hasta_pregunta()
	comprobar(oferta.contains("ICTIOREY") and oferta.contains("nivel %d" % nivel_antes),
		"Por el T-Rey ofrece un Ictiorey del mismo nivel (%s)" % oferta)
	await _responder(0)
	await _hasta_pregunta()
	comprobar(estado.equipo[0].especie.id == &"ictiorey" and estado.equipo[0].nivel == nivel_antes,
		"Trato hecho: el T-Rey se cambia por un Ictiorey de nivel %d" % nivel_antes)
	await _responder(1)
	await _cerrar_dialogo()
	comprobar(not jugador.bloqueado, "Después del cambio se puede seguir andando")
	_fuerza(true)


func _salidas() -> void:
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.destino.ends_with("aldea_tres_rios.tscn") and este.punto_destino == "Oeste", "La pasarela río abajo lleva a Aldea Tres Ríos")
	comprobar(not nivel.has_node("Salidas/SalidaOeste"), "A la izquierda no hay salida: los juncos cierran el sendero")
	for puerta: Array in [["PuertaRufina", ESCENA_CARPA_RUFINA], ["PuertaRemo", ESCENA_REMO], ["PuertaHarry", ESCENA_CARPA_HARRY]]:
		comprobar(nivel.get_node("Salidas/" + puerta[0]).destino == puerta[1], "%s lleva a su interior" % puerta[0])
	for norte: String in ["SalidaNorte", "SalidaNorte2", "SalidaNorte3"]:
		comprobar(nivel.get_node("Salidas/" + norte).destino == ESCENA_HONDO_2, "%s sube al Bosque Hondo" % norte)
	jugador.colocar(Vector2i(10, 11), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(current_scene.scene_file_path == ESCENA_REMO, "Por la puerta se entra a la cabaña del Abuelo Remo")


## El Abuelo Remo regala uno de los dos iniciales que el jugador no tiene, a nivel 10.
func _remo() -> void:
	var antes: int = estado.equipo.size()
	var script_remo: Script = load("res://scripts/niveles/puerto_cabana_remo.gd")
	comprobar(script_remo.iniciales_para_regalar() == [&"mozza", &"trice"], "Regala Mozza o Trice a quien empezó con T-Rey")
	await _hablar_con(REMO)
	comprobar(dialogo.activo and _texto_dialogo().contains("chaval"), "El Abuelo Remo saluda al chaval (%s)" % _texto_dialogo())
	var cartas: Node = null
	for i: int in 3000:
		cartas = nivel.get_node_or_null("ElegirInicial")
		if cartas != null and cartas._activo:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	comprobar(cartas != null and cartas._cartas.size() == 2, "Se elige entre dos crías")
	if cartas == null:
		return
	await _fisica(3)
	await _tocar(&"mover_derecha")
	await _tocar(&"aceptar")
	await _hasta_pregunta()
	await _responder(0)
	await _cerrar_dialogo()
	comprobar(estado.equipo.size() == antes + 1 and estado.equipo[-1].especie.id == &"trice" and estado.equipo[-1].nivel == 10,
		"El Trice de nivel 10 se une al equipo")
	comprobar(estado.bandera(&"regalo_abuelo_remo") and not jugador.bloqueado, "El regalo se da una sola vez")
	await _hablar_con(REMO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Cuídalo"), "Después, el Abuelo Remo solo pide que lo cuide (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	jugador.colocar(Vector2i(7, 8), Vector2i.DOWN)
	await _fisica(2)
	await _salir_hacia(&"mover_abajo")
	comprobar(current_scene.scene_file_path == ESCENA_PUERTO and jugador.casilla == Vector2i(10, 11),
		"Se sale de la cabaña a la pasarela (%s)" % jugador.casilla)


## Con el equipo lleno, la cría va al corral.
func _remo_equipo_lleno() -> void:
	while not estado.equipo_lleno():
		estado.equipo.append(estado.crear_dino(&"veloraz", 5))
	var script_remo: Script = load("res://scripts/niveles/puerto_cabana_remo.gd")
	var en_corral: Callable = func() -> int: return estado.corral.filter(func(d: Variant) -> bool: return d != null).size()
	var corral_antes: int = en_corral.call()
	comprobar(script_remo.dar_cria(&"mozza"), "Con el equipo lleno, la cría va al corral")
	comprobar(en_corral.call() == corral_antes + 1, "…y queda guardada en el corral")


func _luchar(casilla: Vector2i) -> void:
	var pc: Node = await _empezar_combate(casilla)
	comprobar(pc != null, "El entrenador de %s lucha" % casilla)
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _cerrar_dialogo()


## Como _hasta_pregunta, pero junta el texto de todas las páginas.
func _paginas_hasta_pregunta() -> String:
	var texto: String = ""
	for i: int in 3000:
		if dialogo.activo and dialogo._caja.visible and not texto.ends_with(_texto_dialogo()):
			texto += " " + _texto_dialogo()
		if dialogo._panel_opciones.visible:
			await _fisica(2)
			return texto + " " + _texto_dialogo()
		if dialogo.activo and dialogo._caja.visible and dialogo._caja._etiqueta.visible_characters == -1:
			texto += " " + _texto_dialogo()
			await _tocar(&"aceptar")
			await _fisica(2)
		else:
			await process_frame
	return texto


func _pantalla_equipo() -> Node:
	for hijo: Node in nivel.get_children():
		if hijo is CanvasLayer:
			for nieto: Node in hijo.get_children():
				if "lista" in nieto and "dinos" in nieto:
					return nieto
	return null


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
	return await _esperar_combate()


func _empezar_combate_mirando() -> Node:
	await _tocar(&"aceptar")
	await _fisica(4)
	return await _esperar_combate()


func _esperar_combate() -> Node:
	for i: int in 900:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			return pc
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	return null
