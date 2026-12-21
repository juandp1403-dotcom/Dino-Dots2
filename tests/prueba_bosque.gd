extends PruebaNivel
## Hito 10 (Dino-dots 2): Aldea Raíz, el primer pueblo del bosque (historia.md, escenas 1-3). Del Paso del
## Glaciar se llega a las afueras (helechos y 2 entrenadores de paso) y a la aldea: las Raíces cortan el paso
## al huerto y, vencidas las dos, Bellota sale de entre las tomateras y lucha. En la copa del Gran Árbol, Olmo
## no lucha mientras haya pelea en los huertos; después, sus 2 guerreros y él, que da la Hoja de roble.

const ESCENA_GLACIAR_3: String = "res://scenes/niveles/glaciar_3.tscn"
const ESCENA_AFUERAS: String = "res://scenes/niveles/raiz_afueras.tscn"
const ESCENA_ALDEA: String = "res://scenes/niveles/aldea_raiz.tscn"
const ESCENA_COPA: String = "res://scenes/niveles/gran_arbol_copa.tscn"
const RUTA_PRUEBA: String = "user://prueba_bosque.json"
const RAIZ_HOMBRE: Vector2i = Vector2i(13, 10)
const RAIZ_MUJER: Vector2i = Vector2i(16, 8)
const BELLOTA: Vector2i = Vector2i(13, 7)
const OLMO: Vector2i = Vector2i(15, 6)
const GUERRERO: Vector2i = Vector2i(11, 9)
const GUERRERA: Vector2i = Vector2i(19, 8)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 10
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida", "rival_glaciar_hecho"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _afueras()
	await _copa_antes()
	await _aldea()
	await _copa_olmo()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	var hoja: StringName = Objetos.HOJA_ROBLE
	comprobar(Objetos.es_clave(hoja) and Objetos.nombre(hoja) == "Hoja de roble", "La Hoja de roble es un objeto clave")
	var mochila: GDScript = load("res://scripts/ui/pantalla_mochila.gd")
	comprobar(hoja in mochila.CONTENIDO[mochila.Bolsillo.OBJETOS] and ResourceLoader.exists(mochila.RUTA_ICONO % hoja), "Va en OBJETOS y tiene icono")
	for mapa: String in ["raiz_afueras", "aldea_raiz", "gran_arbol_copa"]:
		comprobar(String(estado.ESCENARIOS.get(mapa, "")).begins_with("Bosque · "), "%s tiene nombre para Continuar" % mapa)
	var tabla: Array = Salvajes.tabla("raiz_afueras", Vector2i(6, 9))
	var especies: Array = tabla.map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"veloraz" in especies and &"parasiphon" in especies, "En los helechos salen Veloraz y Parasiphon")
	comprobar(tabla.all(func(e: Dictionary) -> bool: return e["min"] >= 9 and e["max"] <= 11), "Salvajes de nivel 9 a 11")
	comprobar(ResourceLoader.exists("res://assets/sprites/ui/combate_bosque.png"), "El fondo de combate del bosque existe")


func _afueras() -> void:
	var glaciar: Node = (load(ESCENA_GLACIAR_3) as PackedScene).instantiate()
	var norte: Node = glaciar.get_node("Salidas/SalidaNorte2")
	comprobar(norte.destino == ESCENA_AFUERAS and norte.punto_destino == &"Sur", "La salida del glaciar lleva al bosque")
	glaciar.free()
	await _cargar_nivel(ESCENA_AFUERAS)
	nivel.prob_encuentro = 0
	comprobar(nivel._zona() == "bosque" and nivel._escenario_combate() == "bosque", "Música y combates del bosque")
	comprobar(nivel.en_hierba_alta(Vector2i(6, 9)) and nivel.en_hierba_alta(Vector2i(20, 7)) and not nivel.en_hierba_alta(Vector2i(14, 9)), "Helechos a los dos lados del camino")
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["Cazador", "Recolectora"], "Los 2 entrenadores de paso vigilan el camino (%s)" % [vigilan])
	_hojas_y_retratos(["Recolectora", "Cazador"])
	_reaccion_sorpresa()
	await _esperar(func() -> bool: return not jugador.reaccionando(), 120)
	comprobar(jugador.sprite.visible and not jugador.reaccionando(), "Tras el susto vuelve a su hoja de caminar")
	var pc: Node = await _empezar_combate(Vector2i(17, 11))
	comprobar(jugador.reaccionando() and jugador.reaccion.frame == jugador.FILA_RETO * 4 + jugador.COLUMNA_REACCION[jugador.direccion], "Ante el reto, el jugador se pone en guardia hacia la Recolectora")
	comprobar(pc != null and pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["parasiphon 9"], "La Recolectora: Parasiphon 9")
	if pc != null:
		comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "El jugador vence a la Recolectora")
		comprobar(not jugador.reaccionando() and jugador.sprite.visible, "Tras el combate deja la guardia")
	var sur: Node = nivel.get_node("Salidas/SalidaSur2")
	var arriba: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(sur.destino == ESCENA_GLACIAR_3 and arriba.destino == ESCENA_ALDEA and arriba.punto_destino == &"Sur", "Abajo el glaciar, arriba la aldea")


func _copa_antes() -> void:
	await _cargar_nivel(ESCENA_COPA)
	comprobar(nivel.vigias.is_empty(), "Con pelea en los huertos, los guerreros no retan")
	_hojas_y_retratos(["Olmo", "Guerrero", "Guerrera"])
	await _hablar_con(OLMO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("pelea en los huertos"), "Olmo no lucha antes de las Raíces (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_con(GUERRERO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("siesta"), "Los guerreros tampoco (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(nivel.resultados_entrenadores.is_empty(), "…y no empieza ningún combate")
	var bajar: Node = nivel.get_node("Salidas/SalidaEscalera")
	comprobar(bajar.destino == ESCENA_ALDEA and bajar.punto_destino == &"Escalera", "La escalera baja a la aldea")


func _aldea() -> void:
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	comprobar(not nivel.bellota.visible, "Bellota está escondida en el huerto")
	comprobar(nivel.get_node_or_null("Entidades/Parasiphon") != null, "El Parasiphon de la niña está a su lado")
	comprobar(nivel.get_node("Salidas/SalidaArbol").destino == ESCENA_COPA, "La escalera del Gran Árbol sube a la copa")
	var este = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.destino == "res://scenes/niveles/risco_sendero.tscn" and este.punto_destino == &"Oeste", "La aldea sale al Sendero del Risco")
	comprobar(nivel.get_node_or_null("Puntos/JuntoRufina") != null and nivel.rufina.accion.is_valid(), "Rufina cura y apunta su sitio")
	var vende: Array = nivel.ARTICULOS_HARRY.map(func(a: Dictionary) -> StringName: return a["id"])
	comprobar(Objetos.AMBAR in vende and Objetos.HOJA_CALMANTE in vende and Objetos.UNGUENTO in vende, "Harry vende Ámbar y curas de estado")
	_hojas_y_retratos(["RaizHombre", "RaizMujer", "Bellota"])
	for npc: String in ["Vecino", "Nina", "Abuelo", "Musico"]:
		comprobar(not (nivel.get_node("Entidades/" + npc).textos as PackedStringArray).is_empty(), "%s tiene algo que decir" % npc)
	comprobar(String(nivel.get_node("Entidades/Nina").textos[0]).contains("una china"), "Si el jugador es chico, la rival es una chica")
	# Subiendo por el camino, la Raíz lo ve.
	jugador.colocar(Vector2i(14, 13), Vector2i.UP)
	await _fisica(2)
	_tecla(&"mover_arriba", true)
	await _esperar(func() -> bool: return jugador.reaccionando(), 600)
	_tecla(&"mover_arriba", false)
	comprobar(jugador.casilla == Vector2i(14, 10), "La primera Raíz le corta el paso (%s)" % jugador.casilla)
	comprobar(jugador.direccion == Vector2i.LEFT and jugador.reaccion.frame == jugador.FILA_RETO * 4 + 2, "Se vuelve hacia la Raíz y se pone en guardia")
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "El jugador vence a la primera Raíz")
	comprobar(not nivel.bellota.visible, "Con una sola Raíz vencida, Bellota no sale")
	var pc: Node = await _empezar_combate(RAIZ_MUJER)
	comprobar(pc != null, "La segunda Raíz lucha")
	if pc == null:
		return
	await _jugar_combate(&"resultados_entrenadores", true)
	# Bellota sale de entre las tomateras y lucha enseguida.
	for i: int in 2400:
		var bpc: Node = nivel.get_node_or_null("PantallaCombate")
		if bpc != null and bpc.motor != null and bpc.motor.dinos_rivales.size() == 2:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	var combate: Node = nivel.get_node_or_null("PantallaCombate")
	comprobar(nivel.bellota.visible and combate != null, "Vencidas las dos, Bellota sale y reta al jugador")
	if combate == null:
		return
	comprobar(combate.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["parasiphon 10", "brontopress 11"], "Bellota: Parasiphon 10 y Brontopress 11")
	comprobar(combate.motor.textos_entre_dinos.get(1, []).size() == 2, "Antes de Brontopress, Bellota habla")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(not resultados.is_empty() and resultados.back() == MotorCombate.Resultado.VICTORIA and estado.bandera(&"banda_bellota_vencida"), "El jugador vence a Bellota")
	await _hablar_con(BELLOTA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Terrón"), "Después, Bellota ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _cargar_nivel(ESCENA_ALDEA)
	comprobar(nivel.bellota.visible and nivel.bellota.casilla == BELLOTA, "Al volver, Bellota está en su huerto")


func _copa_olmo() -> void:
	await _cargar_nivel(ESCENA_COPA)
	nivel.prob_encuentro = 0
	var vigilan: Array = nivel.vigias.keys().map(func(n: Node) -> String: return n.name)
	vigilan.sort()
	comprobar(vigilan == ["Guerrera", "Guerrero"], "Vencida Bellota, los guerreros vigilan")
	await _hablar_con(OLMO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("guerreros"), "Olmo no lucha antes que sus guerreros (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	for casilla: Vector2i in [GUERRERO, GUERRERA]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "El guerrero de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
	comprobar(nivel.guerreros_vencidos(), "El jugador vence a los dos guerreros")
	var monedas: int = estado.monedas
	var pc: Node = await _empezar_combate(OLMO)
	comprobar(pc != null, "Olmo lucha")
	if pc == null:
		return
	comprobar(pc.motor.modo_ia == "lider", "Olmo lucha como líder")
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> int: return d.nivel) == [10, 11, 12], "Parasiphon 10, Estegostrius 11 y Brontopress 12")
	var cuadros_victoria: Dictionary = {}
	jugador.reaccion.frame_changed.connect(func() -> void:
		if jugador.reaccion.frame >= jugador.FILA_VICTORIA * 4:
			cuadros_victoria[jugador.reaccion.frame] = true)
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Olmo")
	comprobar(cuadros_victoria.size() == 4, "Al vencer al líder, el jugador celebra con sus 4 cuadros (%s)" % [cuadros_victoria.keys()])
	await _pasar_hasta(func() -> bool: return not jugador.bloqueado and estado.bandera(&"trofeo_hoja_roble"), 1200)
	comprobar(estado.cantidad_objeto(Objetos.HOJA_ROBLE) == 1, "Olmo da la Hoja de roble")
	comprobar(estado.monedas - monedas >= Balance.MONEDAS_LIDER, "…y paga como líder")
	comprobar(estado.ultimo_rival == "Olmo", "Continuar cuenta que venció a Olmo")
	await _hablar_con(OLMO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("sin parar"), "Después, Olmo ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.HOJA_ROBLE) == 1, "…ni da otro trofeo")


## Sale un salvaje: el jugador salta del susto mirando hacia donde mira.
func _reaccion_sorpresa() -> void:
	jugador.colocar(jugador.casilla, Vector2i.RIGHT)
	jugador.sorprenderse()
	comprobar(jugador.reaccionando() and not jugador.sprite.visible and jugador.reaccion.frame == jugador.FILA_SORPRESA * 4 + 3, "Sorpresa hacia la derecha")


## Cada NPC tiene su hoja; los que luchan, su retrato de combate.
func _hojas_y_retratos(luchan: Array) -> void:
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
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
