extends PruebaNivel
## Hito 8 (Dino-dots 2): el Campamento Colmillo Blanco. Se llega desde el Barranco con la Leña de la tribu;
## sin fuego nadie lucha; al entregarla la hoguera arde, Nevra se va al círculo de hielo y sus 2 guerreros
## vigilan; vencidos, Nevra lucha como líder y da el Colmillo de hielo; entonces se abre el Paso del Glaciar.

const ESCENA: String = "res://scenes/niveles/colmillo_blanco.tscn"
const ESCENA_BARRANCO: String = "res://scenes/niveles/barranco.tscn"
const RUTA_PRUEBA: String = "user://prueba_colmillo.json"
const NEVRA: Vector2i = Vector2i(11, 11)
const CIRCULO: Vector2i = Vector2i(18, 11)
const GUERRERO: Vector2i = Vector2i(14, 10)
const GUARDIAN: Vector2i = Vector2i(21, 5)  # ya apartado (al volver, tras vencer a Nevra)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 8
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "redes_tipo_raro", "lena_tribu_recibida"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_trofeo()
	await _mapa()
	await _sin_fuego()
	await _entregar_lena()
	await _guerreros()
	await _nevra()
	await _al_volver()
	_limpiar(RUTA_PRUEBA)


func _trofeo() -> void:
	var colmillo: StringName = Objetos.COLMILLO_HIELO
	comprobar(Objetos.es_clave(colmillo) and Objetos.nombre(colmillo) == "Colmillo de hielo", "El Colmillo de hielo es un objeto clave")
	comprobar(colmillo not in Objetos.EN_COMBATE and not Objetos.sirve(colmillo, estado.equipo[0]), "No se usa en combate ni sobre un dino")
	var mochila: GDScript = load("res://scripts/ui/pantalla_mochila.gd")
	comprobar(colmillo in mochila.CONTENIDO[mochila.Bolsillo.OBJETOS], "Va en el bolsillo de OBJETOS, junto a la leña")
	comprobar(ResourceLoader.exists(mochila.RUTA_ICONO % colmillo), "Tiene su icono")


func _mapa() -> void:
	await _cargar_nivel(ESCENA)
	comprobar(nivel.nombre_mapa() == "colmillo_blanco" and nivel._escenario_combate() == "colmillo", "Colmillo Blanco usa su fondo de combate")
	comprobar(ResourceLoader.exists("res://assets/sprites/ui/combate_colmillo.png"), "El fondo de combate del lago existe")
	comprobar(estado.ESCENARIOS.get("colmillo_blanco", "") == "Tundra · Colmillo Blanco", "Tiene nombre para Continuar")
	var hierba: Rect2i = nivel.hierba_alta.get_used_rect() if nivel.hierba_alta != null else Rect2i()
	comprobar(hierba.size == Vector2i.ZERO, "No hay hierba alta: aquí no salen salvajes")
	comprobar(nivel.vigias.is_empty(), "Sin fuego, los guerreros no retan a nadie")
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for luchador: String in ["Guerrero", "Guerrera", "Nevra"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + luchador)) != null, "%s tiene su retrato de combate" % luchador)
	comprobar(nivel.fuego == null, "La hoguera está fría")
	var oeste: Node = nivel.get_node("Salidas/SalidaOeste")
	comprobar(oeste.destino == ESCENA_BARRANCO and oeste.punto_destino == &"Este", "Por el oeste se vuelve al Barranco")
	var barranco: Node = (load(ESCENA_BARRANCO) as PackedScene).instantiate()
	var este: Node = barranco.get_node("Salidas/SalidaEste")
	comprobar(este.destino == ESCENA and este.punto_destino == &"Oeste", "Desde el Barranco, el este lleva al campamento")
	barranco.free()
	for nombre: String in ["SalidaGlaciar", "SalidaGlaciar2"]:
		var salida: Node = nivel.get_node("Salidas/" + nombre)
		comprobar(not salida.activa and not salida.mensaje_bloqueada.is_empty(), "%s: el guardián cierra la cueva" % nombre)
	var ruta: Array[Vector2i] = nivel.ruta_al_circulo(NEVRA, NEVRA + Vector2i.RIGHT)
	comprobar(ruta.front() == Vector2i.DOWN and ruta.back() == Vector2i.UP and ruta.size() == 9, "Si el jugador está en su camino, Nevra lo rodea")
	comprobar(nivel.ruta_al_circulo(NEVRA, NEVRA + Vector2i.DOWN).size() == 7, "Si no, va recta al círculo")


func _sin_fuego() -> void:
	await _hablar_con(NEVRA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Sin fuego no hay combate"), "Sin la leña, Nevra no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_con(GUERRERO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("fría"), "Los guerreros tampoco (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	jugador.colocar(Vector2i(8, 9), Vector2i.DOWN)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("cenizas"), "La hoguera fría se puede revisar (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(nivel.resultados_entrenadores.is_empty() and not nivel.hoguera_encendida(), "No empieza ningún combate ni se enciende nada")


func _entregar_lena() -> void:
	estado.agregar_objeto(Objetos.LENA_TRIBU)
	await _hablar_con(NEVRA)
	await _pasar_hasta(func() -> bool: return not jugador.bloqueado and nevra().casilla == CIRCULO, 2400)
	await _fisica(4)
	comprobar(nivel.hoguera_encendida() and estado.cantidad_objeto(Objetos.LENA_TRIBU) == 0, "La leña se entrega y la hoguera arde")
	comprobar(nivel.fuego != null and nivel.fuego.texture != null and nivel._humo_activo, "El fuego se ve y está vivo")
	comprobar(nevra().casilla == CIRCULO and nevra().direccion == Vector2i.LEFT, "Nevra se va al círculo de hielo")
	var vigilan: Array = nivel.vigias.keys().map(func(npc: Node) -> String: return npc.name)
	vigilan.sort()
	comprobar(vigilan == ["Guerrera", "Guerrero"], "Ahora los dos guerreros vigilan (%s)" % [vigilan])
	comprobar(not jugador.bloqueado, "El jugador puede moverse después")


func _guerreros() -> void:
	await _hablar_con(CIRCULO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Primero, mis guerreros"), "Nevra no lucha antes que sus guerreros (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(nivel.resultados_entrenadores.is_empty(), "…y no empieza ningún combate")
	var pc: Node = await _empezar_combate(GUERRERO)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 1, "El guerrero lucha con un dino")
	if pc == null:
		return
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "El jugador vence al guerrero")
	estado.poner_bandera(&"entrenador_colmillo_guerrera")


func _nevra() -> void:
	var monedas: int = estado.monedas
	var pc: Node = await _empezar_combate(CIRCULO)
	comprobar(pc != null, "Vencidos sus guerreros, Nevra lucha")
	if pc == null:
		return
	comprobar(pc.motor.modo_ia == "lider", "Nevra lucha como líder")
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> int: return d.nivel) == [7, 9], "Mamuthus 7 y su as, Criolophus 9")
	var antes_del_ultimo: Array = pc.motor.textos_entre_dinos.get(1, [])
	comprobar(antes_del_ultimo.size() == 1 and String(antes_del_ultimo[0]).contains("Criolophus"), "Antes de su as, Nevra habla")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(resultados.back() == MotorCombate.Resultado.VICTORIA, "El jugador vence a Nevra")
	await _pasar_hasta(func() -> bool: return not jugador.bloqueado and estado.bandera(&"trofeo_colmillo_hielo"), 1200)
	comprobar(estado.cantidad_objeto(Objetos.COLMILLO_HIELO) == 1, "Nevra da el Colmillo de hielo")
	comprobar(estado.monedas - monedas >= Balance.MONEDAS_LIDER, "…y paga como líder")
	comprobar(estado.ultimo_rival == "Nevra" and estado.ultima_visita().contains("derrotó a Nevra"), "Continuar cuenta que venció a Nevra")
	for nombre: String in ["SalidaGlaciar", "SalidaGlaciar2"]:
		comprobar(nivel.get_node("Salidas/" + nombre).activa, "%s: el Paso del Glaciar se abre" % nombre)
	comprobar(nivel.get_node("Entidades/Guardian").casilla == nivel.CASILLA_GUARDIAN_APARTADO, "El guardián se aparta de la boca de la cueva")

	await _hablar_con(CIRCULO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("glaciar"), "Después, Nevra ya no lucha (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.COLMILLO_HIELO) == 1, "…ni da otro trofeo")


func _al_volver() -> void:
	await _cargar_nivel(ESCENA)
	comprobar(nivel.fuego != null and nivel._humo_activo, "Al volver, la hoguera sigue ardiendo")
	comprobar(nevra().casilla == CIRCULO, "…y Nevra está en el círculo de hielo")
	comprobar(nivel.get_node("Entidades/Guardian").casilla == GUARDIAN, "…y el guardián sigue apartado")
	await _hablar_con(GUARDIAN)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("pasa"), "El guardián deja pasar (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func nevra() -> Node:  # sin el tipo Npc: compilarlo antes que los autoloads lo rompe
	return nivel.get_node("Entidades/Nevra")


## Habla con el entrenador de `casilla` y pasa textos hasta que empieza el combate.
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


## Pasa los textos con `aceptar` hasta que se cumple la condición.
func _pasar_hasta(condicion: Callable, maximo: int) -> void:
	for i: int in maximo:
		if condicion.call():
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	await _fisica(2)
