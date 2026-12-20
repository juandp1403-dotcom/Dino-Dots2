extends PruebaNivel
## Hito 25 (Dino-dots 2): Termas del Vapor (historia.md, capítulo 5, escenas 2-3; mundo.md 12, mapa 2 y 12.1). Se
## llega desde los Campos de Ceniza. Los Vapores tapan las pozas: Toalla y Rodaja vigilan y Bruma, en la Gran
## Terma, solo lucha tras ellos. Vencida, las pozas se destapan y bañarse cura al equipo. Lumbre no lucha "sin su
## baño". Greda cambia dinos por dinos de Tierra al azar, según el que se ofrece. Arriba, el Risco (próximamente).

const ESCENA_CAMPOS: String = "res://scenes/niveles/campos_de_ceniza.tscn"
const ESCENA_TERMAS: String = "res://scenes/niveles/termas_del_vapor.tscn"
const RUTA_PRUEBA: String = "user://prueba_termas.json"
const TOALLA: Vector2i = Vector2i(13, 8)
const RODAJA: Vector2i = Vector2i(16, 8)
const BRUMA: Vector2i = Vector2i(14, 6)
const LUMBRE: Vector2i = Vector2i(24, 17)

## Greda usa Catalogo y EstadoJuego, que no existen al compilar la prueba: se carga al empezar.
var G: GDScript


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	G = load("res://scripts/niveles/greda.gd")
	rng.seed = 25
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"mozza")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_oxido_vencido", "campos_ceniza_alcanzado"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	_greda_reglas()
	await _llegada()
	await _antes()
	await _vapores()
	await _bano()
	await _greda()
	await _volver()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	comprobar(String(estado.ESCENARIOS.get("termas_del_vapor", "")).begins_with("Volcanes · "), "Las Termas tienen nombre para Continuar")
	for imagen: String in ["mapas/termas_del_vapor", "mapas/termas_del_vapor_abiertas", "ui/combate_termas",
			"personajes/rufina_volcan", "personajes/harry_volcan", "personajes/toalla", "personajes/rodaja",
			"personajes/bruma", "personajes/lumbre", "personajes/vecino_arrugado", "personajes/senora_del_espejo",
			"personajes/greda_poza", "personajes/retratos/toalla", "personajes/retratos/rodaja", "personajes/retratos/bruma"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/%s.png" % imagen), "Existe %s" % imagen)
	var especies: Array = Salvajes.tabla("termas_del_vapor", Vector2i(25, 10)).map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"arctodus" in especies and &"carnivex" in especies and &"meganflow" in especies,
		"En la hierba de las Termas salen Arctodus, Carnivex y, raro, Meganflow (%s)" % [especies])


## mundo.md 12.1: el grupo depende del dino que se ofrece; nunca la misma especie, ni legendarios, ni una
## evolución por debajo de su nivel.
func _greda_reglas() -> void:
	var catalogo: Node = autoload("Catalogo")
	var mamuthus: Array = G.candidatos(catalogo.obtener_especie(&"mamuthus"), 30)
	comprobar(mamuthus == [&"saberbeast"], "Por un Mamuthus da un SaberBeast, nunca otro Mamuthus (%s)" % [mamuthus])
	comprobar(G.candidatos(catalogo.obtener_especie(&"gigantopitlan"), 30).is_empty(), "No acepta legendarios")
	for id: StringName in catalogo.ids_especies():
		var especie: DinoEspecie = catalogo.obtener_especie(id)
		for nivel: int in [5, 30, 60]:
			for dado: StringName in G.candidatos(especie, nivel):
				var nuevo: DinoEspecie = catalogo.obtener_especie(dado)
				var previa: DinoEspecie = catalogo.preevolucion(nuevo)
				if dado == id or not (nuevo.tipo == "Tierra" or nuevo.tipo_secundario == "Tierra") \
						or (previa != null and nivel < previa.nivel_evolucion):
					comprobar(false, "Greda no daría %s por %s a nivel %d" % [dado, id, nivel])


## Desde los Campos de Ceniza, por el este.
func _llegada() -> void:
	estado.punto_entrada = &"Este"
	await _cargar_nivel(ESCENA_CAMPOS)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(28, 10), Vector2i.RIGHT)
	await _fisica(2)
	await _salir_hacia(&"mover_derecha")
	comprobar(current_scene.scene_file_path == ESCENA_TERMAS and jugador.casilla == Vector2i(1, 10),
		"De los Campos se llega a las Termas por el oeste (%s %s)" % [current_scene.scene_file_path.get_file(), jugador.casilla])
	comprobar(estado.bandera(&"termas_alcanzadas"), "Queda apuntado que se llegó a las Termas")
	nivel.prob_encuentro = 0
	var oeste: Node = nivel.get_node("Salidas/SalidaOeste")
	comprobar(oeste.destino == ESCENA_CAMPOS and oeste.punto_destino == &"Este", "Por el oeste se vuelve a los Campos")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.activa and norte.destino == "res://scenes/niveles/risco_fumarolas.tscn" and norte.punto_destino == &"Sur",
		"La escalera de arriba sube al Risco de las Fumarolas y se llega por abajo")
	for npc: Node in nivel.get_node("Entidades").get_children():
		if npc.name != "Jugador" and "textura" in npc:
			comprobar(npc.textura != null, "%s tiene su hoja" % npc.name)
	for nombre: String in ["Toalla", "Rodaja", "Bruma"]:
		comprobar(nivel.retrato_de(nivel.get_node("Entidades/" + nombre)) != null, "%s tiene retrato de combate" % nombre)
	comprobar(nivel.get_node_or_null("Greda") != null, "Greda asoma de su poza de barro")


func _antes() -> void:
	await _hablar_con(LUMBRE)
	await _hasta_ultimo_texto()
	await _tocar(&"aceptar")
	await _hasta_ultimo_texto()
	comprobar(_texto().contains("Ciudad Ceniza"), "Lumbre no lucha sin su baño (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_con(BRUMA)
	comprobar(_texto_dialogo().contains("Vapores"), "Bruma no lucha antes que sus Vapores (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_desde(Vector2i(8, 9), Vector2i.DOWN)
	comprobar(_texto_dialogo().contains("tapada"), "Las pozas están tapadas (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func _vapores() -> void:
	for casilla: Vector2i in [TOALLA, RODAJA]:
		await _hablar_con(casilla)
		comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA],
			"Se vence al Vapor de %s" % casilla)
	comprobar(estado.bandera(&"vapor_toalla") and estado.bandera(&"vapor_rodaja"), "Toalla y Rodaja, vencidos")
	_fuerza(true)
	await _hablar_con(BRUMA)
	comprobar(await _jugar_combate(&"resultados_entrenadores") == [MotorCombate.Resultado.VICTORIA], "Se vence a Bruma")
	comprobar(estado.bandera(&"termas_abiertas"), "Vencida Bruma, las termas se abren")
	comprobar(nivel.get_node("Fondo").texture == TexturaHD.cargar(nivel.RUTA_ABIERTAS), "El dibujo ya muestra las pozas sin tapas")


## Bañarse en cualquier poza cura al equipo.
func _bano() -> void:
	for dino: RefCounted in estado.equipo:
		dino.ps_actual = 1
	await _hablar_desde(Vector2i(8, 9), Vector2i.DOWN)
	await _hasta_pregunta()
	await _responder(0)
	await _hasta_libre()
	var curados: bool = true
	for dino: RefCounted in estado.equipo:
		curados = curados and dino.ps_actual == dino.ps_max()
	comprobar(curados, "Bañarse en una poza cura al equipo")


func _greda() -> void:
	await _hablar_desde(Vector2i(8, 15), Vector2i.DOWN)
	comprobar(_texto_dialogo().contains("Barro"), "Greda habla del barro (%s)" % _texto_dialogo())
	await _hasta_pregunta()
	await _responder(1)
	await _cerrar_dialogo()
	comprobar(not dialogo.activo and not jugador.bloqueado, "Si no se quiere cambiar, Greda se despide")


func _volver() -> void:
	estado.punto_entrada = &"Oeste"
	await _cargar_nivel(ESCENA_TERMAS)
	nivel.prob_encuentro = 0
	await _hablar_desde(Vector2i(11, 9), Vector2i.LEFT)
	await _hasta_ultimo_texto()
	comprobar(_texto().contains("diez años"), "El vecino ya se bañó (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _hablar_con(LUMBRE)
	comprobar(_texto_dialogo().contains("radiante"), "Lumbre espera en Ciudad Ceniza (%s)" % _texto_dialogo())
	await _cerrar_dialogo()


func _texto() -> String:
	return _texto_dialogo().replace("\n", " ")


func _hasta_libre() -> void:
	for i: int in 6000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)


func _hablar_desde(casilla: Vector2i, direccion: Vector2i) -> void:
	jugador.colocar(casilla, direccion)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _fisica(6)
