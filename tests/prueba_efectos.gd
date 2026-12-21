extends PruebaBase
## Hito 3b (Dino-dots 2): los efectos y estados nuevos del combate (Diseñoataques.md).
## Parálisis, congelado, envenenado (uno a la vez e inmunidades por tipo), aturdir, atrapado, carga,
## crítico alto, ignora la Defensa, prioridad / siempre último, potencias condicionales,
## Contraplaca, Ataque en manada, Ira del Rey y Serenata.
## Las pruebas apagan los críticos (daño exacto), salvo la del crítico alto.

var catalogo: Node
var rng: RandomNumberGenerator
var mensajes: PackedStringArray = []
var golpes: Array = []          # [lado, dano]
var usados: Array = []          # [lado, id_movimiento]
var estados: Array = []         # [lado, estado]


func ejecutar() -> void:
	catalogo = autoload("Catalogo")
	rng = RandomNumberGenerator.new()
	rng.seed = 33
	_prueba_paralisis()
	_prueba_congelado()
	_prueba_envenenado()
	_prueba_un_estado()
	_prueba_aturdir()
	_prueba_atrapado()
	_prueba_carga()
	_prueba_sumergido()
	_prueba_critico_alto()
	_prueba_ignora_defensa()
	_prueba_orden()
	_prueba_potencias_condicionales()
	_prueba_contraplaca()
	_prueba_manada()
	_prueba_ira_del_rey()
	_prueba_serenata()
	_prueba_varios_golpes()


# --- Utilidades ---

func _stats(ps: int = 200, vel: int = 50) -> Dictionary[String, int]:
	return {"ps": ps, "atq": 50, "def": 50, "atqe": 50, "defe": 50, "vel": vel}


## Copia de un ataque con otros valores (precisión 100 y 50 PA por defecto: que no falle ni se acabe).
func _mov(id: StringName, cambios: Dictionary = {}) -> Movimiento:
	var copia: Movimiento = catalogo.obtener_movimiento(id).duplicate(true)
	copia.precision = 100
	copia.pa_max = 50
	for clave: String in cambios:
		copia.set(clave, cambios[clave])
	return copia


## Dino de la especie `id` que sabe `movs` (ids o Movimiento), a nivel 30.
func _dino(id: StringName, movs: Array, stats: Dictionary[String, int] = _stats()) -> DinoInstancia:
	var lista: Array[Movimiento] = []
	for m: Variant in movs:
		lista.append(m if m is Movimiento else _mov(StringName(m)))
	return DinoInstancia.crear(catalogo.obtener_especie(id), stats, Balance.NIVEL_MAXIMO, lista)


## Especie copiada con un solo tipo (para probar la tabla).
func _dino_de_tipo(tipo: String, movs: Array, stats: Dictionary[String, int] = _stats()) -> DinoInstancia:
	var dino: DinoInstancia = _dino(&"trice", movs, stats)
	dino.especie = dino.especie.duplicate()
	dino.especie.tipo = tipo
	dino.especie.tipo_secundario = ""
	return dino


func _motor(equipo: Array, rivales: Array, opciones: Dictionary = {}) -> MotorCombate:
	mensajes.clear()
	golpes.clear()
	usados.clear()
	estados.clear()
	var lista_j: Array[DinoInstancia] = []
	lista_j.assign(equipo)
	var lista_r: Array[DinoInstancia] = []
	lista_r.assign(rivales)
	var opciones_motor: Dictionary = {"criticos": false, "modo_ia": IaRival.MODO_AZAR}
	opciones_motor.merge(opciones, true)
	var motor: MotorCombate = MotorCombate.new(lista_j, lista_r, opciones_motor, rng)
	motor.mensaje.connect(func(t: String) -> void: mensajes.append(t))
	motor.golpe_recibido.connect(func(l: int, d: int, _a: int, _b: int, _m: int) -> void: golpes.append([l, d]))
	motor.movimiento_usado.connect(func(l: int, m: Movimiento) -> void: usados.append([l, m.id]))
	motor.estado_cambiado.connect(func(l: int, e: String) -> void: estados.append([l, e]))
	motor.iniciar()
	return motor


func _contar(fragmento: String) -> int:
	return Array(mensajes).filter(func(m: String) -> bool: return fragmento in m).size()


func _hay(fragmento: String) -> bool:
	return _contar(fragmento) > 0


func _usos(lado: int) -> int:
	return usados.filter(func(u: Array) -> bool: return u[0] == lado).size()


func _atacar(motor: MotorCombate, indice: int = 0) -> void:
	motor.elegir_accion({"tipo": MotorCombate.ACCION_MOVIMIENTO, "indice": indice})


# --- Estados ---

func _prueba_paralisis() -> void:
	var j: DinoInstancia = _dino(&"t_rey", ["meneo"])
	var r: DinoInstancia = _dino(&"trice", ["meneo"])
	var motor: MotorCombate = _motor([j], [r])
	var vel_antes: float = motor.rival.stat_efectiva("vel")
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_PARALIZAR)
	comprobar(r.estado == DinoInstancia.ESTADO_PARALIZADO and motor.rival.estado() == Luchador.ESTADO_PARALIZADO, "Paralizar deja al dino paralizado")
	comprobar(_hay("quedó paralizado"), "Mensaje de parálisis")
	comprobar(estados == [[MotorCombate.RIVAL, "paralizado"]], "La interfaz recibe el estado nuevo (%s)" % [estados])
	comprobar(is_equal_approx(motor.rival.stat_efectiva("vel"), vel_antes - Balance.PARALISIS_VELOCIDAD), "Parálisis: −10 de Velocidad")
	var lento: Luchador = Luchador.new(_dino(&"trice", ["meneo"], _stats(200, 1)), 1, "LENTO")
	lento.dino.estado = DinoInstancia.ESTADO_PARALIZADO
	comprobar(lento.stat_efectiva("vel") >= 1.0, "La Velocidad paralizada nunca baja de 1")
	# 45 % de no moverse.
	var perdidos: int = 0
	var intentos: int = 2000
	for i: int in intentos:
		mensajes.clear()
		if motor._no_puede_moverse(motor.rival):
			perdidos += 1
	var parte: float = float(perdidos) / intentos
	comprobar(absf(parte - Balance.PARALISIS_PROB / 100.0) < 0.04, "Paralizado: ~45 %% de turnos perdidos (%.3f)" % parte)
	# Dura hasta curar al dino: sigue después del combate y se guarda.
	var copia: DinoInstancia = DinoInstancia.desde_diccionario(r.a_diccionario(), r.especie)
	comprobar(copia.estado == DinoInstancia.ESTADO_PARALIZADO, "La parálisis se guarda con el dino")
	r.curar_todo()
	comprobar(r.estado.is_empty(), "Curar al dino quita la parálisis")


func _prueba_congelado() -> void:
	# Tundruthus es Tierra/Hielo: no se congela.
	var j: DinoInstancia = _dino(&"t_rey", ["meneo", "lanzallamas"])
	var hielo: DinoInstancia = _dino(&"tundruthus", ["meneo"])
	var motor: MotorCombate = _motor([j], [hielo])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_CONGELAR)
	comprobar(not motor.rival.esta_congelado(), "Un dino de tipo Hielo no se congela")

	# Pierde 3 acciones y se descongela.
	var r: DinoInstancia = _dino(&"trice", ["meneo"])
	motor = _motor([j], [r])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_CONGELAR)
	comprobar(motor.rival.esta_congelado() and motor.rival.estado() == Luchador.ESTADO_CONGELADO, "Congelar deja al dino congelado")
	for t: int in Balance.CONGELADO_TURNOS:
		_atacar(motor, 0)
	comprobar(_usos(MotorCombate.RIVAL) == 0 and _contar("está congelado") == 3, "Congelado: no se mueve en 3 turnos")
	comprobar(not motor.rival.esta_congelado() and _hay("se descongeló"), "Tras 3 turnos se descongela")
	comprobar(estados.back() == [MotorCombate.RIVAL, ""], "La interfaz quita la etiqueta al descongelarse")
	_atacar(motor, 0)
	comprobar(_usos(MotorCombate.RIVAL) == 1, "Descongelado, vuelve a moverse")

	# Un ataque de Fuego lo descongela al instante.
	r = _dino(&"trice", ["meneo"])
	motor = _motor([j], [r])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_CONGELAR)
	_atacar(motor, 1)
	comprobar(not motor.rival.esta_congelado() and _hay("se descongeló"), "Un ataque de Fuego descongela al instante")


func _prueba_envenenado() -> void:
	# Ferroboa es Planta/Hierro: no se envenena.
	var j: DinoInstancia = _dino(&"t_rey", ["meneo"])
	var hierro: DinoInstancia = _dino(&"ferroboa", ["meneo"])
	var motor: MotorCombate = _motor([j], [hierro])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_ENVENENAR)
	comprobar(hierro.estado.is_empty(), "Un dino de tipo Hierro no se envenena")

	# El daño crece cada dos turnos: 2, 2, 4, 4… hasta 12.
	var r: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(400))
	motor = _motor([j], [r])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_ENVENENAR)
	comprobar(r.estado == DinoInstancia.ESTADO_ENVENENADO and _hay("fue envenenado"), "Envenenar deja al dino envenenado")
	var esperados: Array[int] = [2, 2, 4, 4, 6, 6, 8, 8, 10, 10, 12, 12, 12]
	var obtenidos: Array[int] = []
	for t: int in esperados.size():
		var antes: int = r.ps_actual
		_atacar(motor, 0)
		obtenidos.append(antes - r.ps_actual)
	comprobar(obtenidos == esperados, "Daño del veneno por turno %s (esperado %s)" % [obtenidos, esperados])
	comprobar(r.estado == DinoInstancia.ESTADO_ENVENENADO, "El veneno no se va solo")
	# Solo hace daño en combate; dura hasta curar al dino. En el combate siguiente vuelve a empezar en 2.
	motor = _motor([j], [r])
	var antes_2: int = r.ps_actual
	_atacar(motor, 0)
	comprobar(antes_2 - r.ps_actual == Balance.VENENO_DANO_MIN, "En otro combate el veneno empieza de nuevo en 2")


func _prueba_un_estado() -> void:
	var j: DinoInstancia = _dino(&"t_rey", ["meneo"])
	var r: DinoInstancia = _dino(&"trice", ["meneo"])
	var motor: MotorCombate = _motor([j], [r])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_QUEMAR)
	for efecto: String in [Movimiento.EFECTO_PARALIZAR, Movimiento.EFECTO_CONGELAR, Movimiento.EFECTO_ENVENENAR]:
		motor._intentar_estado(motor.rival, efecto)
	comprobar(motor.rival.estado() == Luchador.ESTADO_QUEMADO and r.estado.is_empty() and not motor.rival.esta_congelado(),
			"Un estado a la vez: uno nuevo no reemplaza al que ya tiene")
	comprobar(estados.size() == 1, "Solo se avisa el primer estado")
	# Un dino de dos tipos con Fuego tampoco se quema (Lavasuchus: Fuego/Tierra).
	var lava: DinoInstancia = _dino(&"lavasuchus", ["meneo"])
	motor = _motor([j], [lava])
	motor._intentar_estado(motor.rival, Movimiento.EFECTO_QUEMAR)
	comprobar(not motor.rival.esta_quemado(), "Fuego no se quema")


# --- Aturdir y atrapado ---

func _prueba_aturdir() -> void:
	var golpe: Movimiento = _mov(&"patada_aviar", {"potencia": 5, "efectos": [{"efecto": "aturdir", "prob": 100}] as Array[Dictionary]})
	# Más rápido: el rival aún no actuó y pierde su acción de este turno.
	var j: DinoInstancia = _dino(&"phorusrhacos", [golpe, "meneo"], _stats(200, 99))
	var r: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(200, 10))
	var motor: MotorCombate = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(_hay("quedó aturdido") and _hay("está aturdido") and _usos(MotorCombate.RIVAL) == 0, "Aturdir: el rival pierde su acción")
	comprobar(not motor.rival.aturdido, "El aturdimiento se gasta al perder la acción")
	_atacar(motor, 1)
	comprobar(_usos(MotorCombate.RIVAL) == 1, "Al turno siguiente se mueve")
	# Más lento: el rival ya actuó, así que pierde la acción del turno siguiente.
	j = _dino(&"phorusrhacos", [golpe, "meneo"], _stats(200, 10))
	r = _dino(&"trice", ["salto_agil"], _stats(200, 99))
	motor = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(_usos(MotorCombate.RIVAL) == 1 and motor.rival.aturdido, "Si ya actuó, queda aturdido para el turno siguiente")
	_atacar(motor, 1)
	comprobar(_usos(MotorCombate.RIVAL) == 1 and _hay("está aturdido"), "…y pierde esa acción")
	# Cambiar de dino quita el aturdimiento.
	var otro: DinoInstancia = _dino(&"mozza", ["meneo"])
	motor = _motor([j, otro], [r])
	motor.jugador.aturdido = true
	motor.elegir_accion({"tipo": MotorCombate.ACCION_CAMBIO, "indice": 1})
	comprobar(not motor.equipo[0].aturdido, "Al cambiar de dino se le pasa el aturdimiento")


func _prueba_atrapado() -> void:
	# El rival atrapa al jugador con Enredo: 3 PS al final de cada turno, 3 turnos, sin poder cambiar.
	var j: DinoInstancia = _dino(&"t_rey", ["salto_agil"], _stats(300, 99))
	var otro: DinoInstancia = _dino(&"mozza", ["meneo"])
	var r: DinoInstancia = _dino(&"gigactopus", [_mov(&"enredo", {"potencia": 1})], _stats(300, 10))
	var motor: MotorCombate = _motor([j, otro], [r])
	_atacar(motor, 0)
	comprobar(motor.jugador_atrapado() and _hay("quedó atrapado"), "Enredo atrapa al rival")
	comprobar(_contar("sufre por estar atrapado") == 1, "Pierde PS al final del turno")
	var turno: int = motor.turno
	motor.elegir_accion({"tipo": MotorCombate.ACCION_CAMBIO, "indice": 1})
	comprobar(motor.turno == turno and motor.indice_activo == 0 and motor.estado == MotorCombate.Estado.ELEGIR_ACCION,
			"Atrapado no puede cambiar de dino (no gasta el turno)")
	# Los turnos siguientes vuelve a usar Enredo, pero ya está atrapado: no se reinicia.
	var ps_antes: int = j.ps_actual
	_atacar(motor, 0)
	var danos_golpe: int = golpes.filter(func(g: Array) -> bool: return g[0] == MotorCombate.JUGADOR).map(func(g: Array) -> int: return g[1]).back()
	comprobar(ps_antes - j.ps_actual == danos_golpe + 3, "Atrapado: 3 PS por turno (Enredo)")
	_atacar(motor, 0)
	comprobar(_contar("sufre por estar atrapado") == 3 and _hay("se liberó") and not motor.jugador_atrapado(), "Tras 3 turnos se libera")
	motor.elegir_accion({"tipo": MotorCombate.ACCION_CAMBIO, "indice": 1})
	comprobar(motor.indice_activo == 1, "Libre, ya puede cambiar")

	# Si quien lo atrapó sale del combate, lo suelta.
	var trampa: DinoInstancia = _dino(&"tormentoboa", [_mov(&"constrictor_de_acero", {"potencia": 1})], _stats(300, 99))
	var r2: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(300, 10))
	motor = _motor([trampa, otro], [r2])
	_atacar(motor, 0)
	comprobar(motor.rival.esta_atrapado() and motor.rival.atrapado_ps == 5, "Constrictor de acero: 5 PS por turno")
	motor.elegir_accion({"tipo": MotorCombate.ACCION_CAMBIO, "indice": 1})
	comprobar(not motor.rival.esta_atrapado() and _hay("se soltó"), "Si el que lo atrapó se va, queda libre")


# --- Carga ---

func _prueba_carga() -> void:
	var embite: Movimiento = _mov(&"embite_solar", {"efectos": [{"efecto": "carga", "sumergido": false}] as Array[Dictionary]})
	var j: DinoInstancia = _dino(&"t_rey", [embite, "meneo"], _stats(300, 99))
	var r: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(300, 10))
	var motor: MotorCombate = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(_hay("se prepara para usar") and r.ps_actual == r.ps_max() and _usos(MotorCombate.JUGADOR) == 0, "Carga: el primer turno se prepara sin atacar")
	comprobar(j.pa_actuales[0] == embite.pa_max - 1, "Gasta sus PA al prepararse")
	comprobar(motor.accion_forzada(motor.jugador).get("carga", false), "El turno siguiente está obligado a soltarlo")
	# Aunque elija otro ataque, suelta el cargado.
	_atacar(motor, 1)
	comprobar(usados.has([MotorCombate.JUGADOR, &"embite_solar"]) and r.ps_actual < r.ps_max(), "En el segundo turno ataca")
	comprobar(j.pa_actuales[0] == embite.pa_max - 1 and j.pa_actuales[1] == j.ataques[1].pa_max, "Soltarlo no gasta más PA")
	comprobar(motor.accion_forzada(motor.jugador).is_empty(), "Después puede elegir de nuevo")
	# Si no puede moverse mientras carga, lo pierde.
	_atacar(motor, 0)
	motor._intentar_estado(motor.jugador, Movimiento.EFECTO_CONGELAR)
	comprobar(motor.jugador.cargando == null, "Congelado, pierde el ataque que cargaba")


func _prueba_sumergido() -> void:
	# Emboscada de magma: el jugador es más lento; mientras está sumergido, el rival falla.
	var j: DinoInstancia = _dino(&"lavasuchus", ["emboscada_de_magma"], _stats(300, 10))
	var r: DinoInstancia = _dino(&"trice", [_mov(&"golpe_otonal")], _stats(300, 99))
	var motor: MotorCombate = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(motor.jugador.sumergido and _hay("se sumergió"), "Emboscada de magma: se sumerge")
	var ps_antes: int = j.ps_actual
	mensajes.clear()
	_atacar(motor, 0)
	comprobar(j.ps_actual == ps_antes and _hay("TRICE rival falló"), "Sumergido, no se le puede golpear (%s)" % [mensajes])
	comprobar(r.ps_actual < r.ps_max() and not motor.jugador.sumergido, "Sale y ataca en el segundo turno")


# --- Daño ---

func _prueba_critico_alto() -> void:
	var j: DinoInstancia = _dino(&"t_rey", ["meneo"])
	var r: DinoInstancia = _dino(&"trice", ["meneo"])
	var motor: MotorCombate = _motor([j], [r], {"criticos": true})
	var hacha: Movimiento = _mov(&"hacha_pico")
	var normal: Movimiento = _mov(&"aranazo")
	var intentos: int = 4000
	var altos: int = 0
	var comunes: int = 0
	for i: int in intentos:
		altos += 1 if motor._es_critico(hacha) else 0
		comunes += 1 if motor._es_critico(normal) else 0
	comprobar(absf(float(altos) / intentos - 0.25) < 0.03, "Hacha pico: ~25 %% de crítico (%.3f)" % (float(altos) / intentos))
	comprobar(absf(float(comunes) / intentos - Balance.PROB_CRITICO) < 0.02, "Un ataque normal: ~7.8 %% (%.3f)" % (float(comunes) / intentos))


func _prueba_ignora_defensa() -> void:
	var j: DinoInstancia = _dino(&"carnopress", ["meneo"])
	var r: DinoInstancia = _dino(&"trice", ["meneo"])
	var motor: MotorCombate = _motor([j], [r])
	var cornada: Movimiento = _mov(&"cornada_subterranea")
	var sin_efecto: Movimiento = _mov(&"cornada_subterranea", {"efectos": [] as Array[Dictionary]})
	var base: int = motor.calcular_dano(motor.jugador, motor.rival, cornada, 1.0)
	motor.rival.etapas["def"] = 2.0
	motor.rival.etapas["defe"] = 2.0
	comprobar(motor.calcular_dano(motor.jugador, motor.rival, cornada, 1.0) == base, "Ignora las subidas de Defensa del rival")
	comprobar(motor.calcular_dano(motor.jugador, motor.rival, sin_efecto, 1.0) < base, "Sin el efecto, las subidas sí cuentan")
	comprobar(motor.rival.etapas["def"] == 2.0, "Las etapas del rival no cambian")
	motor.rival.etapas["def"] = -2.0
	motor.rival.etapas["defe"] = -2.0
	comprobar(motor.calcular_dano(motor.jugador, motor.rival, cornada, 1.0) > base, "Las bajadas de Defensa sí cuentan")


func _prueba_orden() -> void:
	# Siempre último: aunque sea mucho más rápido.
	var j: DinoInstancia = _dino(&"glacitaurus", ["avalancha"], _stats(300, 99))
	var r: DinoInstancia = _dino(&"trice", [_mov(&"golpe_otonal")], _stats(300, 10))
	var motor: MotorCombate = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(usados.size() == 2 and usados[0][0] == MotorCombate.RIVAL, "Avalancha siempre ataca al último")
	# Prioridad gana a la Velocidad.
	j = _dino(&"mozza", ["mordisco"], _stats(300, 99))
	r = _dino(&"deprax", [_mov(&"giro_torpedo")], _stats(300, 10))
	motor = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(usados[0][0] == MotorCombate.RIVAL, "Con prioridad ataca primero aunque sea más lento")
	# Prioridad contra siempre último.
	j = _dino(&"glacitaurus", ["avalancha"], _stats(300, 99))
	motor = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(usados[0][0] == MotorCombate.RIVAL, "Prioridad antes que siempre último")


func _prueba_potencias_condicionales() -> void:
	var j: DinoInstancia = _dino(&"t_doom", ["meneo"])
	var r: DinoInstancia = _dino(&"mozza", ["meneo"])
	var motor: MotorCombate = _motor([j], [r])
	var a: Luchador = motor.jugador
	var d: Luchador = motor.rival
	var quemador: Movimiento = _mov(&"quemador_de_almas")
	comprobar(motor.potencia_de(a, d, quemador) == 90, "Quemador de almas: 90 sin quemadura")
	d.quemadura_turnos = 2
	comprobar(motor.potencia_de(a, d, quemador) == 120, "…y 120 si el rival ya estaba quemado")
	d.quemadura_turnos = 0
	var colmillo: Movimiento = _mov(&"colmillo_de_escarcha")
	r.estado = DinoInstancia.ESTADO_PARALIZADO
	comprobar(motor.potencia_de(a, d, colmillo) == 120, "Colmillo de escarcha: 120 contra un paralizado")
	r.estado = ""
	comprobar(motor.potencia_de(a, d, colmillo) == colmillo.potencia, "…y su potencia normal si no")
	comprobar(motor.potencia_de(a, d, _mov(&"pesca_submarina")) == 100, "Pesca submarina: 100 contra Agua")
	var avalancha: Movimiento = _mov(&"avalancha")
	comprobar(motor.potencia_de(a, d, avalancha) == avalancha.potencia, "Avalancha sin haber sido golpeado: potencia normal")
	a.golpeado_este_turno = true
	comprobar(motor.potencia_de(a, d, avalancha) == 120, "Avalancha tras ser golpeado: 120")
	var emboscada: Movimiento = _mov(&"emboscada_voladora")
	comprobar(motor.potencia_de(a, d, emboscada) == 100, "Emboscada voladora antes que el rival: 100")
	d.actuo_este_turno = true
	comprobar(motor.potencia_de(a, d, emboscada) == emboscada.potencia, "…y su potencia normal si el rival ya actuó")
	var impulso: Movimiento = _mov(&"impulso_cerox")
	j.ps_actual = r.ps_actual + 1
	comprobar(motor.potencia_de(a, d, impulso) == 100, "Impulso Cerox con más PS que el rival: 100")
	j.ps_actual = r.ps_actual
	comprobar(motor.potencia_de(a, d, impulso) == impulso.potencia, "…y su potencia normal con los mismos PS")
	var furia: Movimiento = _mov(&"furia_abisal")
	comprobar(motor.potencia_de(a, d, furia) == furia.potencia, "Furia abisal con PS completos: potencia normal")
	j.ps_actual = floori(j.ps_max() / 2.0) - 1
	comprobar(motor.potencia_de(a, d, furia) == 120, "Furia abisal con menos de la mitad: 120")
	# En combate: Avalancha (siempre último) recibe el golpe y pega con 120.
	var g: DinoInstancia = _dino(&"glacitaurus", ["avalancha"], _stats(300, 99))
	var rival: DinoInstancia = _dino(&"trice", [_mov(&"golpe_otonal")], _stats(300, 10))
	motor = _motor([g], [rival])
	var esperado_120: int = motor.calcular_dano_bruto(120, "Hielo", motor.jugador, motor.rival, 1.0)
	var ps_antes: int = rival.ps_actual
	_atacar(motor, 0)
	var dano: int = ps_antes - rival.ps_actual
	comprobar(dano >= roundi(esperado_120 * Balance.AZAR_DANO_MIN) - 1 and dano <= esperado_120, "Avalancha en combate golpea con 120 (%d, máx. %d)" % [dano, esperado_120])


func _prueba_contraplaca() -> void:
	var j: DinoInstancia = _dino(&"minmetal", ["contraplaca", "blindaje"], _stats(300, 99))
	var r: DinoInstancia = _dino(&"trice", [_mov(&"golpe_otonal")], _stats(300, 10))
	var motor: MotorCombate = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(golpes.size() == 2 and golpes[0][0] == MotorCombate.JUGADOR and golpes[1][0] == MotorCombate.RIVAL, "Contraplaca va al último")
	comprobar(golpes.size() == 2 and golpes[1][1] == golpes[0][1] * 2, "Contraplaca devuelve el doble del daño (%s)" % [golpes])
	# Si el rival no lo golpeó, falla.
	var calma: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(300, 10))
	motor = _motor([j], [calma])
	_atacar(motor, 0)
	comprobar(_hay("MINMETAL falló") and calma.ps_actual == calma.ps_max(), "Sin golpe recibido, Contraplaca falla")


func _prueba_manada() -> void:
	var lobo: DinoInstancia = _dino(&"truenolobo", ["ataque_en_manada"])
	var caido: DinoInstancia = _dino(&"mozza", ["meneo"])
	caido.ps_actual = 0
	var amigo: DinoInstancia = _dino(&"trice", ["meneo"])
	var r: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(400, 10))
	var motor: MotorCombate = _motor([lobo, caido, amigo], [r])
	_atacar(motor, 0)
	var al_rival: int = golpes.filter(func(g: Array) -> bool: return g[0] == MotorCombate.RIVAL).size()
	comprobar(al_rival == 2 and _hay("Golpeó 2 veces"), "Ataque en manada: un golpe por dino en pie (2)")
	var seis: Array = [lobo]
	for i: int in 6:
		seis.append(_dino(&"trice", ["meneo"]))
	motor = _motor(seis, [_dino(&"trice", ["salto_agil"], _stats(400, 10))])
	_atacar(motor, 0)
	comprobar(_hay("Golpeó 6 veces"), "Ataque en manada: como mucho 6 golpes")


func _prueba_ira_del_rey() -> void:
	var resiste: String = ""
	for tipo: String in Movimiento.TIPOS:
		var efectividad: float = TablaTipos.efectividad(Movimiento.TIPO_DRAGON, tipo)
		if efectividad > 0.0 and efectividad < 1.0:
			resiste = tipo
			break
	if not comprobar(not resiste.is_empty(), "Algún tipo resiste a Dragón (tipos.md)"):
		return
	var j: DinoInstancia = _dino(&"yutyrano", ["ira_del_rey"])
	var r: DinoInstancia = _dino_de_tipo(resiste, ["salto_agil"], _stats(400, 10))
	var motor: MotorCombate = _motor([j], [r])
	var ira: Movimiento = _mov(&"ira_del_rey")
	comprobar(is_equal_approx(motor.efectividad_de(ira, motor.rival), 1.0), "Ira del Rey contra %s: ×1, nunca poco eficaz" % resiste)
	var normal: Movimiento = _mov(&"ira_del_rey", {"efectos": [] as Array[Dictionary]})
	comprobar(motor.calcular_dano(motor.jugador, motor.rival, ira, 1.0) > motor.calcular_dano(motor.jugador, motor.rival, normal, 1.0),
			"Hace más daño que un ataque de Dragón resistido")
	_atacar(motor, 0)
	comprobar(not _hay("Casi ni lo sintió"), "Sin el mensaje 'Casi ni lo sintió…'")


func _prueba_serenata() -> void:
	var j: DinoInstancia = _dino(&"tundruthus", ["serenata"])
	var r: DinoInstancia = _dino(&"trice", ["salto_agil"])
	var motor: MotorCombate = _motor([j], [r])
	j.ps_actual = 10
	_atacar(motor, 0)
	comprobar(motor.jugador.etapas["vel"] == 1.0, "Serenata sube la Velocidad 1 punto")
	comprobar(j.ps_actual == 10 + roundi(j.ps_max() * 0.2), "Serenata cura el 20 %% de los PS (%d)" % j.ps_actual)


func _prueba_varios_golpes() -> void:
	# Desgarro eléctrico: cada zarpazo tiene su probabilidad de paralizar (aquí 100 %: el primero basta).
	var desgarro: Movimiento = _mov(&"desgarro_electrico")
	for e: Dictionary in desgarro.efectos:
		if e["efecto"] == Movimiento.EFECTO_PARALIZAR:
			e["prob"] = 100
	var j: DinoInstancia = _dino(&"uthabite", [desgarro], _stats(300, 99))
	var r: DinoInstancia = _dino(&"trice", ["salto_agil"], _stats(400, 10))
	var motor: MotorCombate = _motor([j], [r])
	_atacar(motor, 0)
	comprobar(r.estado == DinoInstancia.ESTADO_PARALIZADO and _contar("quedó paralizado") == 1, "Desgarro eléctrico paraliza (una sola vez)")
	# Azote osuno: contra un rival aturdido, los dos golpes son críticos.
	var azote: Movimiento = _mov(&"azote_osuno")
	j = _dino(&"angusurus", [azote], _stats(300, 99))
	r = _dino(&"trice", ["salto_agil"], _stats(400, 10))
	motor = _motor([j], [r])
	motor.rival.aturdido = true
	_atacar(motor, 0)
	comprobar(_contar("golpe crítico") == 2, "Azote osuno: 2 críticos contra un aturdido")
