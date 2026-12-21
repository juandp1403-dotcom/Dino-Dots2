extends PruebaBase
## Hito 1 (Dino-dots 2): experiencia y niveles (GDD 6.1).
## Criterio: un dino sube de nivel tras ganar y sus stats respetan el perfil en todos los niveles.

const GENERACIONES_POR_ESPECIE: int = 200
const RUTA_GUARDADO: String = "user://prueba_experiencia.json"

var catalogo: Node
var rng: RandomNumberGenerator
var mensajes: PackedStringArray = []
var barras: Array = []      # [indice, desde, hasta, maximo]
var subidas: Array = []     # [indice, nivel]


func ejecutar() -> void:
	catalogo = autoload("Catalogo")
	rng = RandomNumberGenerator.new()
	rng.seed = 2026
	_prueba_factor()
	_prueba_curva()
	_prueba_puntos_por_vencer()
	_prueba_perfil_en_todos_los_niveles()
	_prueba_ganar_experiencia()
	_prueba_sube_tras_ganar()
	_prueba_salvaje_y_debilitados()
	_prueba_dano_por_nivel()
	_prueba_guardado()


# --- Utilidades ---

func _stats(ps: int, atq: int, def: int, atqe: int, defe: int, vel: int) -> Dictionary[String, int]:
	return {"ps": ps, "atq": atq, "def": def, "atqe": atqe, "defe": defe, "vel": vel}


func _dino(id: StringName, nivel: int, stats: Dictionary[String, int] = {}) -> DinoInstancia:
	var especie: DinoEspecie = catalogo.obtener_especie(id)
	if stats.is_empty():
		stats = GeneradorStats.generar(especie, rng)
	return DinoInstancia.crear(especie, stats, nivel)


## Especie de mentira con otro total (para los ejemplos del GDD con dinos que aún no están en datos).
func _especie_con_total(total: int) -> DinoEspecie:
	var copia: DinoEspecie = catalogo.obtener_especie(&"trice").duplicate()
	copia.total_stats = total
	return copia


func _motor(equipo: Array[DinoInstancia], rivales: Array[DinoInstancia], opciones: Dictionary = {}) -> MotorCombate:
	opciones["criticos"] = false
	var motor: MotorCombate = MotorCombate.new(equipo, rivales, opciones, rng)
	mensajes.clear()
	barras.clear()
	subidas.clear()
	motor.mensaje.connect(func(t: String) -> void: mensajes.append(t))
	motor.experiencia_cambiada.connect(func(i: int, a: int, b: int, m: int) -> void: barras.append([i, a, b, m]))
	motor.nivel_subido.connect(func(i: int, n: int, _ps: int, _m: int) -> void: subidas.append([i, n]))
	return motor


## Juega turnos con el primer ataque hasta que el combate termine.
func _jugar(motor: MotorCombate) -> void:
	motor.iniciar()
	var turnos: int = 0
	while not motor.ha_terminado() and turnos < 50:
		turnos += 1
		if motor.esperando_cambio_obligado():
			motor.elegir_cambio_obligado(motor.dinos_para_cambio()[0])
			continue
		motor.elegir_accion({"tipo": MotorCombate.ACCION_MOVIMIENTO, "indice": 0})


# --- Pruebas ---

func _prueba_factor() -> void:
	comprobar(is_equal_approx(Niveles.factor(5), 0.5), "factor(5) = 0.5")
	comprobar(is_equal_approx(Niveles.factor(15), 0.7), "factor(15) = 0.7")
	comprobar(is_equal_approx(Niveles.factor(30), 1.0), "factor(30) = 1.0")
	comprobar(is_equal_approx(Niveles.factor(1), 0.5) and is_equal_approx(Niveles.factor(40), 1.0), "El factor no sale de 5–30")
	# Ejemplo del GDD: un dino con PS 50 tiene 40 PS máximos a nivel 5 y 80 a nivel 30.
	var stats: Dictionary[String, int] = _stats(50, 60, 60, 60, 60, 60)
	comprobar(_dino(&"trice", 5, stats).ps_max() == 40, "PS 50 → 40 PS máximos a nivel 5")
	comprobar(_dino(&"trice", 30, stats).ps_max() == 80, "PS 50 → 80 PS máximos a nivel 30")
	comprobar(_dino(&"trice", 15, stats).stat_actual("atq") == 42, "Atq 60 a nivel 15 = 42")
	# Ejemplo del GDD: T-Rey a nivel 16 tiene 216 de total (72 % de 300).
	var t_rey: DinoInstancia = _dino(&"t_rey", 16)
	var total: int = 0
	for stat: String in DinoEspecie.STATS:
		total += t_rey.stat_actual(stat)
	comprobar(absi(total - 216) <= 3, "T-Rey a nivel 16 tiene ~216 de total (obtenido %d)" % total)
	comprobar(DinoInstancia.crear(catalogo.obtener_especie(&"trice"), stats).nivel == Balance.NIVEL_MAXIMO, "Sin nivel, crear() deja el dino a nivel 30 (stats tal cual)")


func _prueba_curva() -> void:
	comprobar(Niveles.exp_para_subir(5) == 75, "Nivel 5 → 6: 75 puntos")
	comprobar(Niveles.exp_para_subir(10) == 300, "Nivel 10 → 11: 300 puntos")
	comprobar(Niveles.exp_para_subir(20) == 1200, "Nivel 20 → 21: 1200 puntos")
	comprobar(Niveles.exp_para_subir(29) == 2523, "Nivel 29 → 30: 2523 puntos")
	comprobar(Niveles.exp_para_subir(30) == 0, "En el nivel 30 no se sube más")


func _prueba_puntos_por_vencer() -> void:
	# Ejemplo del GDD: un Criolophus (320) de nivel 6 da 38.
	var criolophus: DinoInstancia = DinoInstancia.crear(_especie_con_total(320), _stats(60, 60, 50, 50, 50, 50), 6)
	comprobar(Niveles.exp_por_vencer(criolophus, 6, false) == 38, "Salvaje de 320 a nivel 6 = 38 (obtenido %d)" % Niveles.exp_por_vencer(criolophus, 6, false))
	comprobar(Niveles.exp_por_vencer(criolophus, 6, true) == 58, "De entrenador: ×1.5 = 58")
	comprobar(Niveles.exp_por_vencer(criolophus, 10, false) == 38, "4 niveles de diferencia: sin rebaja")
	comprobar(Niveles.exp_por_vencer(criolophus, 11, false) == 19, "5 niveles o más de diferencia: ×0.5 = 19")
	comprobar(Niveles.parte_equipo(38) == 19, "Los demás del equipo: 50 %")
	comprobar(Niveles.parte_equipo(1) == 1, "Nunca menos de 1 punto")


## Para cada especie, muchas generaciones: a cualquier nivel, ninguna estadística baja pasa a una
## alta (el redondeo solo puede dejarlas iguales) y todas crecen con el nivel.
func _prueba_perfil_en_todos_los_niveles() -> void:
	var fallos_perfil: int = 0
	var fallos_crecer: int = 0
	var orden: Array[String] = [DinoEspecie.CATEGORIA_ALTA, DinoEspecie.CATEGORIA_NORMAL, DinoEspecie.CATEGORIA_BAJA]
	for id: StringName in catalogo.ids_especies():
		var especie: DinoEspecie = catalogo.obtener_especie(id)
		for _g: int in GENERACIONES_POR_ESPECIE:
			var stats: Dictionary[String, int] = GeneradorStats.generar(especie, rng)
			var anterior: DinoInstancia = null
			for nivel: int in range(Balance.NIVEL_MINIMO, Balance.NIVEL_MAXIMO + 1):
				var dino: DinoInstancia = DinoInstancia.crear(especie, stats, nivel)
				for i: int in orden.size():
					for j: int in range(i + 1, orden.size()):
						for alta: String in especie.stats_de_categoria(orden[i]):
							for baja: String in especie.stats_de_categoria(orden[j]):
								if dino.stat_actual(alta) < dino.stat_actual(baja):
									fallos_perfil += 1
				if anterior != null:
					for stat: String in DinoEspecie.STATS:
						if dino.stat_actual(stat) < anterior.stat_actual(stat) or dino.ps_max() < anterior.ps_max():
							fallos_crecer += 1
				anterior = dino
			var maximo: DinoInstancia = DinoInstancia.crear(especie, stats, Balance.NIVEL_MAXIMO)
			for stat: String in DinoEspecie.STATS:
				if maximo.stat_actual(stat) != stats[stat]:
					fallos_perfil += 1
	comprobar(fallos_perfil == 0, "Las stats respetan el perfil en los niveles 5 a 30 (%d fallos)" % fallos_perfil)
	comprobar(fallos_crecer == 0, "Las stats nunca bajan al subir de nivel (%d fallos)" % fallos_crecer)


func _prueba_ganar_experiencia() -> void:
	var dino: DinoInstancia = _dino(&"mozza", 5)
	dino.ps_actual -= 10
	var ps_antes: int = dino.ps_max()
	comprobar(dino.ganar_experiencia(74) == 0 and dino.nivel == 5 and dino.experiencia == 74, "74 de 75 puntos: sigue en nivel 5")
	comprobar(dino.ganar_experiencia(1) == 1 and dino.nivel == 6 and dino.experiencia == 0, "Con 75 sube al nivel 6 y la barra vuelve a 0")
	comprobar(dino.ps_actual == dino.ps_max() - 10, "Al subir, los PS crecen y se conserva el daño (%d/%d)" % [dino.ps_actual, dino.ps_max()])
	comprobar(dino.ps_max() > ps_antes, "Los PS máximos crecen al subir")
	# Varios niveles de golpe: 6→7 (108) + 7→8 (147) = 255, y sobran 10.
	comprobar(dino.ganar_experiencia(265) == 2 and dino.nivel == 8 and dino.experiencia == 10, "265 puntos en nivel 6: dos niveles y sobran 10")
	var casi: DinoInstancia = _dino(&"trice", 29)
	comprobar(casi.ganar_experiencia(99999) == 1 and casi.nivel == 30 and casi.experiencia == 0, "No se pasa del nivel 30")
	comprobar(casi.ganar_experiencia(500) == 0 and casi.experiencia == 0, "En el nivel 30 ya no se gana experiencia")
	var debilitado: DinoInstancia = _dino(&"trice", 5)
	debilitado.ps_actual = 0
	debilitado.subir_nivel()
	comprobar(debilitado.ps_actual == 0, "Un dino debilitado sigue debilitado al subir")


## Criterio del hito: un dino sube de nivel tras ganar.
func _prueba_sube_tras_ganar() -> void:
	var fuerte: Dictionary[String, int] = _stats(200, 200, 200, 200, 200, 200)
	var t_rey: DinoInstancia = _dino(&"t_rey", 5, fuerte)
	var mozza: DinoInstancia = _dino(&"mozza", 5)
	var trice: DinoInstancia = _dino(&"trice", 20, _stats(20, 20, 20, 20, 20, 20))
	var stats_antes: Dictionary = {}
	for stat: String in DinoEspecie.STATS:
		stats_antes[stat] = t_rey.stat_actual(stat)
	var motor: MotorCombate = _motor([t_rey, mozza] as Array[DinoInstancia], [trice] as Array[DinoInstancia], {"nombre_entrenador": "Brasa"})
	_jugar(motor)
	var esperado: int = Niveles.exp_por_vencer(trice, 5, true)
	comprobar(motor.estado == MotorCombate.Estado.VICTORIA, "Gana el combate")
	comprobar(motor.experiencia_repartida[0] == esperado, "El que luchó se lleva el 100 %% (%d)" % esperado)
	comprobar(motor.experiencia_repartida[1] == Niveles.parte_equipo(esperado), "El del banco se lleva el 50 %")
	comprobar(t_rey.nivel > 5, "T-Rey sube de nivel tras ganar (nivel %d)" % t_rey.nivel)
	comprobar(mozza.nivel > 5, "Mozza también sube con su parte (nivel %d)" % mozza.nivel)
	var crecio: bool = true
	for stat: String in DinoEspecie.STATS:
		crecio = crecio and t_rey.stat_actual(stat) >= stats_antes[stat]
	comprobar(crecio and t_rey.stat_actual("atq") > stats_antes["atq"], "Sus stats crecen al subir")
	comprobar(("¡T-REY ganó %d puntos de experiencia!" % esperado) in mensajes, "Mensaje de experiencia")
	comprobar(("¡T-REY subió al nivel %d!" % t_rey.nivel) in mensajes, "Mensaje de subida de nivel")
	comprobar("El resto del equipo también ganó experiencia." in mensajes, "Mensaje del resto del equipo")
	comprobar(not subidas.is_empty() and subidas[0][0] == 0 and subidas[0][1] == 6, "Señal nivel_subido del que luchó (6)")
	comprobar(not barras.is_empty() and barras[0] == [0, 0, 75, 75], "La barra se llena hasta arriba antes de subir (%s)" % str(barras.slice(0, 1)))
	var orden_ok: bool = mensajes.find("¡TRICE rival ya no puede más!") < mensajes.find("¡T-REY ganó %d puntos de experiencia!" % esperado) \
			and mensajes.find("¡T-REY ganó %d puntos de experiencia!" % esperado) < mensajes.find("¡Ganaste!")
	comprobar(orden_ok, "La experiencia llega después de debilitar al rival y antes de ganar")


func _prueba_salvaje_y_debilitados() -> void:
	var fuerte: Dictionary[String, int] = _stats(200, 200, 200, 200, 200, 200)
	var t_rey: DinoInstancia = _dino(&"t_rey", 5, fuerte)
	var caido: DinoInstancia = _dino(&"mozza", 5)
	caido.ps_actual = 0
	var maximo: DinoInstancia = _dino(&"trice", 30)
	var rival: DinoInstancia = _dino(&"parasiphon", 6, _stats(20, 20, 20, 20, 20, 20))
	var motor: MotorCombate = _motor([t_rey, caido, maximo] as Array[DinoInstancia], [rival] as Array[DinoInstancia], {"salvaje": true})
	_jugar(motor)
	comprobar(motor.experiencia_repartida[0] == Niveles.exp_por_vencer(rival, 5, false), "Contra un salvaje no hay ×1.5")
	comprobar(motor.experiencia_repartida[1] == 0 and caido.nivel == 5, "Un dino debilitado no gana experiencia")
	comprobar(motor.experiencia_repartida[2] == 0 and maximo.nivel == 30, "Un dino en el nivel 30 no gana experiencia")


## Entre dos dinos del mismo nivel, el combate dura lo mismo a nivel 5 que a nivel 30; con más
## nivel se pega más.
func _prueba_dano_por_nivel() -> void:
	var stats_a: Dictionary[String, int] = _stats(60, 70, 50, 60, 50, 60)
	var stats_b: Dictionary[String, int] = _stats(70, 50, 60, 50, 60, 50)
	var parte: Dictionary = {}
	for nivel: int in [5, 30]:
		var a: DinoInstancia = _dino(&"t_rey", nivel, stats_a)
		var b: DinoInstancia = _dino(&"trice", nivel, stats_b)
		var motor: MotorCombate = _motor([a] as Array[DinoInstancia], [b] as Array[DinoInstancia])
		var dano: int = motor.calcular_dano(motor.jugador, motor.rival, a.movimientos()[0], 1.0)
		parte[nivel] = float(dano) / b.ps_max()
	comprobar(absf(parte[5] - parte[30]) < 0.05, "El mismo golpe quita la misma parte de los PS a nivel 5 y a nivel 30 (%.2f / %.2f)" % [parte[5], parte[30]])
	var bajo: DinoInstancia = _dino(&"t_rey", 15, stats_a)
	var alto: DinoInstancia = _dino(&"t_rey", 20, stats_a)
	var objetivo: DinoInstancia = _dino(&"trice", 15, stats_b)
	var m1: MotorCombate = _motor([bajo] as Array[DinoInstancia], [objetivo] as Array[DinoInstancia])
	var m2: MotorCombate = _motor([alto] as Array[DinoInstancia], [objetivo] as Array[DinoInstancia])
	var d_bajo: int = m1.calcular_dano(m1.jugador, m1.rival, bajo.movimientos()[0], 1.0)
	var d_alto: int = m2.calcular_dano(m2.jugador, m2.rival, alto.movimientos()[0], 1.0)
	comprobar(d_alto > d_bajo, "Con 5 niveles más se pega más (%d > %d)" % [d_alto, d_bajo])


func _prueba_guardado() -> void:
	var estado: Node = autoload("EstadoJuego")
	var ruta_anterior: String = estado.ruta_guardado
	estado.ruta_guardado = RUTA_GUARDADO
	estado.nueva_partida("hombre", "PRUEBA", rng)
	var nuevo: DinoInstancia = estado.crear_dino(&"mozza")
	comprobar(nuevo.nivel == Balance.NIVEL_MINIMO and nuevo.experiencia == 0, "Los dinos del juego nacen a nivel 5")
	comprobar(estado.crear_dino(&"trice", 12).nivel == 12, "crear_dino() acepta un nivel")
	nuevo.ganar_experiencia(75 + 108 + 20)
	estado.equipo = [nuevo] as Array[DinoInstancia]
	estado.guardar()
	estado.equipo = [] as Array[DinoInstancia]
	comprobar(estado.cargar(), "Se carga la partida")
	var leido: DinoInstancia = estado.equipo[0] if not estado.equipo.is_empty() else null
	comprobar(leido != null and leido.nivel == 7 and leido.experiencia == 20, "Se guardan el nivel y la experiencia")
	comprobar(leido != null and leido.ps_actual == leido.ps_max(), "Y los PS a su nivel")
	# Un dino de un guardado antiguo (sin nivel) queda a nivel 5.
	var datos: Dictionary = nuevo.a_diccionario()
	datos.erase("nivel")
	datos.erase("experiencia")
	var antiguo: DinoInstancia = DinoInstancia.desde_diccionario(datos, nuevo.especie)
	comprobar(antiguo != null and antiguo.nivel == 5 and antiguo.experiencia == 0, "Sin nivel guardado: nivel 5")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_GUARDADO))
	estado.ruta_guardado = ruta_anterior
