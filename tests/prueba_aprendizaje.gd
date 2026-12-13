extends PruebaBase
## Hito 3b (Dino-dots 2): aprender ataques al subir de nivel (aprendizaje.md).
## Criterio: un dino aprende y olvida ataques al subir de nivel. Empieza con los dos primeros, sabe 4 a
## la vez, al evolucionar conserva los suyos y aprende el primero de su forma nueva; los creados a un
## nivel saben los 4 últimos que les tocan; los legendarios traen sus 4; todo se guarda.

const RUTA_GUARDADO: String = "user://prueba_aprendizaje.json"
## Límite de seguridad: en Windows un Godot colgado no se mata solo.
const MAX_CUADROS: int = 4000

var catalogo: Node
var estado: Node
var dialogo: Node
var rng: RandomNumberGenerator


func ejecutar() -> void:
	catalogo = autoload("Catalogo")
	estado = autoload("EstadoJuego")
	dialogo = autoload("Dialogo")
	rng = RandomNumberGenerator.new()
	rng.seed = 30
	var ruta_anterior: String = estado.ruta_guardado
	estado.ruta_guardado = RUTA_GUARDADO
	estado.nueva_partida("mujer", "PRUEBA", rng)

	_prueba_por_nivel()
	_prueba_aprender()
	_prueba_subir_nivel()
	_prueba_evolucion()
	_prueba_guardado()
	await _prueba_dialogo()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO))
	estado.ruta_guardado = ruta_anterior


func _ids(lista: Array) -> Array[StringName]:
	var ids: Array[StringName] = []
	for mov: Movimiento in lista:
		ids.append(mov.id)
	return ids


func _mov(id: StringName) -> Movimiento:
	return catalogo.obtener_movimiento(id)


# --- Ataques según el nivel ---

func _prueba_por_nivel() -> void:
	var t_rey: DinoEspecie = catalogo.obtener_especie(&"t_rey")
	var t_doom: DinoEspecie = catalogo.obtener_especie(&"t_doom")
	var casos: Array = [
		[t_rey, 5, [&"aranazo", &"bola_de_fuego"], "Nivel 5: los dos primeros"],
		[t_rey, 8, [&"aranazo", &"bola_de_fuego", &"mordisco", &"mordisco_pirico"], "Nivel 8: los cuatro primeros"],
		[t_rey, 12, [&"mordisco", &"mordisco_pirico", &"meneo", &"salto_agil"], "Nivel 12: los 4 últimos"],
		[t_doom, 17, [&"explosion_de_almas", &"garrazo", &"lanzallamas", &"grito_dragon"], "T-Doom nivel 17: cuenta los de T-Rey"],
	]
	for caso: Array in casos:
		var obtenido: Array[StringName] = _ids(catalogo.ataques_por_nivel(caso[0], caso[1]))
		comprobar(obtenido == Array(caso[2], TYPE_STRING_NAME, &"", null), "%s: %s" % [caso[3], obtenido])
	var yutyrano: DinoEspecie = catalogo.obtener_especie(&"yutyrano")
	comprobar(yutyrano.es_legendario and _ids(catalogo.ataques_por_nivel(yutyrano, 30)) == _ids(yutyrano.movimientos), "Un legendario trae sus 4 ataques")
	for id: StringName in catalogo.ids_especies():
		var especie: DinoEspecie = catalogo.obtener_especie(id)
		var a_5: int = catalogo.ataques_por_nivel(especie, 5).size()
		var a_30: int = catalogo.ataques_por_nivel(especie, 30).size()
		comprobar(a_5 >= 1 and a_5 <= DinoInstancia.MAX_ATAQUES and a_30 == DinoInstancia.MAX_ATAQUES,
				"%s sabe %d ataques a nivel 5 y %d a nivel 30" % [especie.nombre, a_5, a_30])
	var nuevo: DinoInstancia = estado.crear_dino(&"t_rey")
	comprobar(Array(_ids(nuevo.ataques)) == [&"aranazo", &"bola_de_fuego"], "EstadoJuego.crear_dino: un T-Rey nuevo sabe Arañazo y Bola de fuego")
	comprobar(Array(nuevo.pa_actuales) == [_mov(&"aranazo").pa_max, _mov(&"bola_de_fuego").pa_max], "…con todos sus PA")


# --- Aprender y olvidar ---

func _prueba_aprender() -> void:
	var dino: DinoInstancia = estado.crear_dino(&"t_rey")
	comprobar(Array(_ids(dino.ataques_del_nivel(6))) == [&"mordisco"], "T-Rey aprende Mordisco al nivel 6")
	comprobar(dino.ataques_del_nivel(7).is_empty(), "Al nivel 7 no aprende nada")
	comprobar(dino.aprender(_mov(&"mordisco")) and dino.ataques.size() == 3 and dino.pa_actuales.size() == 3, "Con un hueco, lo aprende")
	comprobar(dino.pa_actuales[2] == _mov(&"mordisco").pa_max, "El ataque nuevo llega con todos sus PA")
	comprobar(not dino.aprender(_mov(&"mordisco")) and dino.ataques.size() == 3, "No aprende dos veces el mismo ataque")
	comprobar(dino.ataques_del_nivel(6).is_empty(), "Lo que ya sabe no se vuelve a ofrecer")
	dino.aprender(_mov(&"mordisco_pirico"))
	comprobar(not dino.aprender(_mov(&"meneo")) and dino.ataques.size() == DinoInstancia.MAX_ATAQUES, "Con 4 ataques no aprende solo")
	dino.pa_actuales[0] = 0
	dino.reemplazar_ataque(0, _mov(&"meneo"))
	comprobar(dino.ataques[0].id == &"meneo" and dino.pa_actuales[0] == _mov(&"meneo").pa_max, "Olvida uno y aprende el nuevo en su lugar, con todos sus PA")
	comprobar(not dino.sabe(_mov(&"aranazo")), "El olvidado ya no lo sabe")


# --- Al subir de nivel en combate ---

## Combate en el que el dino del jugador vence a un rival de 1 PS y sube al nivel siguiente.
func _vencer(dino: DinoInstancia) -> Dictionary:
	dino.experiencia = dino.exp_para_subir() - 1
	var rival: DinoInstancia = estado.crear_dino(&"trice", dino.nivel)
	rival.ps_actual = 1
	var motor: MotorCombate = MotorCombate.new([dino] as Array[DinoInstancia], [rival] as Array[DinoInstancia], {"criticos": false}, rng)
	var resultado: Dictionary = {"mensajes": PackedStringArray(), "por_aprender": []}
	motor.mensaje.connect(func(t: String) -> void: resultado["mensajes"].append(t))
	motor.ataque_por_aprender.connect(func(i: int, m: Movimiento) -> void: resultado["por_aprender"].append([i, m.id]))
	motor.iniciar()
	for i: int in 5:
		if motor.ha_terminado():
			break
		motor.elegir_accion({"tipo": MotorCombate.ACCION_MOVIMIENTO, "indice": 0})
	resultado["victoria"] = motor.estado == MotorCombate.Estado.VICTORIA
	return resultado


func _prueba_subir_nivel() -> void:
	# Con un hueco: lo aprende solo.
	var dino: DinoInstancia = estado.crear_dino(&"t_rey", 5)
	var r: Dictionary = _vencer(dino)
	comprobar(r["victoria"] and dino.nivel >= 6, "Gana y sube al nivel 6 (nivel %d)" % dino.nivel)
	comprobar(dino.sabe(_mov(&"mordisco")) and dino.ataques.size() == 3, "Al subir al 6 aprende Mordisco (%s)" % [_ids(dino.ataques)])
	comprobar(Array(r["mensajes"]).has("¡T-REY aprendió MORDISCO!"), "Mensaje '¡T-REY aprendió MORDISCO!'")
	comprobar(r["por_aprender"].is_empty(), "No hay que preguntar nada")
	# Con 4 ataques: el motor avisa y la interfaz pregunta cuál olvida.
	dino = estado.crear_dino(&"t_rey", 9)
	var antes: Array[StringName] = _ids(dino.ataques)
	r = _vencer(dino)
	comprobar(r["victoria"] and dino.nivel == 10, "Sube al nivel 10")
	comprobar(r["por_aprender"] == [[0, &"meneo"]], "Con 4 ataques, avisa que quiere aprender Meneo (%s)" % [r["por_aprender"]])
	comprobar(_ids(dino.ataques) == antes, "…sin cambiar sus ataques hasta que el jugador elija")


# --- Evolución ---

func _prueba_evolucion() -> void:
	var dino: DinoInstancia = estado.crear_dino(&"t_rey", 16)
	var antes: Array[StringName] = _ids(dino.ataques)
	dino.pa_actuales[1] = 2
	var pa_antes: Array[int] = dino.pa_actuales.duplicate()
	comprobar(estado.evolucionar(dino) and dino.especie.id == &"t_doom", "T-Rey evoluciona en T-Doom")
	comprobar(_ids(dino.ataques) == antes and dino.pa_actuales == pa_antes, "Al evolucionar conserva sus ataques y sus PA")
	comprobar(dino.primer_ataque_de_la_forma() == _mov(&"lanzallamas"), "El primer ataque de T-Doom es Lanzallamas")
	comprobar(not dino.aprender(dino.primer_ataque_de_la_forma()), "Con 4 ataques, hay que elegir")
	# Con hueco lo aprende.
	var joven: DinoInstancia = estado.crear_dino(&"t_rey", 5)
	joven.nivel = 16
	estado.evolucionar(joven)
	comprobar(joven.aprender(joven.primer_ataque_de_la_forma()) and joven.sabe(_mov(&"lanzallamas")), "Con hueco, aprende Lanzallamas al evolucionar")
	comprobar(joven.primer_ataque_de_la_forma() == null, "Si ya lo sabe, no se ofrece otra vez")


# --- Guardado ---

func _prueba_guardado() -> void:
	var dino: DinoInstancia = estado.crear_dino(&"t_rey", 12)
	dino.pa_actuales[2] = 1
	var copia: DinoInstancia = DinoInstancia.desde_diccionario(JSON.parse_string(JSON.stringify(dino.a_diccionario())), dino.especie)
	comprobar(copia != null and _ids(copia.ataques) == _ids(dino.ataques) and copia.pa_actuales == dino.pa_actuales, "Los ataques y sus PA se guardan")
	var viejo: Dictionary = dino.a_diccionario()
	viejo.erase("ataques")
	var antiguo: DinoInstancia = DinoInstancia.desde_diccionario(viejo, dino.especie)
	comprobar(_ids(antiguo.ataques) == _ids(dino.especie.movimientos), "Una partida anterior al Hito 3b carga los 4 ataques de la especie")
	estado.equipo = [dino] as Array[DinoInstancia]
	estado.guardar()
	var otro: Node = (load("res://scripts/autoload/estado_juego.gd") as GDScript).new()
	otro.ruta_guardado = RUTA_GUARDADO
	comprobar(otro.cargar() and _ids(otro.equipo[0].ataques) == _ids(dino.ataques), "EstadoJuego guarda y carga los ataques del equipo")
	otro.free()


# --- La pregunta en pantalla (AprenderAtaque) ---

## Lo que mostró la pantalla de ataques cada vez que se eligió en ella: [filas, señalado, título del detalle].
var vistos: Array = []


## Responde las preguntas de Dialogo y la pantalla de ataques con `respuestas` (índices, en orden)
## y acepta los textos.
func _jugar(dino: DinoInstancia, mov: Movimiento, respuestas: Array[int]) -> Array:
	var resultado: Array = []
	var textos: PackedStringArray = []
	vistos.clear()
	# AprenderAtaque usa autoloads: se carga en tiempo de ejecución (las pruebas -s no pueden nombrarlo).
	var script: GDScript = load("res://scripts/ui/aprender_ataque.gd")
	var jugar: Callable = func() -> void: resultado.append(await script.call(&"ofrecer", dino, mov))
	jugar.call()
	var pendientes: Array[int] = respuestas.duplicate()
	for i: int in MAX_CUADROS:
		if not resultado.is_empty():
			break
		var pantallas: Array[Node] = root.get_tree().get_nodes_in_group(&"pantalla_aprender")
		if not pantallas.is_empty() and pantallas[0]._resultado == -2:
			# La pantalla de ataques: baja hasta el elegido (4 = el nuevo) y acepta.
			var pantalla: Node = pantallas[0]
			await process_frame
			var objetivo_pantalla: int = pendientes.pop_front() if not pendientes.is_empty() else 0
			for paso: int in objetivo_pantalla:
				await _tocar(&"mover_abajo")
			vistos.append([pantalla._filas.size(), pantalla.indice, pantalla.detalle.get_child(2).text])
			await _tocar(&"aceptar")
			while root.get_tree().get_nodes_in_group(&"pantalla_aprender").size() > 0:
				await process_frame
		elif dialogo._menu.activo:
			await process_frame
			var objetivo: int = pendientes.pop_front() if not pendientes.is_empty() else 0
			for paso: int in objetivo:
				await _tocar(&"mover_abajo")
			await _tocar(&"aceptar")
		elif dialogo.activo and dialogo._caja.visible and dialogo._caja._etiqueta.visible_characters == -1 and dialogo._caja.esperando:
			textos.append(dialogo._caja._etiqueta.text)
			await _tocar(&"aceptar")
		else:
			await process_frame
	return [resultado[0] if not resultado.is_empty() else -2, textos]


func _prueba_dialogo() -> void:
	# Con hueco: lo aprende y lo dice.
	var dino: DinoInstancia = estado.crear_dino(&"t_rey", 5)
	var r: Array = await _jugar(dino, _mov(&"mordisco"), [])
	comprobar(r[0] == 2 and dino.sabe(_mov(&"mordisco")), "Con hueco, AprenderAtaque lo aprende (hueco %d)" % r[0])
	# Con 4: SÍ → olvida el segundo (Bola de fuego).
	dino = estado.crear_dino(&"t_rey", 9)
	r = await _jugar(dino, _mov(&"meneo"), [0, 1])
	comprobar(r[0] == 1 and dino.ataques[1].id == &"meneo" and not dino.sabe(_mov(&"bola_de_fuego")), "SÍ y elige Bola de fuego: lo olvida y aprende Meneo")
	comprobar(Array(r[1]).any(func(t: String) -> bool: return "olvidó BOLA DE FUEGO" in t), "Dice que olvidó Bola de fuego")
	# Con 4: NO → ¿dejar de aprender? SÍ → no lo aprende.
	dino = estado.crear_dino(&"t_rey", 9)
	var antes: Array[StringName] = _ids(dino.ataques)
	r = await _jugar(dino, _mov(&"meneo"), [1, 0])
	comprobar(r[0] == -1 and _ids(dino.ataques) == antes, "NO y dejar de aprender: no cambia nada")
	comprobar(Array(r[1]).any(func(t: String) -> bool: return "no aprendió MENEO" in t), "Dice que no lo aprendió")
	comprobar(vistos.size() == 0, "Con NO no se abre la pantalla de ataques")
	# Con 4: NO, y a "¿Dejar de aprender?" también NO: abre la pantalla y olvida el cuarto.
	dino = estado.crear_dino(&"t_rey", 9)
	r = await _jugar(dino, _mov(&"meneo"), [1, 1, 3])
	comprobar(r[0] == 3 and dino.ataques[3].id == &"meneo", "Si se arrepiente, va a la pantalla y al final aprende (hueco %d)" % r[0])
	# La pantalla: 4 ataques más el nuevo, y el detalle sigue al cursor.
	dino = estado.crear_dino(&"t_rey", 9)
	r = await _jugar(dino, _mov(&"meneo"), [0, 1])
	comprobar(vistos.size() == 1 and vistos[0][0] == 5, "La pantalla muestra los 4 ataques y el nuevo (%s)" % [vistos])
	comprobar(vistos.size() == 1 and vistos[0][2] == "BOLA DE FUEGO", "El detalle muestra el ataque señalado (%s)" % [vistos])
	# En la pantalla elige el nuevo: es no aprenderlo (con confirmación).
	dino = estado.crear_dino(&"t_rey", 9)
	antes = _ids(dino.ataques)
	r = await _jugar(dino, _mov(&"meneo"), [0, 4, 0])
	comprobar(r[0] == -1 and _ids(dino.ataques) == antes, "Elegir el nuevo en la pantalla y confirmar: no lo aprende")
	comprobar(vistos.size() == 1 and vistos[0][1] == 4 and vistos[0][2] == "MENEO", "Señalando el nuevo, el detalle es el del nuevo (%s)" % [vistos])


func _tocar(accion: StringName) -> void:
	_tecla(accion, true)
	await process_frame
	await process_frame
	_tecla(accion, false)
	await process_frame


func _tecla(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
