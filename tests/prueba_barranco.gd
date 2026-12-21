extends PruebaNivel
## Hito 7 (Dino-dots 2): el Barranco Humeante. Se llega desde el Deshielo; Chispa, Hollín y el pastor
## vigilan; Brasa no lucha hasta que caen sus Tizones, antes de su último dino entra a hablar y al
## perder entrega la Leña de la tribu, un objeto clave (no se gasta, no se usa sobre un dino).

const ESCENA: String = "res://scenes/niveles/barranco.tscn"
const ESCENA_DESHIELO: String = "res://scenes/niveles/deshielo.tscn"
const RUTA_PRUEBA: String = "user://prueba_barranco.json"
const BRASA: Vector2i = Vector2i(15, 9)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 7
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "redes_tipo_raro"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_objeto_clave()
	await _mapa()
	await _brasa()
	_limpiar(RUTA_PRUEBA)


func _objeto_clave() -> void:
	var lena: StringName = Objetos.LENA_TRIBU
	comprobar(Objetos.es_clave(lena) and not Objetos.es_clave(Objetos.POCION), "La Leña de la tribu es un objeto clave (la poción no)")
	comprobar(not Objetos.sirve(lena, estado.equipo[0]), "La leña no se usa sobre un dino")
	comprobar(lena not in Objetos.EN_COMBATE, "La leña no sale en la mochila de combate")
	var mochila: GDScript = load("res://scripts/ui/pantalla_mochila.gd")  # sin el tipo: compilarlo antes que los autoloads lo rompe
	comprobar(lena in mochila.CONTENIDO[mochila.Bolsillo.OBJETOS], "La leña va en el bolsillo de OBJETOS")
	comprobar(not Objetos.texto_al_usar(lena).is_empty(), "Usarla desde la mochila dice adónde llevarla")


func _mapa() -> void:
	await _cargar_nivel(ESCENA)
	comprobar(nivel.nombre_mapa() == "barranco" and nivel._escenario_combate() == "barranco", "El Barranco usa sus salvajes y su fondo de combate")
	comprobar(ResourceLoader.exists("res://assets/sprites/ui/combate_barranco.png"), "El fondo de combate del Barranco existe")
	comprobar(nivel.en_hierba_alta(Vector2i(20, 13)) and nivel.en_hierba_alta(Vector2i(6, 8)), "Los dos parches de hierba alta")
	comprobar(Salvajes.tabla("barranco", Vector2i(20, 13)) == Salvajes.TABLAS["barranco"]["rocas"], "El parche de las rocas tiene su tabla (con Mamuthus)")
	comprobar(Salvajes.tabla("barranco", Vector2i(6, 8)) == Salvajes.TABLAS["barranco"][Salvajes.COMUN], "El otro parche usa la común")
	var vigilan: Array = nivel.vigias.keys().map(func(npc: Node) -> String: return npc.name)
	vigilan.sort()
	comprobar(vigilan == ["Chispa", "Hollin", "PastorDeMamuts"], "Chispa, Hollín y el pastor vigilan; Brasa espera junto al fuego (%s)" % [vigilan])
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and not npc is Sprite2D:
			comprobar(npc.textura != null and nivel.retrato_de(npc) != null, "%s tiene su hoja y su retrato" % npc.name)
	comprobar(nivel.get_node("Puntos").has_node("Oeste") and nivel.get_node("Puntos").has_node("Este"), "Tiene entradas por el oeste y el este")
	var oeste: Node = nivel.get_node("Salidas/SalidaOeste")
	comprobar(oeste.destino == ESCENA_DESHIELO and oeste.punto_destino == &"Este", "Por el oeste se vuelve al Deshielo")
	comprobar(nivel.get_node("Salidas/SalidaEste").destino == "res://scenes/niveles/colmillo_blanco.tscn", "Por el este se va a Colmillo Blanco")
	var deshielo: Node = (load(ESCENA_DESHIELO) as PackedScene).instantiate()
	var este: Node = deshielo.get_node("Salidas/SalidaEste")
	comprobar(este.destino == ESCENA and este.punto_destino == &"Oeste", "Desde el Deshielo, el este lleva al Barranco")
	deshielo.free()


func _brasa() -> void:
	await _hablar_con(BRASA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Tizones"), "Brasa no lucha antes que sus Tizones (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(nivel.resultados_entrenadores.is_empty(), "…y no empieza ningún combate")

	estado.poner_bandera(&"entrenador_barranco_chispa")
	estado.poner_bandera(&"entrenador_barranco_hollin")
	await _hablar_con(BRASA)
	var pc: Node = null
	for i: int in 900:
		pc = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	comprobar(pc != null and pc.motor != null, "Con los Tizones vencidos, Brasa lucha")
	if pc == null or pc.motor == null:
		return
	var antes_del_ultimo: Array = pc.motor.textos_entre_dinos.get(1, [])
	comprobar(antes_del_ultimo.size() == 2 and String(antes_del_ultimo[1]).contains("Criolophus"), "Antes de su último dino, Brasa entra a hablar")
	comprobar(pc.motor.dinos_rivales.size() == 2, "Brasa lleva Pachydomo y Criolophus")
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "El jugador vence a Brasa")
	comprobar(estado.cantidad_objeto(Objetos.LENA_TRIBU) == 1 and estado.bandera(&"lena_tribu_recibida"), "Brasa entrega la Leña de la tribu")
	comprobar(not jugador.bloqueado, "El jugador puede moverse después")

	await _hablar_con(BRASA)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("que lo use la tribu"), "Después, Brasa ya no lucha")
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.LENA_TRIBU) == 1 and nivel.resultados_entrenadores.size() == 1, "…ni da otra leña")
