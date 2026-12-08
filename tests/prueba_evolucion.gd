extends PruebaBase
## Hito 2 (Dino-dots 2): evolución (GDD 6.2).
## Criterio: un dino evoluciona al nivel indicado y conserva PS y PA en proporción.
## Desde el Hito 3, T-Rey evoluciona en T-Doom al nivel 16 (datos reales). Para probar con niveles bajos
## y con una especie que ya tiene sprite, aquí T-Rey "evoluciona" en Carnivex al nivel 7 y al final se restaura.

const RUTA_GUARDADO: String = "user://prueba_evolucion.json"
const NIVEL_EVOLUCION: int = 7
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
	rng.seed = 16
	var ruta_anterior: String = estado.ruta_guardado
	estado.ruta_guardado = RUTA_GUARDADO
	estado.nueva_partida("mujer", "PRUEBA", rng)
	# Los datos reales (aprendizaje.md): T-Rey → T-Doom al nivel 16.
	var t_rey: DinoEspecie = catalogo.obtener_especie(&"t_rey")
	comprobar(t_rey.evoluciona_a == &"t_doom" and t_rey.nivel_evolucion == 16, "En los datos, T-Rey evoluciona en T-Doom al nivel 16")
	var original: Array = [t_rey.evoluciona_a, t_rey.nivel_evolucion]
	# Solo en esta prueba: T-Rey evoluciona en Carnivex al nivel 7.
	t_rey.evoluciona_a = &"carnivex"
	t_rey.nivel_evolucion = NIVEL_EVOLUCION

	_prueba_datos()
	_prueba_pendiente()
	_prueba_proporciones()
	_prueba_ambar()
	_prueba_guardado()
	await _prueba_pantalla(false)
	await _prueba_pantalla(true)
	await _prueba_tras_combate()

	t_rey.evoluciona_a = original[0]
	t_rey.nivel_evolucion = original[1]
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO))
	estado.ruta_guardado = ruta_anterior


func _t_rey(nivel: int) -> DinoInstancia:
	return estado.crear_dino(&"t_rey", nivel)


# --- Lógica ---

func _prueba_datos() -> void:
	var t_rey: DinoEspecie = catalogo.obtener_especie(&"t_rey")
	var yutyrano: DinoEspecie = catalogo.obtener_especie(&"yutyrano")
	comprobar(t_rey.evoluciona(), "Con evoluciona_a y nivel_evolucion, la especie evoluciona")
	comprobar(not yutyrano.evoluciona(), "Sin ellos, no (los legendarios no evolucionan)")
	comprobar(not _t_rey(6).puede_evolucionar() and _t_rey(7).puede_evolucionar() and _t_rey(12).puede_evolucionar(), "puede_evolucionar() desde su nivel")
	# Las evoluciones que existan en los datos apuntan a especies del catálogo, con un nivel válido.
	var malas: PackedStringArray = []
	for id: StringName in catalogo.ids_especies():
		var especie: DinoEspecie = catalogo.obtener_especie(id)
		if especie.evoluciona() and (not catalogo.existe_especie(especie.evoluciona_a)
				or especie.nivel_evolucion <= Balance.NIVEL_MINIMO or especie.nivel_evolucion >= Balance.NIVEL_MAXIMO):
			malas.append(String(id))
	comprobar(malas.is_empty(), "Todas las evoluciones de los datos son válidas %s" % str(malas))


func _prueba_pendiente() -> void:
	var dino: DinoInstancia = _t_rey(5)
	dino.ganar_experiencia(Niveles.exp_para_subir(5))
	comprobar(dino.nivel == 6 and not dino.evolucion_pendiente, "A nivel 6 todavía no")
	dino.ganar_experiencia(Niveles.exp_para_subir(6))
	comprobar(dino.nivel == 7 and dino.evolucion_pendiente, "Al llegar al nivel 7 queda pendiente")
	dino.evolucion_pendiente = false   # el jugador la canceló
	dino.ganar_experiencia(Niveles.exp_para_subir(7))
	comprobar(dino.evolucion_pendiente, "Cancelada, vuelve a intentarlo en la siguiente subida")
	# Don Cambalache (mundo.md): si llega pasado su nivel, evoluciona al subir el siguiente.
	var cambiado: DinoInstancia = _t_rey(12)
	comprobar(not cambiado.evolucion_pendiente, "Un dino que llega a nivel 12 no evoluciona de golpe")
	cambiado.ganar_experiencia(Niveles.exp_para_subir(12))
	comprobar(cambiado.evolucion_pendiente, "…sino al subir el siguiente nivel")


## Criterio del hito: evoluciona al nivel indicado y conserva PS y PA en proporción.
func _prueba_proporciones() -> void:
	var dino: DinoInstancia = _t_rey(NIVEL_EVOLUCION)
	dino.experiencia = 40
	dino.ps_actual = roundi(dino.ps_max() * 0.5)
	dino.pa_actuales[0] = 0
	dino.pa_actuales[1] = roundi(dino.movimientos()[1].pa_max / 2.0)
	var parte_ps: float = float(dino.ps_actual) / dino.ps_max()
	var partes_pa: Array[float] = []
	for i: int in dino.pa_actuales.size():
		partes_pa.append(float(dino.pa_actuales[i]) / dino.movimientos()[i].pa_max)
	dino.evolucion_pendiente = true
	comprobar(estado.evolucionar(dino), "EstadoJuego.evolucionar() funciona")
	comprobar(dino.especie.id == &"carnivex", "Ahora es Carnivex")
	comprobar(dino.nivel == NIVEL_EVOLUCION and dino.experiencia == 40, "Conserva el nivel y la experiencia")
	comprobar(not dino.evolucion_pendiente, "Ya no tiene la evolución pendiente")
	var iguales: bool = true
	for stat: String in DinoEspecie.STATS:
		iguales = iguales and dino.stats[stat] == int(estado.stats_especies["carnivex"][stat])
	comprobar(iguales, "Usa las stats de Carnivex de esta partida")
	comprobar(absf(float(dino.ps_actual) / dino.ps_max() - parte_ps) <= 1.0 / dino.ps_max(), "PS en proporción (%d/%d)" % [dino.ps_actual, dino.ps_max()])
	var pa_ok: bool = true
	for i: int in dino.pa_actuales.size():
		pa_ok = pa_ok and dino.pa_actuales[i] == roundi(partes_pa[i] * dino.movimientos()[i].pa_max)
	comprobar(pa_ok, "PA en proporción en cada hueco %s" % str(dino.pa_actuales))
	comprobar(dino.pa_actuales[0] == 0, "Un ataque sin PA sigue sin PA")
	var lleno: DinoInstancia = _t_rey(NIVEL_EVOLUCION)
	estado.evolucionar(lleno)
	comprobar(lleno.ps_actual == lleno.ps_max(), "Con los PS llenos, sigue con los PS llenos")
	var casi: DinoInstancia = _t_rey(NIVEL_EVOLUCION)
	casi.ps_actual = 1
	estado.evolucionar(casi)
	comprobar(casi.ps_actual >= 1, "Con 1 PS no queda debilitado al evolucionar")
	comprobar(not estado.evolucionar(estado.crear_dino(&"yutyrano")), "Un dino sin evolución (un legendario) no evoluciona")


func _prueba_ambar() -> void:
	var listo: DinoInstancia = _t_rey(NIVEL_EVOLUCION)
	var verde: DinoInstancia = _t_rey(6)
	comprobar(Objetos.sirve(Objetos.AMBAR, listo), "El Ámbar sirve si ya tiene el nivel")
	comprobar(not Objetos.sirve(Objetos.AMBAR, verde), "No sirve antes del nivel")
	comprobar(not Objetos.sirve(Objetos.AMBAR, estado.crear_dino(&"mozza")), "Ni en un dino sin evolución")
	comprobar(Objetos.AMBAR in Objetos.ORDEN and Objetos.AMBAR not in Objetos.EN_COMBATE, "El Ámbar está en la mochila, pero no en la de combate")
	var motor: MotorCombate = MotorCombate.new([listo] as Array[DinoInstancia], [_t_rey(5)] as Array[DinoInstancia])
	comprobar(not motor.puede_usar_objeto(Objetos.AMBAR, 0), "No se puede usar en combate")


func _prueba_guardado() -> void:
	var dino: DinoInstancia = _t_rey(6)
	dino.ganar_experiencia(Niveles.exp_para_subir(6))
	estado.equipo = [dino] as Array[DinoInstancia]
	estado.guardar()
	estado.equipo = [] as Array[DinoInstancia]
	comprobar(estado.cargar() and not estado.equipo.is_empty() and estado.equipo[0].evolucion_pendiente, "La evolución pendiente se guarda")
	estado.equipo[0].evolucionar(catalogo.obtener_especie(&"carnivex"), estado.equipo[0].stats)
	estado.guardar()
	estado.equipo = [] as Array[DinoInstancia]
	comprobar(estado.cargar() and estado.equipo[0].especie.id == &"carnivex", "La especie nueva se guarda")


# --- Interfaz ---

## La animación completa: aceptar los textos (evoluciona) o pulsar cancelar durante el cambio.
func _prueba_pantalla(cancelar: bool) -> void:
	var dino: DinoInstancia = _t_rey(NIVEL_EVOLUCION)
	dino.evolucion_pendiente = true
	var pantalla: Node = load("res://scripts/ui/pantalla_evolucion.gd").new()
	root.add_child(pantalla)
	var resultado: Array = []
	var jugar: Callable = func() -> void: resultado.append(await pantalla.call(&"evolucionar", dino))
	jugar.call()
	var vio_cambio: bool = false
	for i: int in MAX_CUADROS:
		if not resultado.is_empty():
			break
		if pantalla.get(&"fase") == "cambio":
			vio_cambio = true
			if cancelar and i % 20 == 0:
				await _tocar(&"cancelar")
				continue
		if dialogo.activo and dialogo._caja.visible and dialogo._caja._etiqueta.visible_characters == -1:
			await _tocar(&"aceptar")
		else:
			await process_frame
	pantalla.queue_free()
	var nombre: String = "cancelada" if cancelar else "completa"
	comprobar(not resultado.is_empty(), "La evolución %s termina" % nombre)
	comprobar(vio_cambio, "Pasa por el cambio de forma (%s)" % nombre)
	if cancelar:
		comprobar(not resultado.is_empty() and resultado[0] == false, "Cancelada devuelve false")
		comprobar(dino.especie.id == &"t_rey" and not dino.evolucion_pendiente, "Cancelada: sigue siendo T-Rey y ya no está pendiente")
	else:
		comprobar(not resultado.is_empty() and resultado[0] == true, "Completa devuelve true")
		comprobar(dino.especie.id == &"carnivex", "Completa: ahora es Carnivex")


## Un combate en el que T-Rey llega al nivel 7: al terminar evoluciona; el debilitado, no.
func _prueba_tras_combate() -> void:
	var fuerte: DinoInstancia = _t_rey(6)
	for stat: String in DinoEspecie.STATS:
		fuerte.stats[stat] = 250
	fuerte.curar_todo()
	fuerte.experiencia = Niveles.exp_para_subir(6) - 1
	var caido: DinoInstancia = _t_rey(NIVEL_EVOLUCION)
	caido.evolucion_pendiente = true
	caido.ps_actual = 0
	var rival: DinoInstancia = estado.crear_dino(&"trice", 5)
	rival.ps_actual = 1
	var motor: MotorCombate = MotorCombate.new([fuerte, caido] as Array[DinoInstancia], [rival] as Array[DinoInstancia], {"criticos": false}, rng)
	motor.iniciar()
	motor.elegir_accion({"tipo": MotorCombate.ACCION_MOVIMIENTO, "indice": 0})
	comprobar(motor.ha_terminado() and fuerte.nivel == NIVEL_EVOLUCION and fuerte.evolucion_pendiente, "Gana, llega al nivel 7 y queda pendiente")
	var equipo: Array[DinoInstancia] = [fuerte, caido]
	var hecho: Array = []
	var evolucionar: Callable = func() -> void:
		await load("res://scripts/combate/pantalla_combate.gd").evolucionar_pendientes(equipo, root)
		hecho.append(true)
	evolucionar.call()
	for i: int in MAX_CUADROS:
		if not hecho.is_empty():
			break
		if dialogo.activo and dialogo._caja.visible and dialogo._caja._etiqueta.visible_characters == -1:
			await _tocar(&"aceptar")
		else:
			await process_frame
	comprobar(not hecho.is_empty(), "Las evoluciones de después del combate terminan")
	comprobar(fuerte.especie.id == &"carnivex", "El que subió evoluciona al terminar el combate")
	comprobar(caido.especie.id == &"t_rey", "El debilitado no evoluciona")


func _tocar(accion: StringName) -> void:
	_tecla(accion, true)
	await process_frame
	await physics_frame
	_tecla(accion, false)
	await process_frame
	await process_frame


func _tecla(accion: StringName, pulsada: bool) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsada
	Input.parse_input_event(evento)
