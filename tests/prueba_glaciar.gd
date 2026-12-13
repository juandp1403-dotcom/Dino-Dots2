extends PruebaNivel
## Hito 9 (Dino-dots 2): el Paso del Glaciar, la cueva helada de 3 mapas entre Colmillo Blanco y el bosque.
## El hielo resbala; los objetos están dentro de cráneos; en la Sala de los cráneos hay curas de estado y un
## explorador; a la salida espera el rival, que lucha y, gane o pierda el jugador, se va al bosque.

const ESCENA_1: String = "res://scenes/niveles/glaciar_1.tscn"
const ESCENA_2: String = "res://scenes/niveles/glaciar_2.tscn"
const ESCENA_3: String = "res://scenes/niveles/glaciar_3.tscn"
const ESCENA_COLMILLO: String = "res://scenes/niveles/colmillo_blanco.tscn"
const RUTA_PRUEBA: String = "user://prueba_glaciar.json"
const CRANEO_1: Vector2i = Vector2i(10, 12)       # Poción, sobre el hielo del mapa 1
const CRANEO_ANTIDOTO: Vector2i = Vector2i(19, 6)  # dibujado en la Sala de los cráneos
const EXPLORADOR: Vector2i = Vector2i(18, 12)
const BANDERA_RIVAL: StringName = &"rival_glaciar_hecho"


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 9
	estado.nueva_partida("hombre", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "lider_nevra_vencida"]:
		estado.poner_bandera(StringName(bandera))
	_fuerza(true)
	_datos()
	await _mapa_1()
	await _mapa_2()
	await _mapa_3()
	await _rival_pierde_el_jugador()
	_limpiar(RUTA_PRUEBA)


func _datos() -> void:
	var mochila: GDScript = load("res://scripts/ui/pantalla_mochila.gd")
	var curas: Dictionary = {Objetos.HOJA_CALMANTE: "paralizado", Objetos.UNGUENTO: "congelado", Objetos.ANTIDOTO: "envenenado"}
	for id: StringName in curas:
		comprobar(Objetos.cura_estado(id) == curas[id], "%s cura «%s»" % [Objetos.nombre(id), curas[id]])
		comprobar(id in Objetos.EN_COMBATE and id in mochila.CONTENIDO[mochila.Bolsillo.CURAS], "%s se usa en combate y va en el bolsillo de CURAS" % Objetos.nombre(id))
		comprobar(ResourceLoader.exists(mochila.RUTA_ICONO % id), "%s tiene icono" % Objetos.nombre(id))
	var dino: Object = estado.equipo[0]
	comprobar(not Objetos.sirve(Objetos.ANTIDOTO, dino), "Un dino sano no necesita Antídoto")
	dino.estado = "envenenado"
	comprobar(Objetos.sirve(Objetos.ANTIDOTO, dino) and not Objetos.sirve(Objetos.HOJA_CALMANTE, dino), "Envenenado, sirve el Antídoto y no la Hoja calmante")
	dino.estado = ""
	comprobar(Objetos.articulo(Objetos.ANTIDOTO) == "un" and Objetos.articulo(Objetos.POCION) == "una", "Cada objeto con su artículo")
	for mapa: String in ["glaciar_1", "glaciar_2", "glaciar_3"]:
		comprobar(estado.ESCENARIOS.get(mapa, "") == "Tundra · Paso del Glaciar", "%s tiene nombre para Continuar" % mapa)
	var pared: Array = Salvajes.tabla("glaciar_1", Vector2i(4, 10))
	var comun: Array = Salvajes.tabla("glaciar_1", Vector2i(22, 13))
	var especies: Array = pared.map(func(e: Dictionary) -> StringName: return e["especie"])
	comprobar(&"minmetal" in especies and comun.all(func(e: Dictionary) -> bool: return e["especie"] != &"minmetal"), "Minmetal sale solo junto a la pared")
	comprobar((pared + comun).all(func(e: Dictionary) -> bool: return e["min"] >= 8 and e["max"] <= 10), "Salvajes de nivel 8 a 10")
	comprobar(estado.inicial_del_jugador() == &"t_rey" and estado.inicial_del_rival() == &"trice", "El rival tiene el inicial débil contra el del jugador")


func _mapa_1() -> void:
	await _cargar_nivel(ESCENA_1)
	nivel.prob_encuentro = 0
	comprobar(nivel.nombre_mapa() == "glaciar_1" and nivel._escenario_combate() == "glaciar", "La cueva usa el fondo de combate del glaciar")
	comprobar(ResourceLoader.exists("res://assets/sprites/ui/combate_glaciar.png"), "El fondo de combate del glaciar existe")
	comprobar(nivel.hielo != null and nivel.en_hielo(Vector2i(12, 13)) and not nivel.en_hielo(Vector2i(12, 14)), "El mapa sabe dónde hay hielo")
	comprobar(nivel.get_node_or_null("Destellos") != null, "La escarcha brilla en el aire")
	# Patinar: desde el suelo firme, un paso al hielo y sigue solo hasta chocar con la roca.
	jugador.colocar(Vector2i(12, 14), Vector2i.UP)
	await _fisica(2)
	_tecla(&"mover_arriba", true)
	await _esperar(func() -> bool: return jugador.casilla.y <= 13, 300)
	_tecla(&"mover_arriba", false)
	await _esperar(func() -> bool: return not jugador.moviendo and jugador.casilla.y <= 12, 300)
	await _fisica(10)
	comprobar(jugador.casilla == Vector2i(12, 12), "Sobre el hielo se patina hasta chocar (%s)" % jugador.casilla)
	# Cráneos.
	var craneos: Array = nivel.get_node("Entidades").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Craneo"))
	comprobar(craneos.size() == 4, "El mapa 1 tiene 4 cráneos (%d)" % craneos.size())
	comprobar(craneos.all(func(c: Node) -> bool: return c.get_node_or_null("Sprite") != null), "…y se ven en el suelo")
	var pociones: int = estado.cantidad_objeto(Objetos.POCION)
	await _hablar_con(CRANEO_1)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Encontraste una POCIÓN dentro del cráneo"), "Dentro del cráneo hay una Poción (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _fisica(30)
	comprobar(estado.cantidad_objeto(Objetos.POCION) == pociones + 1 and estado.bandera(&"craneo_glaciar_1_pocion_b"), "La Poción va a la mochila")
	comprobar(nivel.get_node_or_null("Entidades/Craneo_10_12") == null, "El cráneo recogido desaparece")
	for nombre: String in ["SalidaSur", "SalidaSur2", "SalidaSur3"]:
		var sur: Node = nivel.get_node("Salidas/" + nombre)
		comprobar(sur.destino == ESCENA_COLMILLO and sur.punto_destino == &"Glaciar", "%s vuelve a Colmillo Blanco" % nombre)
	for nombre: String in ["SalidaNorte", "SalidaNorte2"]:
		var norte: Node = nivel.get_node("Salidas/" + nombre)
		comprobar(norte.destino == ESCENA_2 and norte.punto_destino == &"Sur", "%s lleva a la Sala de los cráneos" % nombre)
	var colmillo: Node = (load(ESCENA_COLMILLO) as PackedScene).instantiate()
	comprobar(colmillo.get_node("Salidas/SalidaGlaciar").destino == ESCENA_1, "Desde Colmillo Blanco la cueva lleva al glaciar")
	colmillo.free()
	await _cargar_nivel(ESCENA_1)
	comprobar(nivel.get_node_or_null("Entidades/Craneo_10_12") == null, "Al volver, el cráneo ya no está")


func _mapa_2() -> void:
	await _cargar_nivel(ESCENA_2)
	nivel.prob_encuentro = 0
	var craneos: Array = nivel.get_node("Entidades").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Craneo"))
	comprobar(craneos.size() == 4 and craneos.all(func(c: Node) -> bool: return c.get_node_or_null("Sprite") == null), "Los 4 cráneos de la sala ya están en el dibujo")
	await _hablar_con(CRANEO_ANTIDOTO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("Encontraste un ANTÍDOTO"), "En un cráneo hay un Antídoto (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	await _fisica(30)
	comprobar(estado.cantidad_objeto(Objetos.ANTIDOTO) == 1, "El Antídoto va a la mochila")
	comprobar(nivel.get_node_or_null("Entidades/Craneo_19_6") != null, "El cráneo dibujado se queda")
	await _hablar_con(CRANEO_ANTIDOTO)
	await _hasta_ultimo_texto()
	comprobar(_texto_dialogo().contains("vacío"), "…pero ya está vacío (%s)" % _texto_dialogo())
	await _cerrar_dialogo()
	comprobar(estado.cantidad_objeto(Objetos.ANTIDOTO) == 1, "…y no da otro")
	# El explorador.
	var explorador: Node = nivel.get_node("Entidades/Explorador")
	comprobar(explorador in nivel.vigias and nivel.retrato_de(explorador) != null, "El explorador vigila y tiene retrato")
	var pc: Node = await _empezar_combate(EXPLORADOR)
	comprobar(pc != null, "El explorador lucha")
	if pc == null:
		return
	comprobar(pc.motor.dinos_rivales.map(func(d: Object) -> String: return "%s %d" % [d.especie.id, d.nivel]) == ["criolophus 9", "minmetal 9"], "Criolophus 9 y Minmetal 9")
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(resultados == [MotorCombate.Resultado.VICTORIA] and estado.bandera(&"entrenador_glaciar_explorador"), "El jugador vence al explorador")
	var norte: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(norte.destino == ESCENA_3 and norte.punto_destino == &"Sur", "Al norte, la salida de la cueva")


func _mapa_3() -> void:
	await _cargar_nivel(ESCENA_3)
	nivel.prob_encuentro = 0
	var rival: Node = nivel.get_node("Entidades/Rival")
	comprobar(rival.nombre == estado.nombre_contraparte() and rival.textura.resource_path.ends_with("rival_chica.png"), "El rival es la contraparte del jugador")
	comprobar(nivel.retrato_de(rival) != null, "El rival tiene retrato")
	comprobar(nivel.equipo_rival() == [[&"mamuthus", 8], [&"trice", 10]], "Su equipo: Mamuthus 8 y su inicial, Trice 10")
	var bosque: Node = nivel.get_node("Salidas/SalidaNorte")
	comprobar(bosque.destino == "res://scenes/niveles/raiz_afueras.tscn" and bosque.punto_destino == &"Sur", "Al norte, las afueras de Aldea Raíz")
	var monedas: int = estado.monedas
	# Subiendo por el camino, el rival ve al jugador.
	jugador.colocar(Vector2i(13, 9), Vector2i.UP)
	await _fisica(2)
	_tecla(&"mover_arriba", true)
	await _esperar(func() -> bool: return jugador.bloqueado, 600)
	_tecla(&"mover_arriba", false)
	comprobar(jugador.casilla.y == nivel.FILA_AVISO, "El rival lo ve al llegar arriba (%s)" % jugador.casilla)
	var resultados: Array[int] = await _jugar_combate(&"resultados_entrenadores")
	comprobar(resultados == [MotorCombate.Resultado.VICTORIA], "El jugador vence al rival")
	await _esperar(func() -> bool: return nivel.get_node_or_null("Entidades/Rival") == null, 900)
	comprobar(estado.bandera(BANDERA_RIVAL) and nivel.get_node_or_null("Entidades/Rival") == null, "El rival se va al bosque")
	comprobar(estado.monedas > monedas and not jugador.bloqueado, "Paga y el jugador puede seguir")
	await _cargar_nivel(ESCENA_3)
	comprobar(nivel.get_node_or_null("Entidades/Rival") == null, "Al volver, el rival ya no está")


## Gane o pierda: si pierde, no vuelve a curarse lejos; el rival se va igual y el equipo queda curado.
func _rival_pierde_el_jugador() -> void:
	estado.poner_bandera(BANDERA_RIVAL, false)
	await _cargar_nivel(ESCENA_3)
	nivel.prob_encuentro = 0
	_fuerza(false)
	nivel.get_node("Entidades/Rival").accion.call(jugador)  # sin await: la prueba pulsa las teclas
	await _jugar_combate(&"resultados_entrenadores")
	comprobar(nivel.resultados_entrenadores.back() == MotorCombate.Resultado.DERROTA, "Esta vez gana el rival")
	comprobar(current_scene == nivel and estado.equipo_puede_luchar(), "El jugador sigue en la cueva, con el equipo curado")
	comprobar(estado.bandera(BANDERA_RIVAL), "…y el rival se va igual")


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
