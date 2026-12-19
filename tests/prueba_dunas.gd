extends PruebaNivel
## Hito 19 (Dino-dots 2): Dunas Blancas (historia.md, capítulo 4, escena 1; mundo.md 11, mapa 1). Por la orilla
## sur del Pantano se baja a la arena: dos nómadas y el Cazador de las dunas retan al verte pasar, la Mujer sin
## dino cuenta lo de los Buitres y, a mitad del camino, el rival (4.ª batalla, 4 dinos, as 23). El matorral
## escondido tiene a los raros. Al sur, Oasis Hueso todavía no.

const ESCENA_PANTANO: String = "res://scenes/niveles/pantano_relampago.tscn"
const ESCENA_DUNAS: String = "res://scenes/niveles/dunas_blancas.tscn"
const RUTA_PRUEBA: String = "user://prueba_dunas.json"
const NOMADA: Vector2i = Vector2i(16, 3)
const NOMADA_2: Vector2i = Vector2i(19, 10)
const CAZADOR: Vector2i = Vector2i(22, 4)
const MUJER: Vector2i = Vector2i(12, 8)


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 19
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "pantano_hongos_replantados", "lider_centella_vencida"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _llegada()
	await _rival()
	await _entrenadores()
	await _salidas()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("dunas_blancas", "")).begins_with("Desierto · "), "Las Dunas tienen nombre para Continuar")
	for imagen: String in ["mapas/dunas_blancas", "ui/combate_dunas", "personajes/nomada", "personajes/mujer_sin_dino",
			"personajes/cazador_de_las_dunas", "personajes/retratos/nomada", "personajes/retratos/cazador_de_las_dunas"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies := func(casilla: Vector2i) -> Array:
		return Salvajes.tabla("dunas_blancas", casilla).map(func(e: Dictionary) -> StringName: return e["especie"])
	var comun: Array = especies.call(Vector2i(12, 14))
	comprobar(&"phorusrhacos" in comun and &"carnivex" in comun and &"minmetal" in comun and not &"titanis" in comun,
		"En el matorral salen Phorusrhacos, Carnivex y Minmetal (%s)" % [comun])
	var escondido: Array = especies.call(Vector2i(4, 5))
	comprobar(&"hieratorei" in escondido and &"titanis" in escondido, "…y en el escondido, Hieratorei y Titanis (%s)" % [escondido])


## Por la orilla sur del Pantano se baja a las dunas.
func _llegada() -> void:
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_PANTANO)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(8, 18), Vector2i.DOWN)
	await _fisica(2)
	await _salir_hacia(&"mover_abajo")
	comprobar(current_scene.scene_file_path == ESCENA_DUNAS and jugador.casilla == Vector2i(14, 1),
		"Se llega a las Dunas por el norte (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	nivel.prob_encuentro = 0
	_hojas_y_retratos(["Nomada", "Nomada2", "Cazador", "Rival"])
	comprobar(nivel.rival.nombre == estado.nombre_contraparte(), "El rival es el personaje que no se eligió")
	var equipo: Array = nivel.equipo_rival()
	comprobar(equipo.size() == 4 and equipo[3] == [&"styleaf", 23], "El rival trae 4 dinos y su Styleaf de as, a nivel 23 (%s)" % [equipo])
	for par: Array in equipo:
		comprobar(autoload("Catalogo").obtener_especie(par[0]) != null, "%s existe" % par[0])


## A mitad del camino, el rival sube a retar; luchan y se va hacia el sur.
func _rival() -> void:
	jugador.colocar(Vector2i(16, 12), Vector2i.UP)
	await _fisica(2)
	await _mantener(&"mover_arriba", 4)
	var pc: Node = null
	for i: int in 2000:
		pc = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		else:
			await process_frame
	comprobar(pc != null and pc.motor != null, "A mitad de las dunas, el rival reta al jugador")
	if pc == null:
		return
	comprobar(pc.motor.dinos_rivales.size() == 4, "El rival lucha con 4 dinos")
	await _jugar_combate(&"resultados_entrenadores", true)
	for i: int in 3000:
		if not jugador.bloqueado and not dialogo.activo:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(10)
	comprobar(estado.bandera(&"rival_dunas_hecho") and nivel.get_node_or_null("Entidades/Rival") == null,
		"El rival se va hacia el sur y no vuelve")


func _entrenadores() -> void:
	await _cargar_nivel(ESCENA_DUNAS)
	nivel.prob_encuentro = 0
	for casilla: Vector2i in [NOMADA, NOMADA_2, CAZADOR]:
		var pc: Node = await _empezar_combate(casilla)
		comprobar(pc != null, "El entrenador de %s lucha" % casilla)
		if pc != null:
			await _jugar_combate(&"resultados_entrenadores")
		await _cerrar_dialogo()
	comprobar(estado.bandera(&"entrenador_dunas_nomada") and estado.bandera(&"entrenador_dunas_nomada_2")
		and estado.bandera(&"entrenador_dunas_cazador"), "Vence a los dos nómadas y al Cazador de las dunas")
	await _hablar_con(MUJER)
	comprobar(_texto_dialogo().contains("Phorusrhacos"), "La Mujer sin dino cuenta lo de su Phorusrhacos (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


## Al sur, Oasis Hueso todavía no; al norte se vuelve al Pantano.
func _salidas() -> void:
	jugador.colocar(Vector2i(22, 18), Vector2i.DOWN)
	await _fisica(2)
	await _mantener(&"mover_abajo", 2)
	await _esperar(func() -> bool: return dialogo.activo, 300)
	comprobar(dialogo.activo and _texto_dialogo().contains("oasis"), "Al sur, el oasis: próximamente (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(current_scene.scene_file_path == ESCENA_DUNAS, "…y no se sale del mapa")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.destino == ESCENA_PANTANO and norte.punto_destino == &"Sur", "Al norte se vuelve a la orilla del Pantano")


func _hojas_y_retratos(luchan: Array) -> void:
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc and npc.visible:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in luchan:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)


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
