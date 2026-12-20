extends PruebaNivel
## Hito 22 (Dino-dots 2): Forja de Obsidiana (historia.md, capítulo 4, escenas 6-7; mundo.md 11, mapa 4). Se
## llega del cañón por el oeste. Con las jaulas cerradas, los hornos están fríos y Óxido no lucha. Abiertas, los
## hornos se encienden uno a uno. Vencidos los 2 guerreros y Óxido, llega Ocre: los mellizos hacen las paces,
## Óxido da la Red metálica y el Martillo de obsidiana y la tribu, el último inicial.

const ESCENA_CANON: String = "res://scenes/niveles/canon_huesos.tscn"
const ESCENA_FORJA: String = "res://scenes/niveles/forja_obsidiana.tscn"
const RUTA_PRUEBA: String = "user://prueba_forja.json"
const RUTA_FUEGO: String = "res://assets/sprites/mapas/forja_obsidiana_fuego.png"
const OXIDO: Vector2i = Vector2i(16, 6)
const HERRERO: Vector2i = Vector2i(12, 10)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 22
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.anotar_capturado(&"mozza")   # la cría del Abuelo Remo
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "rival_dunas_hecho", "oasis_presa_abierta",
			"lider_ocre_vencida", "trofeo_sol_arena", "buitre_espina_vencida"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _frio()
	await _llegada()
	await _guerreros()
	await _oxido()
	await _volver()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for clave: String in ["forja_obsidiana", "forja_carpa_rufina", "forja_carpa_harry"]:
		comprobar(String(estado.ESCENARIOS.get(clave, "")).begins_with("Desierto · "), "%s tiene nombre para Continuar" % clave)
	for imagen: String in ["mapas/forja_obsidiana", "mapas/forja_obsidiana_fuego", "ui/combate_oxido", "ui/objetos/martillo_obsidiana",
			"personajes/herrero", "personajes/aprendiz", "personajes/oxido", "personajes/guerrero_de_la_forja",
			"personajes/guerrera_de_la_forja"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	comprobar(Objetos.MARTILLO_OBSIDIANA in Objetos.ORDEN, "El Martillo de obsidiana está en la bolsa de trofeos")
	var especies: Array = Salvajes.tabla("forja_obsidiana", Vector2i(26, 16)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"minmetal" in especies and &"carnivex" in especies and &"ankylomaza" in especies,
		"Entre el matorral de la Forja salen Minmetal, Carnivex y, raro, Ankylomaza (%s)" % [especies])


## Antes de abrir las jaulas: hornos fríos y Óxido no lucha.
func _frio() -> void:
	estado.punto_entrada = &"Oeste"
	await _cargar_nivel(ESCENA_FORJA)
	nivel.prob_encuentro = 0
	comprobar(not estado.bandera(&"forja_hornos_encendidos") and nivel.get_node("Fondo").texture != TexturaHD.cargar(RUTA_FUEGO),
		"Sin los dinos de Fuego, los hornos están fríos")
	comprobar(not nivel.get_node("Entidades/Ocre").visible, "Ocre todavía no está")
	await _hablar_con(OXIDO)
	comprobar(_texto_dialogo().contains("Buitres"), "Óxido no lucha con los hornos fríos (%s)" % _texto_dialogo())
	await _hasta_libre()
	comprobar(not estado.bandera(&"lider_oxido_vencido"), "…y no hubo combate")


func _llegada() -> void:
	estado.poner_bandera(&"canon_jaulas_abiertas")
	estado.punto_entrada = &"Este"
	await _cargar_nivel(ESCENA_CANON)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(28, 17), Vector2i.RIGHT)
	await _fisica(2)
	await _salir_hacia(&"mover_derecha")
	comprobar(current_scene.scene_file_path == ESCENA_FORJA and jugador.casilla == Vector2i(1, 12),
		"Del cañón se llega a la Forja por el oeste (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"forja_alcanzada"), "Queda apuntado que se llegó a la Forja")
	nivel.prob_encuentro = 0
	for i: int in 6000:
		if estado.bandera(&"forja_hornos_encendidos") and not jugador.bloqueado and not dialogo.activo:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
	comprobar(estado.bandera(&"forja_hornos_encendidos"), "Los dinos vuelven y los hornos se encienden")
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar(RUTA_FUEGO), "…con el dibujo de los hornos ardiendo")
	comprobar(nivel._resplandores.size() == 4, "…y un resplandor que tiembla en cada boca")
	comprobar(estado.bandera(&"forja_herrero_gracias"), "El herrero da las gracias a su manera")
	comprobar(jugador.camara.offset == Vector2.ZERO and not jugador.bloqueado, "La cámara vuelve al jugador y se puede andar")
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc and npc.visible:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in ["Aprendiz", "Guerrero", "Guerrera", "Oxido"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	comprobar(not nivel.get_node("Salidas/SalidaEste").activa, "Sin vencer a Óxido, la tribu no deja ir a los Campos de Ceniza")
	await _hablar_con(HERRERO)
	comprobar(_texto_dialogo().contains("caliente"), "Luego el herrero habla del metal (%s)" % _texto_dialogo())
	await _hasta_libre()


func _guerreros() -> void:
	await _hablar_con(OXIDO)
	comprobar(_texto_dialogo().contains("guerreros"), "Óxido pide vencer antes a sus guerreros (%s)" % _texto_dialogo())
	await _hasta_libre()
	var pc: Node = await _empezar_combate_desde(Vector2i(13, 7), Vector2i.UP)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 2, "El Guerrero de la Forja lucha")
	if pc != null:
		comprobar(pc._opciones.get("escenario", "") == "oxido", "…delante del fondo de la Forja")
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	pc = await _empezar_combate_desde(Vector2i(21, 6), Vector2i.RIGHT)
	comprobar(pc != null, "La Guerrera de la Forja lucha")
	if pc != null:
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()


func _oxido() -> void:
	var pc: Node = await _empezar_combate_desde(Vector2i(16, 7), Vector2i.UP)
	comprobar(pc != null and pc.motor.dinos_rivales.size() == 5, "Óxido lucha con cinco dinos")
	if pc != null:
		comprobar(pc._opciones.get("modo_ia", "") == IaRival.MODO_LIDER, "…como líder")
		await _jugar_combate(&"resultados_entrenadores")
	await _hasta_libre()
	comprobar(estado.bandera(&"lider_oxido_vencido") and estado.ultimo_rival == "Óxido", "Óxido queda vencido")
	comprobar(estado.bandera(&"forja_mellizos") and nivel.get_node("Entidades/Ocre").visible, "Llega Ocre y los mellizos hacen las paces")
	comprobar(estado.cantidad_objeto(Objetos.RED_METALICA) == 1, "Óxido da una Red metálica")
	comprobar(estado.cantidad_objeto(Objetos.MARTILLO_OBSIDIANA) == 1 and estado.bandera(&"trofeo_martillo_obsidiana"),
		"…y el Martillo de obsidiana")
	comprobar(estado.dino_capturado(&"trice") and estado.bandera(&"forja_regalo_inicial"), "La tribu da el último inicial (Trice)")
	var cria: bool = false
	for dino: DinoInstancia in estado.equipo:
		cria = cria or (dino.especie.id == &"trice" and dino.nivel == 10)
	comprobar(cria, "…una cría a nivel 10, en el equipo")
	comprobar(not jugador.bloqueado, "El jugador vuelve a moverse")
	var ids: Array = nivel.articulos_harry().map(func(a: Dictionary) -> StringName: return a["id"])
	comprobar(Objetos.MEGAPOCION in ids and Objetos.RED_HUESO in ids, "Harry vende Megapoción y Red de hueso")


## Al volver: hornos encendidos, Ocre junto a su hermano y nada se da dos veces.
func _volver() -> void:
	estado.punto_entrada = &"Oeste"
	await _cargar_nivel(ESCENA_FORJA)
	nivel.prob_encuentro = 0
	await _hasta_libre()
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar(RUTA_FUEGO), "Los hornos siguen ardiendo")
	var este: Node = nivel.get_node("Salidas/SalidaEste")
	comprobar(este.activa and este.destino == "res://scenes/niveles/campos_de_ceniza.tscn" and este.punto_destino == &"Oeste",
		"Vencido Óxido, al este se va a los Campos de Ceniza")
	comprobar(nivel.get_node("Entidades/Ocre").visible and nivel.get_node("Entidades/Ocre").casilla == Vector2i(15, 7),
		"Ocre se queda junto a Óxido")
	await _hablar_con(OXIDO)
	comprobar(_texto_dialogo().contains("Tú decides"), "Óxido ya solo habla del martillo (%s)" % _texto_dialogo())
	await _hasta_libre()
	comprobar(estado.cantidad_objeto(Objetos.MARTILLO_OBSIDIANA) == 1 and estado.cantidad_objeto(Objetos.RED_METALICA) == 1,
		"El trofeo y la red se dan una sola vez")


func _hablar_desde(casilla: Vector2i, direccion: Vector2i) -> void:
	jugador.colocar(casilla, direccion)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)


func _empezar_combate_desde(casilla: Vector2i, direccion: Vector2i) -> Node:
	await _hablar_desde(casilla, direccion)
	_fuerza(true)
	for i: int in 1500:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			return pc
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	return null


## Pasa los textos hasta que el jugador vuelve a moverse.
func _hasta_libre() -> void:
	for i: int in 6000:
		if not jugador.bloqueado and not dialogo.activo and not autoload("Transicion").ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
