extends PruebaNivel
## Hito 24 (Dino-dots 2): los tres santuarios de los legendarios (historia.md, interludio tras el 6.º líder;
## mundo.md 13). Vencido el 6.º líder se abren los caminos: la Boca del Gran Lago (entre el Río Grande y el
## pantano) deja pasar a la Pirámide del Gran Lago, la niebla del Bosque Hondo se levanta hacia el Bosque
## encantado y el Lago de la Cumbre ya se alcanza volando. Gigantopitlán, Silvatherium y Yutyrano esperan en
## cada uno.

const DIR: String = "res://scenes/niveles/%s.tscn"
const RUTA_PRUEBA: String = "user://prueba_santuarios.json"

## MapaMundo y Legendario usan EstadoJuego, que no existe al compilar la prueba: se cargan al empezar.
var M: GDScript
var L: GDScript


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	M = load("res://scripts/datos/mapa_mundo.gd")
	L = load("res://scripts/niveles/legendario.gd")
	rng.seed = 24
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"mozza")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _cerrados()
	estado.poner_bandera(&"santuarios_abiertos")
	estado.poner_bandera(&"rio_encantado_visto")
	await _caminos()
	await _piramide()
	await _cumbre()
	await _encantado()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for id: String in ["boca_gran_lago", "piramide_lago", "bosque_encantado", "lago_cumbre", "cima_helada"]:
		comprobar(String(estado.ESCENARIOS.get(id, "")) != "", "%s tiene nombre para Continuar" % id)
		comprobar(ResourceLoader.exists("res://assets/sprites/mapas/%s.png" % id), "Existe el mapa %s" % id)
		comprobar(Salvajes.tabla(id, Vector2i(10, 10)).size() > 0 or Salvajes.tabla(id + "_agua", Vector2i(10, 10)).size() > 0,
			"%s tiene salvajes" % id)
	for imagen: String in ["mapas/boca_gran_lago_abierto", "mapas/bosque_hondo_2_abierto", "ui/combate_piramide",
			"ui/combate_encantado", "ui/combate_cumbre", "personajes/abuelo_nevisca", "personajes/guardian_jaguar",
			"personajes/guardian_aguila", "personajes/madre_musgo", "personajes/tonalli", "personajes/recolector",
			"personajes/recolectora_de_savia", "personajes/retratos/guardian_jaguar", "personajes/retratos/guardian_aguila",
			"personajes/retratos/recolector", "personajes/retratos/recolectora_de_savia"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var piramide: Array = Salvajes.tabla("piramide_lago", Vector2i(10, 10)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"wakaleo" in piramide and &"thylacoleo" in piramide, "En la pirámide salen Wakaleo y, raro, Thylacoleo")
	comprobar(not M.abierto_por_aire(&"lago_cumbre") and not M.con_corona(&"lago_cumbre"), "Sin VOLAR no se vuela a la cumbre ni sale la corona")
	estado.poner_bandera(&"habilidad_volar")
	comprobar(M.abierto_por_aire(&"lago_cumbre") and M.con_corona(&"lago_cumbre"), "Con VOLAR, el Lago de la Cumbre se puede volar y lleva la corona del Yutyrano")
	estado.poner_bandera(&"legendario_yutyrano_atrapado")
	comprobar(not M.con_corona(&"lago_cumbre"), "Atrapado el Yutyrano, la corona se quita")
	estado.poner_bandera(&"legendario_yutyrano_atrapado", false)


## Antes del 6.º líder: la cuerda de la Boca cierra el paso y la niebla cierra el río del Bosque Hondo.
func _cerrados() -> void:
	await _cargar_nivel(DIR % "boca_gran_lago")
	nivel.prob_encuentro = 0
	comprobar(not nivel.paso_abierto(), "La cuerda de los guardianes cierra el paso al Gran Lago")
	nivel.hablar_en_la_barrera()
	await _fisica(30)
	comprobar(dialogo.activo and _texto_dialogo() != "", "Los guardianes explican por qué no dejan pasar (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _cargar_nivel(DIR % "bosque_hondo_2")
	nivel.prob_encuentro = 0
	comprobar(not nivel.niebla_levantada() and _agua_libre_tras_la_niebla() == 0, "Con niebla, el río del Bosque Hondo está cerrado")


func _agua_libre_tras_la_niebla() -> int:
	var obstaculos: TileMapLayer = nivel.get_node("Obstaculos")
	var libres: int = 0
	for y: int in 20:
		for x: int in range(nivel.COLUMNA_NIEBLA, 30):
			if nivel.en_agua(Vector2i(x, y)) and obstaculos.get_cell_source_id(Vector2i(x, y)) == -1:
				libres += 1
	return libres


func _salida(nombre: String, escena: String, punto: StringName) -> void:
	var salida: Node = nivel.get_node("Salidas/" + nombre)
	comprobar(salida.activa and salida.destino == DIR % escena and salida.punto_destino == punto,
		"%s lleva a %s (%s)" % [nombre, escena, punto])


func _caminos() -> void:
	comprobar(M.abierto_por_aire(&"lago_cumbre"), "Ya se puede volar al Lago de la Cumbre")
	await _cargar_nivel(DIR % "rio_grande")
	_salida("SalidaSur", "boca_gran_lago", &"Norte")
	await _cargar_nivel(DIR % "boca_gran_lago")
	nivel.prob_encuentro = 0
	comprobar(nivel.paso_abierto(), "Abierto el paso, la cuerda ya no está")
	_salida("SalidaNorte", "rio_grande", &"Sur")
	_salida("SalidaEste", "pantano_relampago", &"Rio")
	_salida("SalidaOeste1", "piramide_lago", &"Este")
	await _cargar_nivel(DIR % "pantano_relampago")
	_salida("SalidaOeste2", "boca_gran_lago", &"Este")
	await _cargar_nivel(DIR % "piramide_lago")
	_salida("SalidaEste1", "boca_gran_lago", &"Oeste")
	await _cargar_nivel(DIR % "bosque_hondo_2")
	nivel.prob_encuentro = 0
	comprobar(nivel.niebla_levantada() and _agua_libre_tras_la_niebla() > 0, "Levantada la niebla, el río sigue hacia el este")
	_salida("SalidaEste1", "bosque_encantado", &"Oeste")
	await _cargar_nivel(DIR % "bosque_encantado")
	_salida("SalidaOeste", "bosque_hondo_2", &"Este")
	await _cargar_nivel(DIR % "lago_cumbre")
	comprobar(nivel.get_node_or_null("Salidas/SalidaSur") == null and nivel.get_node_or_null("Entidades/Cosa_22_26") != null \
			and not jugador.casilla_libre(Vector2i(22, 26)), "Un alud dibujado tapa el sendero del sur y se puede examinar: solo se sale volando")
	_salida("SalidaNorte", "cima_helada", &"Sur")
	await _cargar_nivel(DIR % "cima_helada")
	_salida("SalidaSur", "lago_cumbre", &"Norte")


## Los cuatro guardianes retan uno tras otro al pisar la escalinata; un reto a medias vuelve a empezar.
func _piramide() -> void:
	estado.poner_bandera(&"guardian_piramide_1")
	estado.punto_entrada = &"Este"
	await _cargar_nivel(DIR % "piramide_lago")
	nivel.prob_encuentro = 0
	comprobar(not estado.bandera(&"guardian_piramide_1"), "Un reto a medias no cuenta: se empieza por el primero")
	for npc: String in ["Tonalli", "Guardian1", "Guardian2", "Guardian3", "Guardian4"]:
		comprobar(nivel.get_node("Entidades/" + npc).textura != null, "%s tiene su hoja" % npc)
	await _hablar_con(Vector2i(23, 14))
	await _hasta_libre()
	comprobar(estado.bandera(&"leyenda_tonalli_oida"), "Tonalli cuenta la leyenda de Gigantopitlán")
	jugador.colocar(Vector2i(14, 14), Vector2i.UP)
	await _fisica(2)
	await _tocar(&"mover_arriba")
	await _fisica(10)
	for i: int in 4:
		comprobar(await _jugar_combate(&"resultados_entrenadores", true) == [MotorCombate.Resultado.VICTORIA],
			"Se vence al guardián %d" % (i + 1))
	await _hasta_libre()
	comprobar(estado.bandera(&"guardianes_piramide_vencidos"), "Vencidos los cuatro, dejan subir")
	await _legendario(Vector2i(14, 5), &"gigantopitlan")


func _cumbre() -> void:
	estado.punto_entrada = &"Aterrizaje"
	await _cargar_nivel(DIR % "lago_cumbre")
	nivel.prob_encuentro = 0
	await _hablar_con(nivel.get_node("Entidades/Nevisca").casilla)
	await _hasta_libre()
	comprobar(estado.bandera(&"leyenda_nevisca_oida"), "Nevisca cuenta la leyenda de Yutyrano")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(DIR % "cima_helada")
	nivel.prob_encuentro = 0
	await _legendario(Vector2i(15, 6), &"yutyrano")


func _encantado() -> void:
	estado.punto_entrada = &"Aterrizaje"
	await _cargar_nivel(DIR % "bosque_encantado")
	nivel.prob_encuentro = 0
	for npc: String in ["Recolectora", "Recolector", "Recolectora2"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + npc)) != null, "%s tiene retrato de combate" % npc)
	await _hablar_con(Vector2i(9, 9))
	await _hasta_libre()
	comprobar(estado.bandera(&"leyenda_musgo_oida"), "Madre Musgo cuenta la leyenda de Silvatherium")
	await _legendario(Vector2i(20, 10), &"silvatherium")


## Se le habla desde abajo: despierta, ruge y empieza el combate. Vencido o atrapado, se va; si se atrapó,
## al volver el santuario está vacío.
func _legendario(cuerpo: Vector2i, especie: StringName) -> void:
	_fuerza(true)  # los combates de antes lo subieron de nivel (y le devolvieron sus estadísticas)
	comprobar(nivel.get_node_or_null("Entidades/Legendario") != null, "%s espera en su santuario" % especie)
	await _hablar_con(cuerpo)
	var pc: Node = null
	for i: int in 3000:
		pc = nivel.get_node_or_null("PantallaCombate")
		if pc != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	comprobar(pc != null and pc.motor.rival.dino.especie.id == especie, "Al hablarle, %s despierta y lucha" % especie)
	# Se cura casi tanto como se le quita (Silvatherium): aquí solo importa que despierte, luche y se vaya.
	if pc != null:
		pc.motor.rival.dino.ps_actual = 1
	await _vencer_salvaje()
	var legendario: Node = nivel.get_node_or_null("Entidades/Legendario")
	comprobar(legendario == null or not legendario.visible, "Tras el combate, %s se va" % especie)
	estado.poner_bandera(L.bandera_de(especie))
	await _cargar_nivel(nivel.scene_file_path)
	comprobar(nivel.get_node_or_null("Entidades/Legendario") == null, "Atrapado %s, ya no vuelve" % especie)


var _registro: Array[String] = []


func _vencer_salvaje() -> void:
	_registro.clear()
	for i: int in MAX_CUADROS_COMBATE:
		if nivel != current_scene:
			comprobar(false, "El combate no cambia de mapa (%s; %s)" % [current_scene.scene_file_path, _registro])
			nivel = current_scene
			jugador = nivel.get_node("Entidades/Jugador")
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
		if pc != null and pc.motor != null:
			var linea: String = "%s %d/%d vs %s %d/%d" % [pc.motor.jugador.dino.especie.id, pc.motor.jugador.dino.ps_actual,
				pc.motor.jugador.dino.stats.get("ps", 0), pc.motor.rival.dino.especie.id, pc.motor.rival.dino.ps_actual,
				pc.motor.rival.dino.stats.get("ps", 0)]
			if _registro.is_empty() or _registro[-1] != linea:
				_registro.append(linea)
		if pc == null and not dialogo.activo and not jugador.bloqueado and not transicion.ocupada:
			break
		if pc != null and pc.menu_movimientos.activo:
			var objetivo: int = _mejor_movimiento(pc.motor)
			while pc.menu_movimientos.activo and pc.menu_movimientos.indice != objetivo:
				await _tocar(&"mover_abajo" if pc.menu_movimientos.indice < objetivo else &"mover_arriba")
			await _tocar(&"aceptar")
			continue
		if pc != null and pc.menu_acciones.activo and pc.menu_acciones.indice != 0:
			await _tocar(&"mover_arriba" if pc.menu_acciones.indice >= 2 else &"mover_izquierda")
			continue
		await _tocar(&"aceptar")
	await _fisica(4)


func _hasta_libre() -> void:
	for i: int in 6000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
