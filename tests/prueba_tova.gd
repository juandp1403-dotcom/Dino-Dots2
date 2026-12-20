extends PruebaNivel
## Hito 29 (Dino-dots 2): la Subida a Tova y el cráter (mundo.md 12, mapa 5; historia.md, capítulo 5, escena 8, y
## leyenda de Ceniza Vieja). Tras vencer a Lumbre se abre el puente de Ciudad Ceniza. La subida tiene tres
## entrenadores, ceniza con Jabalodon y Entherror y el refugio de Ceniza Vieja, que cuenta la leyenda. Arriba, en el
## cráter, Lavasuchus nada en la lava y lucha a nivel 30.

const DIR: String = "res://scenes/niveles/%s.tscn"
const RUTA_PRUEBA: String = "user://prueba_tova.json"

## Legendario usa EstadoJuego, que no existe al compilar la prueba: se carga al empezar.
var L: GDScript


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	L = load("res://scripts/niveles/legendario.gd")
	rng.seed = 29
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	# Contra el fuego, uno de agua de nivel 30 delante.
	estado.equipo.insert(0, estado.crear_dino(&"ictiorey", 30))
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "ciudad_ceniza_alcanzada"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _puente()
	await _subida()
	await _crater()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	for imagen: String in ["mapas/subida_tova", "mapas/crater_tova", "ui/combate_crater", "personajes/ceniza_vieja"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	for escena: String in ["subida_tova", "crater_tova"]:
		comprobar(String(estado.ESCENARIOS.get(escena, "")).begins_with("Volcanes · "), "%s tiene nombre para Continuar" % escena)
	var especies: Array = Salvajes.tabla("subida_tova", Vector2i(5, 16)).map(func(e: Dictionary) -> StringName: return e["especie"])
	for especie: StringName in [&"dracobeast", &"arctodus", &"angusurus", &"pyrobeast", &"jabalodon", &"entherror"]:
		comprobar(especie in especies, "En la ceniza de la subida sale %s" % especie)


## El puente de Ciudad Ceniza: cerrado hasta vencer a Lumbre; luego lleva a la subida.
func _puente() -> void:
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(DIR % "ciudad_ceniza")
	comprobar(not nivel.get_node("Salidas/SalidaTova").activa, "Antes de Lumbre, el puente de Tova está cerrado")
	estado.poner_bandera(&"lider_lumbre_vencida")
	estado.poner_bandera(&"trofeo_brasa_eterna")
	await _cargar_nivel(DIR % "ciudad_ceniza")
	nivel.prob_encuentro = 0
	var salida: Node = nivel.get_node("Salidas/SalidaTova")
	comprobar(salida.activa and salida.destino == DIR % "subida_tova" and salida.punto_destino == &"Sur",
		"Vencida Lumbre, el puente lleva a la Subida a Tova")
	jugador.colocar(Vector2i(17, 1), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(nivel.scene_file_path == DIR % "subida_tova" and jugador.casilla == Vector2i(17, 18),
		"Subiendo se llega por abajo, por el puente de lava (%s %s)" % [nivel.scene_file_path.get_file(), jugador.casilla])


func _subida() -> void:
	nivel.prob_encuentro = 0
	comprobar(estado.bandera(&"tova_alcanzada"), "Queda apuntado que se llegó a la subida")
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == DIR % "ciudad_ceniza" and sur.punto_destino == &"Tova", "Por abajo se vuelve a Ciudad Ceniza")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.destino == DIR % "crater_tova" and norte.punto_destino == &"Sur", "Por arriba se sube al cráter")
	for npc: String in ["Guardian1", "Guardian2", "Explorador"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + npc)) != null, "%s tiene retrato de combate" % npc)
	# El guardián de abajo vigila el camino: al pasar por delante, reta.
	jugador.colocar(Vector2i(8, 14), Vector2i.RIGHT)
	await _fisica(2)
	await _mantener(&"mover_derecha", 24)
	_fuerza(true)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence al guardián de abajo")
	comprobar(estado.bandera(&"tova_guardian_1"), "Queda apuntado el guardián vencido")
	# Ceniza Vieja, junto a su fogata.
	await _hablar_desde(Vector2i(23, 7), Vector2i.LEFT)
	var leyenda: String = await _leer_hasta_libre()
	comprobar(leyenda.contains("cocodrilo de fuego") and estado.bandera(&"leyenda_ceniza_vieja_oida"),
		"Ceniza Vieja cuenta la leyenda de Lavasuchus")
	await _hablar_desde(Vector2i(23, 7), Vector2i.LEFT)
	comprobar((await _leer_hasta_libre()).contains("cráter"), "Después indica el camino al cráter")
	jugador.colocar(Vector2i(14, 3), Vector2i.UP)
	await _fisica(2)
	await _salir_hacia(&"mover_arriba")
	comprobar(nivel.scene_file_path == DIR % "crater_tova" and jugador.casilla == Vector2i(14, 18),
		"Por las rocas de arriba se entra al cráter, por la escalera de abajo (%s %s)" % [nivel.scene_file_path.get_file(), jugador.casilla])


func _crater() -> void:
	nivel.prob_encuentro = 0
	var sur: Node = nivel.get_node("Salidas/SalidaSur")
	comprobar(sur.destino == DIR % "subida_tova" and sur.punto_destino == &"Norte", "Bajando se vuelve a la subida, por arriba")
	comprobar(nivel._escenario_combate() == "crater", "En el cráter se lucha sobre la lava")
	var legendario: Node = nivel.get_node_or_null("Entidades/Legendario")
	comprobar(legendario != null and legendario.pose != null and legendario.pose.visible and not legendario.cuerpo.visible,
		"Lavasuchus nada sumergido en la lava (su pose del mapa)")
	jugador.colocar(Vector2i(10, 8), Vector2i.LEFT)
	await _fisica(2)
	await _tocar(&"aceptar")
	var pc: Node = null
	for i: int in 3000:
		pc = nivel.get_node_or_null("PantallaCombate")
		if pc != null:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	comprobar(pc != null and pc.motor.rival.dino.especie.id == &"lavasuchus" and pc.motor.rival.dino.nivel == 30,
		"Desde la orilla de la isla, Lavasuchus despierta y lucha a nivel 30")
	if pc != null:
		pc.motor.rival.dino.ps_actual = 1
	await _vencer()
	legendario = nivel.get_node_or_null("Entidades/Legendario")
	comprobar(legendario == null or not legendario.visible, "Tras el combate, Lavasuchus se va")
	estado.poner_bandera(L.bandera_de(&"lavasuchus"))
	await _cargar_nivel(DIR % "crater_tova")
	comprobar(nivel.get_node_or_null("Entidades/Legendario") == null, "Atrapado Lavasuchus, el cráter queda vacío")
	estado.punto_entrada = &"Norte"
	await _cargar_nivel(DIR % "subida_tova")
	await _hablar_desde(Vector2i(23, 7), Vector2i.LEFT)
	comprobar((await _leer_hasta_libre()).contains("Va contigo"), "Ceniza Vieja sabe que Lavasuchus va contigo")


## Pelea el combate salvaje con el mejor movimiento hasta que el jugador queda libre.
func _vencer() -> void:
	for i: int in MAX_CUADROS_COMBATE:
		var pc: Node = nivel.get_node_or_null("PantallaCombate")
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


func _hablar_desde(casilla: Vector2i, direccion: Vector2i) -> void:
	jugador.colocar(casilla, direccion)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(4)


## Pasa los textos con `aceptar` y los devuelve juntos.
func _leer_hasta_libre() -> String:
	var textos: Array[String] = []
	for i: int in 6000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _fisica(2)
			var texto: String = _texto_dialogo().replace("\n", " ")
			if textos.is_empty() or textos[-1] != texto:
				textos.append(texto)
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
	return " ".join(textos)
