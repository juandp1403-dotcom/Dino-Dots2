class_name MotorCombate
extends RefCounted
## Lógica del combate por turnos (GDD 10), sin nodos visuales.
## La interfaz escucha las señales y las muestra EN ORDEN (todas se emiten de forma síncrona
## mientras se resuelve el turno). Así la lógica se puede probar sin la interfaz.
##
## Máquina de estados (GDD 12.3):
## INTRO → ELEGIR_ACCION → RESOLVER_TURNO → FIN_DE_TURNO
##       → (ELEGIR_ACCION | CAMBIO_RIVAL | CAMBIO_OBLIGADO | VICTORIA | DERROTA)
## (ELEGIR_MOVIMIENTO, ELEGIR_DINO y MOCHILA son submenús de la interfaz dentro de ELEGIR_ACCION.)
##
## Equipo (GDD 8.5 y 10.1.1): el jugador lleva hasta 6 dinos. Cambiar de dino gasta el turno;
## si su dino se debilita y le quedan otros, el motor pasa a CAMBIO_OBLIGADO y espera
## `elegir_cambio_obligado()`. El combate se pierde solo con todo el equipo debilitado.
## Cada dino del equipo tiene su propio Luchador: las etapas y la quemadura se quedan con él al
## salir (la quemadura solo avanza mientras lucha); la recarga y el bloqueo se pierden.
##
## Dino-dots 2 (Diseñoataques.md): estados paralizado, congelado y envenenado (uno a la vez),
## aturdir, atrapado, ataques de carga, prioridad / siempre último, potencias condicionales,
## Contraplaca, Ataque en manada e Ira del Rey. Al subir de nivel el dino aprende sus ataques.
##
## Salvajes (GDD 6.3.1–6.3.2): con `salvaje` el jugador puede HUIR (siempre funciona) y lanzar
## redes (objetos.md): si atrapa, el combate termina en CAPTURA y el dino queda en `dino_capturado`.

signal mensaje(texto: String)
signal ps_cambiado(lado: int, ps_actual: int, ps_max: int)
## Cada golpe de un movimiento (no la quemadura ni el retroceso de Forcejeo).
signal golpe_recibido(lado: int, dano: int, ps_antes: int, ps_despues: int, ps_max: int)
signal movimiento_usado(lado: int, movimiento: Movimiento)
## Emboscada de magma: el dino se hunde en la lava (true) o sale de ella sin atacar (false).
signal sumergido_cambiado(lado: int, sumergido: bool)
## `estado`: "" (se curó), "quemado", "paralizado", "congelado" o "envenenado" (Luchador.estado()).
signal estado_cambiado(lado: int, estado: String)
## `cambio` > 0 si subió (la pantalla de combate lo anima antes del mensaje).
signal etapa_cambiada(lado: int, stat: String, etapa: float, cambio: float)
signal dino_debilitado(lado: int)
signal rival_enviado(luchador: Luchador)
## El dino del jugador vuelve (cambio voluntario; en el obligado ya estaba debilitado).
signal jugador_retirado(luchador: Luchador)
signal jugador_enviado(luchador: Luchador)
## El entrenador rival habla antes de enviar a su siguiente dino (Rosendo, Kelvin).
signal entrenador_habla(textos: Array)
## El jugador usó un objeto: quien creó el motor debe descontarlo de la mochila.
signal objeto_usado(id: StringName)
signal combate_terminado(resultado: int)
## La barra de experiencia del dino `indice` del equipo va de `desde` a `hasta` (de `maximo`).
## Si sube de nivel, primero llega a `maximo` y después llega `nivel_subido`.
signal experiencia_cambiada(indice: int, desde: int, hasta: int, maximo: int)
## El dino `indice` del equipo subió a `nivel` (con sus PS nuevos).
signal nivel_subido(indice: int, nivel: int, ps_actual: int, ps_max: int)
## El dino `indice` del equipo quiere aprender `movimiento` pero ya sabe 4: la interfaz pregunta
## cuál olvida (AprenderAtaque). Si tenía un hueco, lo aprende solo ("¡X aprendió Y!").
signal ataque_por_aprender(indice: int, movimiento: Movimiento)
## El jugador lanzó una red al salvaje: `sacudidas` (0–3) es cuánto aguantó antes de romperla.
signal red_lanzada(id: StringName, sacudidas: int, atrapado: bool)

enum Estado { INTRO, ELEGIR_ACCION, RESOLVER_TURNO, FIN_DE_TURNO, CAMBIO_RIVAL, CAMBIO_OBLIGADO, VICTORIA, DERROTA, HUIDA, CAPTURA }
enum Resultado { VICTORIA, DERROTA, HUIDA, CAPTURA }

const RUTA_FORCEJEO: String = "res://data/movimientos/forcejeo.tres"

const JUGADOR: int = 0
const RIVAL: int = 1

const ACCION_MOVIMIENTO: String = "movimiento"
const ACCION_OBJETO: String = "objeto"
const ACCION_CAMBIO: String = "cambio"
const ACCION_RECARGAR: String = "recargar"
const ACCION_FORCEJEO: String = "forcejeo"
## Solo contra salvajes.
const ACCION_HUIR: String = "huir"
const TEXTO_YA_TIENE_DUENO: String = "¡Ese dino ya tiene dueño!"
## Lanzar una red al salvaje que está bajo la lava (Emboscada de magma).
const TEXTO_RED_BAJO_LAVA: String = "¡%s está bajo la lava! La red no lo alcanza."

const NOMBRES_STATS_LARGOS: Dictionary[String, String] = {
	"atq": "el Ataque", "def": "la Defensa", "atqe": "el Ataque Especial",
	"defe": "la Defensa Especial", "vel": "la Velocidad", "prec": "la Precisión",
}

var estado: Estado = Estado.INTRO
## El equipo del jugador, en orden. `jugador` es el que está luchando.
var equipo: Array[Luchador] = []
var indice_activo: int = 0
var jugador: Luchador
var rival: Luchador
## Todos los dinos del rival en su orden (para los puntos del equipo).
var dinos_rivales: Array[DinoInstancia] = []
var rivales_pendientes: Array[DinoInstancia] = []
var turno: int = 0
var rng: RandomNumberGenerator

## Opciones del combate.
var modo_ia: String = IaRival.MODO_LIDER
var nombre_entrenador: String = ""
var movimiento_forcejeo: Movimiento
## Golpes críticos activos (las pruebas de daño exacto los apagan).
var criticos: bool = true
## {índice del dino rival (0 = el primero): [textos]} que dice el entrenador antes de enviarlo.
var textos_entre_dinos: Dictionary = {}
## Combate contra un dino salvaje (GDD 6.3.2): da experiencia sin el ×1.5 de los entrenadores.
var salvaje: bool = false
## Para las pruebas: puntos que recibió cada dino del equipo en este combate.
var experiencia_repartida: Array[int] = []
## El salvaje atrapado con una red (resultado CAPTURA), o null.
var dino_capturado: DinoInstancia = null
## Redes de hierro lanzadas al salvaje en este combate (la décima atrapa seguro).
var redes_hierro_lanzadas: int = 0
## Postgame (el autor): la Red de hierro ya no falla nunca. Lo pone PantallaCombate.
var red_hierro_segura: bool = false

var _rivales_enviados: int = 0


## opciones: {"modo_ia": String, "nombre_entrenador": String, "forcejeo": Movimiento,
##            "criticos": bool, "textos_entre_dinos": {int: Array[String]}, "salvaje": bool}
func _init(dinos_jugador: Array[DinoInstancia], p_dinos_rivales: Array[DinoInstancia], opciones: Dictionary = {}, p_rng: RandomNumberGenerator = null) -> void:
	rng = p_rng
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	modo_ia = opciones.get("modo_ia", IaRival.MODO_LIDER)
	nombre_entrenador = opciones.get("nombre_entrenador", "")
	movimiento_forcejeo = opciones.get("forcejeo", null)
	criticos = opciones.get("criticos", true)
	textos_entre_dinos = opciones.get("textos_entre_dinos", {})
	salvaje = opciones.get("salvaje", false)
	if movimiento_forcejeo == null:
		movimiento_forcejeo = load(RUTA_FORCEJEO) as Movimiento
	for dino: DinoInstancia in dinos_jugador:
		equipo.append(Luchador.new(dino, JUGADOR, dino.nombre_mayusculas()))
		experiencia_repartida.append(0)
	indice_activo = maxi(0, _primer_disponible())
	jugador = equipo[indice_activo]
	dinos_rivales = p_dinos_rivales.duplicate()
	rivales_pendientes = p_dinos_rivales.duplicate()
	rival = _siguiente_rival()


## Emite los mensajes de entrada y deja el motor listo para la primera acción.
func iniciar() -> void:
	estado = Estado.INTRO
	if jugador.esta_debilitado():
		push_error("MotorCombate: el jugador no tiene dinos que puedan luchar")
		_terminar(Resultado.DERROTA)
		return
	mensaje.emit("¡Adelante, %s!" % jugador.etiqueta)
	if salvaje:
		mensaje.emit("¡Un %s salvaje te sale al paso!" % rival.dino.nombre_mayusculas())
	elif nombre_entrenador.is_empty():
		mensaje.emit("¡%s te desafía!" % rival.dino.nombre_mayusculas())
	else:
		mensaje.emit("¡%s envía a %s!" % [nombre_entrenador, rival.dino.nombre_mayusculas()])
	estado = Estado.ELEGIR_ACCION


func ha_terminado() -> bool:
	return estado in [Estado.VICTORIA, Estado.DERROTA, Estado.HUIDA, Estado.CAPTURA]


# --- Consultas para la interfaz ---

## Índices de los movimientos que se pueden elegir (con PA y sin bloqueo no consecutivo).
func movimientos_disponibles(luchador: Luchador) -> Array[int]:
	var lista: Array[int] = []
	var movs: Array[Movimiento] = luchador.dino.movimientos()
	for i: int in movs.size():
		if movimiento_seleccionable(luchador, i):
			lista.append(i)
	return lista


func movimiento_seleccionable(luchador: Luchador, indice: int) -> bool:
	var mov: Movimiento = luchador.dino.movimientos()[indice]
	return luchador.dino.pa_actuales[indice] > 0 and mov.id != luchador.bloqueado


## Sin PA en ningún movimiento seleccionable: se usa Forcejeo (GDD 10.5).
func debe_usar_forcejeo(luchador: Luchador) -> bool:
	return movimientos_disponibles(luchador).is_empty()


func jugador_debe_recargar() -> bool:
	return jugador.debe_recargar


## La acción que el luchador está obligado a hacer este turno (recargar o soltar su ataque de carga),
## o {} si puede elegir.
func accion_forzada(luchador: Luchador) -> Dictionary:
	if luchador.debe_recargar:
		return {"tipo": ACCION_RECARGAR}
	if luchador.cargando != null:
		return {"tipo": ACCION_MOVIMIENTO, "carga": true}
	return {}


## Atrapado (Enredo, Constrictor de acero): el jugador no puede cambiar de dino.
func jugador_atrapado() -> bool:
	return jugador.esta_atrapado()


## Un objeto se puede usar en un dino del equipo que no esté debilitado y que lo necesite.
## `indice` = posición en el equipo (-1 = el que está luchando).
func puede_usar_objeto(id: StringName, indice: int = -1) -> bool:
	if indice < 0:
		indice = indice_activo
	if Objetos.es_red(id):
		return salvaje
	if indice >= equipo.size():
		return false
	if not Objetos.cura_estado(id).is_empty():   # congelado y quemado viven en el Luchador
		return not equipo[indice].esta_debilitado() and equipo[indice].estado() == Objetos.cura_estado(id)
	return id in Objetos.EN_COMBATE and Objetos.sirve(id, equipo[indice].dino)


## True si el dino `indice` del equipo puede entrar a luchar (no debilitado ni ya luchando).
func puede_cambiar_a(indice: int) -> bool:
	return indice >= 0 and indice < equipo.size() and indice != indice_activo and not equipo[indice].esta_debilitado()


## Índices del equipo que pueden entrar a luchar.
func dinos_para_cambio() -> Array[int]:
	var lista: Array[int] = []
	for i: int in equipo.size():
		if puede_cambiar_a(i):
			lista.append(i)
	return lista


func esperando_cambio_obligado() -> bool:
	return estado == Estado.CAMBIO_OBLIGADO


## Para los puntos del equipo: true = puede luchar, false = debilitado.
func estado_equipo_jugador() -> Array[bool]:
	var lista: Array[bool] = []
	for luchador: Luchador in equipo:
		lista.append(not luchador.esta_debilitado())
	return lista


func estado_equipo_rival() -> Array[bool]:
	var lista: Array[bool] = []
	for dino: DinoInstancia in dinos_rivales:
		lista.append(not dino.esta_debilitado())
	return lista


# --- Turno ---

## Acción del jugador: {"tipo":"movimiento","indice":i} | {"tipo":"objeto","id":&"pocion","objetivo":i} |
## (Hierba Med.: además "ataque":i, el que recupera sus PA)
## {"tipo":"cambio","indice":i} | {"tipo":"recargar"} | {"tipo":"forcejeo"}.
## Con salvajes, además: {"tipo":"huir"} y las redes ({"tipo":"objeto","id":&"red"}).
## Si el dino debe recargar o no tiene PA, el motor corrige la acción. Un cambio imposible
## (a un dino debilitado o al que ya lucha) se ignora sin gastar el turno; huir o lanzar una red
## contra un entrenador, también.
func elegir_accion(accion: Dictionary) -> void:
	if estado != Estado.ELEGIR_ACCION:
		push_error("MotorCombate: elegir_accion() fuera de ELEGIR_ACCION")
		return
	var tipo_pedido: String = accion.get("tipo", "")
	if tipo_pedido == ACCION_HUIR:
		if salvaje:
			_huir()
		return
	if tipo_pedido == ACCION_OBJETO and Objetos.es_red(StringName(accion.get("id", &""))) and not salvaje:
		mensaje.emit(TEXTO_YA_TIENE_DUENO)
		return
	if accion.get("tipo", "") == ACCION_CAMBIO and accion_forzada(jugador).is_empty() \
			and (not puede_cambiar_a(int(accion.get("indice", -1))) or jugador_atrapado()):
		return

	estado = Estado.RESOLVER_TURNO
	turno += 1
	var accion_jugador: Dictionary = _corregir_accion(jugador, accion)
	var accion_rival: Dictionary = _accion_de_la_ia()

	# Cambios de dino y objetos primero; después, por Velocidad (empate al azar).
	var orden: Array = []
	if accion_jugador["tipo"] in [ACCION_OBJETO, ACCION_CAMBIO]:
		orden = [[true, accion_jugador], [false, accion_rival]]
	elif _va_antes(accion_jugador, accion_rival):
		orden = [[true, accion_jugador], [false, accion_rival]]
	else:
		orden = [[false, accion_rival], [true, accion_jugador]]

	for par: Array in orden:
		if jugador.esta_debilitado() or rival.esta_debilitado():
			break
		# Se busca el luchador al ejecutar: tras un cambio, el rival ataca al dino que entró.
		var luchador: Luchador = jugador if par[0] else rival
		_ejecutar(luchador, par[1])
		if ha_terminado():   # el salvaje quedó atrapado
			return
		_anunciar_debilitados()

	_fin_de_turno()


## Respuesta al cambio obligado: el dino `indice` entra a luchar (no gasta turno).
func elegir_cambio_obligado(indice: int) -> bool:
	if estado != Estado.CAMBIO_OBLIGADO or not puede_cambiar_a(indice):
		return false
	_enviar_jugador(indice)
	estado = Estado.ELEGIR_ACCION
	return true


func _corregir_accion(luchador: Luchador, accion: Dictionary) -> Dictionary:
	var forzada: Dictionary = accion_forzada(luchador)
	if not forzada.is_empty():
		return forzada
	var tipo_accion: String = accion.get("tipo", "")
	if tipo_accion == ACCION_OBJETO or tipo_accion == ACCION_CAMBIO:
		return accion
	if debe_usar_forcejeo(luchador):
		return {"tipo": ACCION_FORCEJEO}
	if tipo_accion == ACCION_MOVIMIENTO and movimiento_seleccionable(luchador, int(accion.get("indice", -1))):
		return accion
	push_warning("MotorCombate: acción no válida %s; se usa el primer movimiento disponible" % accion)
	return {"tipo": ACCION_MOVIMIENTO, "indice": movimientos_disponibles(luchador)[0]}


func _accion_de_la_ia() -> Dictionary:
	var forzada: Dictionary = accion_forzada(rival)
	if not forzada.is_empty():
		return forzada
	var indice: int = IaRival.elegir(modo_ia, rival, jugador, movimientos_disponibles(rival), rng)
	if indice < 0:
		return {"tipo": ACCION_FORCEJEO}
	return {"tipo": ACCION_MOVIMIENTO, "indice": indice}


## El jugador actúa antes: por la prioridad del ataque (con prioridad > normal > siempre último)
## o, si empatan, por la Velocidad.
func _va_antes(accion_jugador: Dictionary, accion_rival: Dictionary) -> bool:
	var rango_jugador: int = _rango(jugador, accion_jugador)
	var rango_rival: int = _rango(rival, accion_rival)
	if rango_jugador != rango_rival:
		return rango_jugador > rango_rival
	return _actua_primero(jugador, rival)


## 1 = tiene prioridad, -1 = siempre ataca al último (Avalancha, Contraplaca), 0 = normal.
func _rango(luchador: Luchador, accion: Dictionary) -> int:
	if accion["tipo"] != ACCION_MOVIMIENTO:
		return 0
	var mov: Movimiento = luchador.cargando if accion.get("carga", false) else luchador.dino.movimientos()[int(accion["indice"])]
	if mov == null:
		return 0
	if mov.tiene_efecto(Movimiento.EFECTO_PRIORIDAD):
		return 1
	if mov.tiene_efecto(Movimiento.EFECTO_SIEMPRE_ULTIMO):
		return -1
	return 0


func _actua_primero(a: Luchador, b: Luchador) -> bool:
	var vel_a: float = a.stat_efectiva("vel")
	var vel_b: float = b.stat_efectiva("vel")
	if is_equal_approx(vel_a, vel_b):
		return rng.randi_range(0, 1) == 0
	return vel_a > vel_b


func _ejecutar(luchador: Luchador, accion: Dictionary) -> void:
	var objetivo: Luchador = rival if luchador == jugador else jugador
	luchador.actuo_este_turno = true
	match accion["tipo"]:
		ACCION_RECARGAR:
			luchador.debe_recargar = false
			mensaje.emit("¡%s necesita descansar!" % luchador.etiqueta)
		ACCION_OBJETO:
			_usar_objeto(StringName(accion["id"]), int(accion.get("objetivo", indice_activo)), int(accion.get("ataque", 0)))
		ACCION_CAMBIO:
			_cambiar_jugador(int(accion["indice"]))
		ACCION_FORCEJEO:
			if _no_puede_moverse(luchador):
				return
			mensaje.emit("¡A %s no le quedan PA!" % luchador.etiqueta)
			_usar_movimiento(luchador, objetivo, movimiento_forcejeo, -1)
		ACCION_MOVIMIENTO:
			if _no_puede_moverse(luchador):
				return
			if accion.get("carga", false):
				var cargado: Movimiento = luchador.cargando
				luchador.soltar_carga()
				_usar_movimiento(luchador, objetivo, cargado, -1, true)
				return
			var indice: int = int(accion["indice"])
			_usar_movimiento(luchador, objetivo, luchador.dino.movimientos()[indice], indice)


## Abrazo, retroceso, congelado, aturdido y parálisis le quitan el ataque. Si estaba cargando uno, lo pierde.
func _no_puede_moverse(luchador: Luchador) -> bool:
	if luchador.abrazado:
		mensaje.emit("¡%s no puede soltarse del abrazo!" % luchador.etiqueta)
	elif luchador.retrocedio:
		mensaje.emit("¡%s retrocedió y perdió su turno!" % luchador.etiqueta)
	elif luchador.esta_congelado():
		luchador.congelado_turnos -= 1
		mensaje.emit("¡%s está congelado y no puede moverse!" % luchador.etiqueta)
		if not luchador.esta_congelado():
			_descongelar(luchador)
	elif luchador.aturdido:
		luchador.aturdido = false
		mensaje.emit("¡%s está aturdido y no puede moverse!" % luchador.etiqueta)
	elif luchador.esta_paralizado() and _probabilidad(Balance.PARALISIS_PROB):
		mensaje.emit("¡%s está paralizado y no puede moverse!" % luchador.etiqueta)
	else:
		return false
	_soltar_carga(luchador)
	return true


func _descongelar(luchador: Luchador) -> void:
	luchador.congelado_turnos = 0
	estado_cambiado.emit(luchador.lado, luchador.estado())
	mensaje.emit("¡%s se descongeló!" % luchador.etiqueta)


func _usar_objeto(id: StringName, indice: int, ataque: int) -> void:
	if Objetos.es_red(id):
		_lanzar_red(id)
		return
	var destino: Luchador = equipo[clampi(indice, 0, equipo.size() - 1)]
	objeto_usado.emit(id)
	mensaje.emit("¡Usaste %s!" % Objetos.nombre(id))
	if destino.curar_estado(Objetos.cura_estado(id)):
		if destino == jugador:
			estado_cambiado.emit(destino.lado, destino.estado())
		mensaje.emit("¡%s ya no está %s!" % [destino.etiqueta, Objetos.cura_estado(id)])
		return
	if Objetos.restaura_todos_pa(id):
		destino.dino.restaurar_todos_pa()
		mensaje.emit("¡%s recuperó los PA de todos sus ataques!" % destino.etiqueta)
		return
	if Objetos.restaura_pa(id):
		destino.dino.restaurar_pa(ataque)
		mensaje.emit("¡%s recuperó los PA de %s!" % [destino.etiqueta, destino.dino.movimientos()[ataque].nombre])
		return
	var curado: int = destino.dino.curar_ps(Objetos.cura(id))
	if destino == jugador:
		ps_cambiado.emit(JUGADOR, jugador.dino.ps_actual, jugador.dino.ps_max())
	mensaje.emit("¡%s recuperó %d PS!" % [destino.etiqueta, curado])


# --- Salvajes: huir y atrapar ---

## Huir siempre funciona (GDD 6.3.2): termina al instante, sin ganar ni perder nada.
func _huir() -> void:
	estado = Estado.RESOLVER_TURNO
	mensaje.emit("¡Escapaste sin problemas!")
	_terminar(Resultado.HUIDA)


## objetos.md, Redes: dificultad de la especie × red × vida × estado (máximo 1). La Red de hierro
## que hace MAXIMO_REDES_HIERRO en este combate atrapa seguro.
func probabilidad_captura(id: StringName) -> float:
	if id == Objetos.RED_METALICA and redes_hierro_lanzadas + 1 >= Objetos.MAXIMO_REDES_HIERRO:
		return 1.0
	# Postgame (el autor): la Red de hierro ya no falla nunca.
	if id == Objetos.RED_METALICA and red_hierro_segura:
		return 1.0
	var red: float = Objetos.multiplicador_red(id)
	var dino: DinoInstancia = rival.dino
	var maximo: float = float(dino.ps_max())
	var vida: float = (3.0 * maximo - 2.0 * dino.ps_actual) / (3.0 * maximo)
	return minf(1.0, dificultad_captura(dino.especie) * red * vida * multiplicador_estado_captura(rival.estado()))


static func dificultad_captura(especie: DinoEspecie) -> float:
	if especie.es_legendario:
		return Balance.DIFICULTAD_LEGENDARIO
	if especie.id in Balance.ESPECIES_MUY_RARAS:
		return Balance.DIFICULTAD_MUY_RARO
	if especie.total_stats >= Balance.TOTAL_EVOLUCION:
		return Balance.DIFICULTAD_EVOLUCION
	if especie.total_stats >= Balance.TOTAL_BASE_FUERTE:
		return Balance.DIFICULTAD_BASE_FUERTE
	return Balance.DIFICULTAD_BASE


static func multiplicador_estado_captura(estado_dino: String) -> float:
	match estado_dino:
		Luchador.ESTADO_PARALIZADO, Luchador.ESTADO_CONGELADO:
			return Balance.CAPTURA_PARALIZADO_CONGELADO
		Luchador.ESTADO_QUEMADO, Luchador.ESTADO_ENVENENADO:
			return Balance.CAPTURA_QUEMADO_ENVENENADO
	return 1.0


## Se gasta la red. Si falla, el salvaje la rompe y el turno sigue (él ataca).
func _lanzar_red(id: StringName) -> void:
	if rival.sumergido:
		# Bajo la lava no se le alcanza: la red no se gasta, pero el turno sí.
		mensaje.emit(TEXTO_RED_BAJO_LAVA % rival.etiqueta)
		return
	objeto_usado.emit(id)
	mensaje.emit("¡Lanzaste una %s!" % Objetos.nombre(id).to_upper())
	var probabilidad: float = probabilidad_captura(id)
	if id == Objetos.RED_METALICA:
		redes_hierro_lanzadas += 1
	var atrapado: bool = probabilidad >= 1.0 or rng.randf() < probabilidad
	# Cuanto más cerca estuvo, más aguanta la red antes de romperse.
	var sacudidas: int = 3 if atrapado else clampi(int(probabilidad * 4.0 + rng.randf()), 0, 2)
	red_lanzada.emit(id, sacudidas, atrapado)
	if not atrapado:
		mensaje.emit("¡El dino rompió la red!")
		return
	dino_capturado = rival.dino
	mensaje.emit("¡Atrapaste a %s!" % rival.dino.nombre_mayusculas())
	_terminar(Resultado.CAPTURA)


## Cambio voluntario: el dino activo vuelve y entra el elegido.
func _cambiar_jugador(indice: int) -> void:
	_soltar_carga(jugador)
	mensaje.emit("¡Vuelve, %s!" % jugador.etiqueta)
	jugador_retirado.emit(jugador)
	_enviar_jugador(indice)


func _enviar_jugador(indice: int) -> void:
	_al_salir(jugador)
	indice_activo = indice
	jugador = equipo[indice]
	jugador.retrocedio = false
	jugador.abrazado = false
	mensaje.emit("¡Adelante, %s!" % jugador.etiqueta)
	jugador_enviado.emit(jugador)


## Al cambiar de dino, el que sale pierde la recarga, el bloqueo, el aturdimiento, la carga y lo
## que lo atrapaba. Las etapas y los estados duran todo el combate.
func _al_salir(luchador: Luchador) -> void:
	luchador.debe_recargar = false
	luchador.retrocedio = false
	luchador.abrazado = false
	luchador.bloqueado = &""
	luchador.no_consecutivo_este_turno = &""
	luchador.aturdido = false
	_soltar_carga(luchador)
	_liberar(luchador)


## Pierde el ataque que cargaba. Si estaba bajo la lava (Emboscada de magma), sale sin atacar.
func _soltar_carga(luchador: Luchador) -> void:
	if luchador.sumergido:
		sumergido_cambiado.emit(luchador.lado, false)
	luchador.soltar_carga()


## `soltando`: segundo turno de un ataque de carga (ya gastó sus PA al prepararlo).
func _usar_movimiento(usuario: Luchador, objetivo: Luchador, mov: Movimiento, indice: int, soltando: bool = false) -> void:
	if indice >= 0 and mov.pa_max > 0:
		usuario.dino.pa_actuales[indice] = maxi(0, usuario.dino.pa_actuales[indice] - 1)
	var carga: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_CARGA)
	if not carga.is_empty() and not soltando:
		# Primer turno: se prepara (Embite solar) o se sumerge (Emboscada de magma).
		usuario.cargando = mov
		usuario.sumergido = bool(carga.get("sumergido", false))
		if usuario.sumergido:
			sumergido_cambiado.emit(usuario.lado, true)
			mensaje.emit("¡%s se sumergió y no se le puede golpear!" % usuario.etiqueta)
		else:
			mensaje.emit("¡%s se prepara para usar %s!" % [usuario.etiqueta, mov.nombre.to_upper()])
		return
	mensaje.emit("¡%s usó %s!" % [usuario.etiqueta, mov.nombre.to_upper()])
	movimiento_usado.emit(usuario.lado, mov)
	if objetivo.sumergido and mov.apunta_al_rival():
		mensaje.emit("¡El ataque de %s falló!" % usuario.etiqueta)
		return
	if not _acierta(usuario, mov):
		mensaje.emit("¡El ataque de %s falló!" % usuario.etiqueta)
		var al_fallar: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_RETROCESO_AL_FALLAR)
		if not al_fallar.is_empty():
			var dano: int = calcular_dano_bruto(int(al_fallar["potencia"]), Movimiento.TIPO_NORMAL, usuario, usuario, -1.0)
			mensaje.emit("¡%s se golpeó por el impulso!" % usuario.etiqueta)
			_aplicar_golpe(usuario, dano)
		return

	# Solo si acierta (regla del autor, GDD 15.1).
	if mov.tiene_efecto(Movimiento.EFECTO_NO_CONSECUTIVO):
		usuario.no_consecutivo_este_turno = mov.id
	if mov.tiene_efecto(Movimiento.EFECTO_RECARGA):
		usuario.debe_recargar = true
	match mov.categoria:
		Movimiento.CATEGORIA_ESTADO:
			_aplicar_etapas(usuario, objetivo, mov)
			# Serenata: además de subir la Velocidad, cura.
			if mov.tiene_efecto(Movimiento.EFECTO_CURAR) and not usuario.ps_completos():
				_curar_con_movimiento(usuario, mov)
		Movimiento.CATEGORIA_CURACION:
			_curar_con_movimiento(usuario, mov)
		_:
			_ataque_con_dano(usuario, objetivo, mov)


func _acierta(usuario: Luchador, mov: Movimiento) -> bool:
	if mov.tiene_efecto(Movimiento.EFECTO_INFALIBLE):
		return true
	# La precisión bajada no estorba a lo que el dino hace sobre sí mismo.
	var factor: float = Luchador.multiplicador_etapa(usuario.etapas["prec"]) if mov.apunta_al_rival() else 1.0
	return rng.randf() * 100.0 < mov.precision * factor


func _ataque_con_dano(usuario: Luchador, objetivo: Luchador, mov: Movimiento) -> void:
	var devolver: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_DEVOLVER_DANO)
	if not devolver.is_empty():
		_devolver_dano(usuario, objetivo, float(devolver.get("multiplicador", 2.0)))
		return
	var efectividad: float = efectividad_de(mov, objetivo)
	# ×0 (tipos.md): Eléctrico contra Tierra y Tierra contra Volador no hacen nada.
	if TablaTipos.no_afecta(efectividad):
		mensaje.emit("No afecta a %s…" % objetivo.etiqueta)
		return
	var golpes: int = 1
	var multigolpe: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_MULTIGOLPE)
	if not multigolpe.is_empty():
		golpes = rng.randi_range(int(multigolpe["min"]), int(multigolpe["max"]))
	var manada: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_MANADA)
	if not manada.is_empty():
		golpes = clampi(_en_pie(usuario.lado), 1, int(manada.get("max", Balance.MAX_EQUIPO)))
	var varios_golpes: bool = not multigolpe.is_empty() or not manada.is_empty()
	var dano_total: int = 0
	var golpes_dados: int = 0
	for i: int in golpes:
		if objetivo.esta_debilitado():
			break
		var dano: int = calcular_dano(usuario, objetivo, mov)
		# Azote osuno: contra un rival aturdido, todos sus golpes son críticos.
		var critico: bool = _es_critico(mov) or (mov.tiene_efecto(Movimiento.EFECTO_CRITICOS_SI_ATURDIDO) and objetivo.aturdido)
		if critico:
			dano = maxi(Balance.DANO_MINIMO, roundi(dano * Balance.MULTIPLICADOR_CRITICO))
		if mov.tipo == Movimiento.TIPO_NORMAL:
			dano = mini(dano, floori(objetivo.dino.ps_max() * Balance.TOPE_NORMAL))
		dano_total += _aplicar_golpe(objetivo, dano, critico)
		golpes_dados += 1
	_registrar_golpe(objetivo, dano_total)

	if TablaTipos.es_muy_eficaz(efectividad):
		mensaje.emit("¡Es muy eficaz!")
	elif TablaTipos.es_poco_eficaz(efectividad):
		mensaje.emit("No es muy eficaz…")
	if varios_golpes:
		mensaje.emit("¡Golpeó %d veces!" % golpes_dados)
	# Un ataque de Fuego descongela al instante (Diseñoataques.md).
	if mov.tipo == Movimiento.TIPO_FUEGO and objetivo.esta_congelado() and not objetivo.esta_debilitado():
		_descongelar(objetivo)

	var robo: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_ROBO_VIDA)
	if not robo.is_empty() and dano_total > 0 and not usuario.esta_debilitado():
		var cura: int = maxi(1, roundi(dano_total * float(robo["porcentaje"]) / 100.0))
		var curado: int = usuario.dino.curar_ps(cura)
		if curado > 0:
			ps_cambiado.emit(usuario.lado, usuario.dino.ps_actual, usuario.dino.ps_max())
			mensaje.emit("¡%s robó %d PS a %s!" % [usuario.etiqueta, curado, objetivo.etiqueta])

	var autodano: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_AUTODANO)
	if not autodano.is_empty() and dano_total > 0:
		var retroceso: int = maxi(1, roundi(dano_total * float(autodano["fraccion"])))
		mensaje.emit("¡%s se hirió con el retroceso!" % usuario.etiqueta)
		_aplicar_dano_directo(usuario, retroceso)

	if not objetivo.esta_debilitado():
		if mov.tiene_efecto(Movimiento.EFECTO_ABRAZO):
			objetivo.abrazado = true
			mensaje.emit("¡%s abrazó a %s con fuerza!" % [usuario.etiqueta, objetivo.etiqueta])
		var quemar: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_QUEMAR)
		if not quemar.is_empty() and _probabilidad(int(quemar["prob"])):
			_intentar_estado(objetivo, Movimiento.EFECTO_QUEMAR)
		var retroceso_efecto: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_RETROCESO)
		if not retroceso_efecto.is_empty() and _probabilidad(int(retroceso_efecto["prob"])):
			objetivo.retrocedio = true
		# Aturdir: pierde su siguiente ataque, en este turno o en el próximo.
		var aturdir: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_ATURDIR)
		if not aturdir.is_empty() and _probabilidad_en(int(aturdir["prob"]), golpes_dados) and not objetivo.aturdido:
			objetivo.aturdido = true
			mensaje.emit("¡%s quedó aturdido!" % objetivo.etiqueta)
		# Paralizar, congelar y envenenar: con varios golpes, cada golpe tiene su probabilidad.
		for efecto: String in [Movimiento.EFECTO_PARALIZAR, Movimiento.EFECTO_CONGELAR, Movimiento.EFECTO_ENVENENAR]:
			var datos: Dictionary = mov.obtener_efecto(efecto)
			if not datos.is_empty() and _probabilidad_en(int(datos.get("prob", 100)), golpes_dados):
				_intentar_estado(objetivo, efecto)
		var atrapar: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_ATRAPAR)
		if not atrapar.is_empty() and not objetivo.esta_atrapado():
			objetivo.atrapado_turnos = int(atrapar["turnos"])
			objetivo.atrapado_ps = int(atrapar["ps"])
			objetivo.atrapado_por = usuario
			mensaje.emit("¡%s quedó atrapado!" % objetivo.etiqueta)
	_aplicar_etapas(usuario, objetivo, mov)


## Contraplaca: si el rival lo golpeó en este turno, le devuelve `multiplicador` veces ese daño; si no, falla.
func _devolver_dano(usuario: Luchador, objetivo: Luchador, multiplicador: float) -> void:
	if usuario.dano_recibido_este_turno <= 0:
		mensaje.emit("¡El ataque de %s falló!" % usuario.etiqueta)
		return
	var dano: int = maxi(Balance.DANO_MINIMO, roundi(usuario.dano_recibido_este_turno * multiplicador))
	_registrar_golpe(objetivo, _aplicar_golpe(objetivo, dano))


func _registrar_golpe(objetivo: Luchador, dano: int) -> void:
	if dano > 0:
		objetivo.golpeado_este_turno = true
		objetivo.dano_recibido_este_turno += dano


## Dinos del lado que no están debilitados (Ataque en manada).
func _en_pie(lado: int) -> int:
	if lado == JUGADOR:
		return equipo.filter(func(l: Luchador) -> bool: return not l.esta_debilitado()).size()
	return dinos_rivales.filter(func(d: DinoInstancia) -> bool: return not d.esta_debilitado()).size()


## Efectividad del ataque contra los tipos del objetivo. Ira del Rey nunca es poco eficaz (mínimo ×1).
func efectividad_de(mov: Movimiento, objetivo: Luchador) -> float:
	var efectividad: float = TablaTipos.efectividad_contra(mov.tipo, objetivo.tipos())
	if mov.tiene_efecto(Movimiento.EFECTO_NUNCA_POCO_EFICAZ) and efectividad > 0.0:
		efectividad = maxf(1.0, efectividad)
	return efectividad


func _curar_con_movimiento(usuario: Luchador, mov: Movimiento) -> void:
	var porcentaje: float = mov.obtener_efecto(Movimiento.EFECTO_CURAR).get("porcentaje", 0.0)
	if usuario.ps_completos():
		mensaje.emit("¡Los PS de %s ya están al máximo!" % usuario.etiqueta)
		return
	var curado: int = usuario.dino.curar_ps(roundi(usuario.dino.ps_max() * porcentaje / 100.0))
	ps_cambiado.emit(usuario.lado, usuario.dino.ps_actual, usuario.dino.ps_max())
	mensaje.emit("¡%s recuperó %d PS!" % [usuario.etiqueta, curado])


## Aplica los efectos de etapa de un movimiento (cada uno con su probabilidad).
func _aplicar_etapas(usuario: Luchador, objetivo: Luchador, mov: Movimiento) -> void:
	for efecto: Dictionary in mov.obtener_efectos(Movimiento.EFECTO_ETAPA):
		var destino: Luchador = usuario if efecto["objetivo"] == Movimiento.OBJETIVO_USUARIO else objetivo
		if destino.esta_debilitado():
			continue
		if not _probabilidad(int(efecto.get("prob", 100))):
			continue
		cambiar_etapa(destino, efecto["stat"], float(efecto["cambio"]))


func cambiar_etapa(destino: Luchador, stat: String, cambio: float) -> void:
	var actual: float = destino.etapas[stat]
	var nueva: float = clampf(actual + cambio, Balance.ETAPA_MIN, Balance.ETAPA_MAX)
	var nombre_stat: String = NOMBRES_STATS_LARGOS[stat]
	if nueva == actual:
		mensaje.emit("¡%s de %s no puede %s más!" % [_primera_mayuscula(nombre_stat), destino.etiqueta, "subir" if cambio > 0 else "bajar"])
		return
	destino.etapas[stat] = nueva
	etapa_cambiada.emit(destino.lado, stat, nueva, nueva - actual)
	var verbo: String = "subió" if cambio > 0 else "bajó"
	if absf(nueva - actual) >= 2.0:
		verbo += " mucho"
	mensaje.emit("¡%s de %s %s!" % [_primera_mayuscula(nombre_stat), destino.etiqueta, verbo])


## `efecto`: "quemar", "paralizar", "congelar" o "envenenar". Un dino tiene un solo estado: si ya
## tiene uno, el nuevo no lo reemplaza. Fuego no se quema, Hielo no se congela y Hierro no se
## envenena (tipos.md).
func _intentar_estado(objetivo: Luchador, efecto: String) -> void:
	if objetivo.esta_debilitado() or not objetivo.estado().is_empty() or TablaTipos.es_inmune(objetivo.tipos(), efecto):
		return
	var texto: String = ""
	match efecto:
		Movimiento.EFECTO_QUEMAR:
			objetivo.quemadura_turnos = Balance.QUEMADURA_TURNOS
			texto = "¡%s se quemó!"
		Movimiento.EFECTO_CONGELAR:
			objetivo.congelado_turnos = Balance.CONGELADO_TURNOS
			_soltar_carga(objetivo)
			texto = "¡%s se congeló!"
		Movimiento.EFECTO_PARALIZAR:
			objetivo.dino.estado = Luchador.ESTADO_PARALIZADO
			texto = "¡%s quedó paralizado! Puede que no se mueva."
		Movimiento.EFECTO_ENVENENAR:
			objetivo.dino.estado = Luchador.ESTADO_ENVENENADO
			objetivo.veneno_turnos = 0
			texto = "¡%s fue envenenado!"
		_:
			return
	estado_cambiado.emit(objetivo.lado, objetivo.estado())
	mensaje.emit(texto % objetivo.etiqueta)


## Golpe crítico (diseño, "Ataque crítico"): cada golpe que hace daño tiene un 7.8 % (Hacha pico y
## Hachazo, el de su efecto "critico_alto"). No aplica a curas, quemadura, retroceso ni al golpe
## contra sí mismo al fallar.
func _es_critico(mov: Movimiento = null) -> bool:
	var prob: float = Balance.PROB_CRITICO
	if mov != null and mov.tiene_efecto(Movimiento.EFECTO_CRITICO_ALTO):
		prob = float(mov.obtener_efecto(Movimiento.EFECTO_CRITICO_ALTO)["prob"]) / 100.0
	return criticos and rng.randf() < prob


func _probabilidad(porcentaje: int) -> bool:
	if porcentaje >= 100:
		return true
	return rng.randf() * 100.0 < porcentaje


## Al menos una vez en `intentos` tiradas (un efecto por golpe en los ataques de varios golpes).
func _probabilidad_en(porcentaje: int, intentos: int) -> bool:
	for i: int in maxi(1, intentos):
		if _probabilidad(porcentaje):
			return true
	return false


# --- Daño ---

## Daño de un movimiento (GDD 10.3). `factor_azar` < 0 sortea el azar 0.85–1.00.
func calcular_dano(atacante: Luchador, defensor: Luchador, mov: Movimiento, factor_azar: float = -1.0) -> int:
	var por_vida: float = mov.obtener_efecto(Movimiento.EFECTO_POTENCIA_POR_VIDA).get("porcentaje", 0.0)
	# Los PS que se suman a la potencia son los de nivel 30: el nivel ya cuenta en el factor del daño.
	var potencia: float = potencia_de(atacante, defensor, mov) + atacante.dino.ps_max_total() * por_vida / 100.0
	# Ignora la Defensa (Cornada subterránea, Perforadora, Prensa marina): no cuentan sus subidas.
	var guardadas: Dictionary[String, float] = {}
	if mov.tiene_efecto(Movimiento.EFECTO_IGNORA_DEFENSA):
		for stat: String in ["def", "defe"]:
			guardadas[stat] = defensor.etapas[stat]
			defensor.etapas[stat] = minf(0.0, defensor.etapas[stat])
	var dano: int = calcular_dano_bruto(potencia, mov.tipo, atacante, defensor, factor_azar,
			mov.tiene_efecto(Movimiento.EFECTO_NUNCA_POCO_EFICAZ))
	for stat: String in guardadas:
		defensor.etapas[stat] = guardadas[stat]
	return dano


## Potencia del ataque, con la de su condición si se cumple (Quemador de almas, Avalancha…).
func potencia_de(atacante: Luchador, defensor: Luchador, mov: Movimiento) -> int:
	var si: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_POTENCIA_SI)
	if si.is_empty() or not _cumple(si, atacante, defensor):
		return mov.potencia
	return int(si["potencia"])


func _cumple(si: Dictionary, atacante: Luchador, defensor: Luchador) -> bool:
	match si["condicion"]:
		Movimiento.CONDICION_RIVAL_QUEMADO:
			return defensor.esta_quemado()
		Movimiento.CONDICION_RIVAL_PARALIZADO:
			return defensor.esta_paralizado()
		Movimiento.CONDICION_RIVAL_DE_TIPO:
			return defensor.tipos().has(String(si["tipo"]))
		Movimiento.CONDICION_GOLPEADO:
			return atacante.golpeado_este_turno
		Movimiento.CONDICION_ATACA_PRIMERO:
			return not defensor.actuo_este_turno
		Movimiento.CONDICION_MAS_PS:
			return atacante.dino.ps_actual > defensor.dino.ps_actual
		Movimiento.CONDICION_MENOS_MITAD:
			return atacante.dino.ps_actual * 2 < atacante.dino.ps_max()
	return false


## `nunca_poco_eficaz` (Ira del Rey): si el tipo del rival lo resiste, hace ×1.
func calcular_dano_bruto(potencia: float, tipo_mov: String, atacante: Luchador, defensor: Luchador, factor_azar: float, nunca_poco_eficaz: bool = false) -> int:
	if factor_azar < 0.0:
		factor_azar = rng.randf_range(Balance.AZAR_DANO_MIN, Balance.AZAR_DANO_MAX)
	var a: float = TablaTipos.ataque_efectivo(tipo_mov, atacante)
	var d: float = maxf(1.0, TablaTipos.defensa_efectiva(tipo_mov, defensor))
	# Dino-dots 2 (GDD 6.1): × factor del nivel del atacante. Entre dos dinos del mismo nivel, el
	# combate dura lo mismo a nivel 5 que a nivel 30.
	var base: float = potencia * (a / d) * Balance.FACTOR_DANO * Niveles.factor(atacante.dino.nivel)
	var efectividad: float = TablaTipos.efectividad_contra(tipo_mov, defensor.tipos())
	if nunca_poco_eficaz and efectividad > 0.0:
		efectividad = maxf(1.0, efectividad)
	var dano: float = base * efectividad * factor_azar
	return maxi(Balance.DANO_MINIMO, roundi(dano))


## Aplica un golpe con la regla "no morir de un golpe". Devuelve el daño real.
func _aplicar_golpe(objetivo: Luchador, dano: int, critico: bool = false) -> int:
	var ps_antes: int = objetivo.dino.ps_actual
	var aguanto: bool = false
	if Balance.PROTECCION_GOLPE_UNICO and ps_antes >= objetivo.dino.ps_max() and dano >= ps_antes:
		dano = ps_antes - 1
		aguanto = true
	dano = mini(dano, ps_antes)
	objetivo.dino.ps_actual = ps_antes - dano
	golpe_recibido.emit(objetivo.lado, dano, ps_antes, objetivo.dino.ps_actual, objetivo.dino.ps_max())
	ps_cambiado.emit(objetivo.lado, objetivo.dino.ps_actual, objetivo.dino.ps_max())
	if critico:
		mensaje.emit("¡Un golpe crítico!")
	if aguanto:
		mensaje.emit("¡%s aguantó el golpe!" % objetivo.etiqueta)
	return dano


## Daño que no es un golpe (quemadura, retroceso de Forcejeo): sin protección.
func _aplicar_dano_directo(objetivo: Luchador, dano: int) -> void:
	objetivo.dino.ps_actual = maxi(0, objetivo.dino.ps_actual - dano)
	ps_cambiado.emit(objetivo.lado, objetivo.dino.ps_actual, objetivo.dino.ps_max())


# --- Fin de turno ---

func _fin_de_turno() -> void:
	estado = Estado.FIN_DE_TURNO
	for luchador: Luchador in [jugador, rival]:
		_danos_de_fin_de_turno(luchador)
	_anunciar_debilitados()

	for luchador: Luchador in [jugador, rival]:
		luchador.abrazado = false
		luchador.retrocedio = false
		luchador.bloqueado = luchador.no_consecutivo_este_turno
		luchador.no_consecutivo_este_turno = &""
		luchador.actuo_este_turno = false
		luchador.golpeado_este_turno = false
		luchador.dano_recibido_este_turno = 0

	if _primer_disponible() < 0:
		if equipo.size() > 1:
			mensaje.emit("¡No te quedan dinos que puedan luchar!")
		mensaje.emit("¡Perdiste el combate!")
		_terminar(Resultado.DERROTA)
		return
	if rival.esta_debilitado():
		if rivales_pendientes.is_empty():
			mensaje.emit("¡Ganaste!")
			_terminar(Resultado.VICTORIA)
			return
		estado = Estado.CAMBIO_RIVAL
		var textos: Array = textos_entre_dinos.get(_rivales_enviados, [])
		if not textos.is_empty():
			entrenador_habla.emit(textos)
		rival = _siguiente_rival()
		mensaje.emit("¡%s envía a %s!" % [nombre_entrenador, rival.dino.nombre_mayusculas()])
		rival_enviado.emit(rival)
	if jugador.esta_debilitado():
		estado = Estado.CAMBIO_OBLIGADO
	else:
		estado = Estado.ELEGIR_ACCION


## Quemadura, veneno y atrapado.
func _danos_de_fin_de_turno(luchador: Luchador) -> void:
	if luchador.esta_debilitado():
		return
	if luchador.esta_quemado():
		mensaje.emit("¡%s sufre por la quemadura!" % luchador.etiqueta)
		_aplicar_dano_directo(luchador, Balance.QUEMADURA_DANO)
		luchador.quemadura_turnos -= 1
		if luchador.esta_debilitado():
			return
		if not luchador.esta_quemado():
			estado_cambiado.emit(luchador.lado, luchador.estado())
			mensaje.emit("¡%s ya no está quemado!" % luchador.etiqueta)
	elif luchador.esta_envenenado():
		# 2 PS los turnos 1–2, 4 los 3–4… hasta 12 (Diseñoataques.md).
		luchador.veneno_turnos += 1
		var dano: int = mini(Balance.VENENO_DANO_MAX, Balance.VENENO_DANO_MIN * ceili(luchador.veneno_turnos / 2.0))
		mensaje.emit("¡%s sufre por el veneno!" % luchador.etiqueta)
		_aplicar_dano_directo(luchador, dano)
		if luchador.esta_debilitado():
			return
	if luchador.esta_atrapado():
		var captor: Luchador = rival if luchador == jugador else jugador
		if luchador.atrapado_por != captor or captor.esta_debilitado():
			_liberar(luchador)
			mensaje.emit("¡%s se soltó!" % luchador.etiqueta)
			return
		mensaje.emit("¡%s sufre por estar atrapado!" % luchador.etiqueta)
		_aplicar_dano_directo(luchador, luchador.atrapado_ps)
		luchador.atrapado_turnos -= 1
		if not luchador.esta_atrapado():
			_liberar(luchador)
			if not luchador.esta_debilitado():
				mensaje.emit("¡%s se liberó!" % luchador.etiqueta)


func _liberar(luchador: Luchador) -> void:
	luchador.atrapado_turnos = 0
	luchador.atrapado_ps = 0
	luchador.atrapado_por = null


func _anunciar_debilitados() -> void:
	for luchador: Luchador in [jugador, rival]:
		if luchador.esta_debilitado() and not luchador.debilitado_anunciado:
			luchador.debilitado_anunciado = true
			_soltar_carga(luchador)
			dino_debilitado.emit(luchador.lado)
			mensaje.emit("¡%s se debilitó!" % luchador.etiqueta)
			if luchador.lado == RIVAL:
				_repartir_experiencia(luchador.dino)


# --- Experiencia (GDD 6.1) ---

## El dino que luchó se lleva el 100 % y los demás del equipo que no estén debilitados, el 50 %.
func _repartir_experiencia(vencido: DinoInstancia) -> void:
	if not jugador.esta_debilitado():
		var puntos: int = Niveles.exp_por_vencer(vencido, jugador.dino.nivel, not salvaje)
		if not jugador.dino.en_nivel_maximo():
			mensaje.emit("¡%s ganó %d puntos de experiencia!" % [jugador.etiqueta, puntos])
		_dar_experiencia(indice_activo, puntos)
	var anunciado: bool = false
	for i: int in equipo.size():
		var dino: DinoInstancia = equipo[i].dino
		if i == indice_activo or dino.esta_debilitado() or dino.en_nivel_maximo():
			continue
		if not anunciado:
			anunciado = true
			mensaje.emit("El resto del equipo también ganó experiencia.")
		_dar_experiencia(i, Niveles.parte_equipo(Niveles.exp_por_vencer(vencido, dino.nivel, not salvaje)))


## Suma la experiencia nivel a nivel, para que la barra se llene, suba y vuelva a empezar.
func _dar_experiencia(indice: int, puntos: int) -> void:
	var luchador: Luchador = equipo[indice]
	var dino: DinoInstancia = luchador.dino
	experiencia_repartida[indice] += puntos
	var restantes: int = puntos
	while restantes > 0 and not dino.en_nivel_maximo():
		var desde: int = dino.experiencia
		var maximo: int = dino.exp_para_subir()
		var paso: int = mini(restantes, maximo - desde)
		restantes -= paso
		experiencia_cambiada.emit(indice, desde, desde + paso, maximo)
		dino.ganar_experiencia(paso)
		if dino.experiencia == 0 and paso == maximo - desde:
			nivel_subido.emit(indice, dino.nivel, dino.ps_actual, dino.ps_max())
			if indice == indice_activo:
				ps_cambiado.emit(JUGADOR, dino.ps_actual, dino.ps_max())
			mensaje.emit("¡%s subió al nivel %d!" % [luchador.etiqueta, dino.nivel])
			_aprender_del_nivel(indice)


## Los ataques que su forma aprende en el nivel nuevo (aprendizaje.md). Con un hueco libre los aprende
## solo; con 4 ataques, la interfaz pregunta cuál olvida (`ataque_por_aprender`).
func _aprender_del_nivel(indice: int) -> void:
	var luchador: Luchador = equipo[indice]
	for mov: Movimiento in luchador.dino.ataques_del_nivel(luchador.dino.nivel):
		if luchador.dino.aprender(mov):
			mensaje.emit("¡%s aprendió %s!" % [luchador.etiqueta, mov.nombre.to_upper()])
		else:
			ataque_por_aprender.emit(indice, mov)


## Primer dino del equipo que puede luchar (-1 si ninguno).
func _primer_disponible() -> int:
	for i: int in equipo.size():
		if not equipo[i].esta_debilitado():
			return i
	return -1


func _siguiente_rival() -> Luchador:
	var dino: DinoInstancia = rivales_pendientes.pop_front()
	_rivales_enviados += 1
	return Luchador.new(dino, RIVAL, ("%s salvaje" if salvaje else "%s rival") % dino.nombre_mayusculas())


func _terminar(resultado: Resultado) -> void:
	match resultado:
		Resultado.VICTORIA: estado = Estado.VICTORIA
		Resultado.DERROTA: estado = Estado.DERROTA
		Resultado.HUIDA: estado = Estado.HUIDA
		Resultado.CAPTURA: estado = Estado.CAPTURA
	combate_terminado.emit(resultado)


static func _primera_mayuscula(texto: String) -> String:
	return texto.left(1).to_upper() + texto.substr(1)
