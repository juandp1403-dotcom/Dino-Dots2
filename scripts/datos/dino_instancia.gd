class_name DinoInstancia
extends RefCounted
## Un dino concreto (el del jugador o uno de un rival): especie, stats generadas,
## nivel, experiencia, PS y PA actuales.
## `stats` es el reparto de la especie a nivel 30 (su máximo, GDD 6.1). Lo que se usa en el
## combate es `stat_actual()` y `ps_max()`, que lo escalan según el nivel.
## Los datos temporales del combate (etapas, quemadura…) NO van aquí, sino en el Luchador.

var especie: DinoEspecie
var stats: Dictionary[String, int] = {}
var ps_actual: int = 0
var pa_actuales: Array[int] = []
var nivel: int = Balance.NIVEL_MAXIMO
## Puntos acumulados para pasar al siguiente nivel (de 0 a `exp_para_subir()` − 1).
var experiencia: int = 0
## Evolucionará al terminar el combate (GDD 6.2). Se marca al subir de nivel si ya tiene el nivel
## de su evolución; se borra al evolucionar o si el jugador la cancela (vuelve a marcarse en la
## siguiente subida).
var evolucion_pendiente: bool = false


## Sin `p_nivel`, el dino queda a nivel 30: sus stats son exactamente `p_stats`.
## Los dinos del juego se crean con `EstadoJuego.crear_dino()`, que los deja a nivel 5.
static func crear(p_especie: DinoEspecie, p_stats: Dictionary[String, int], p_nivel: int = Balance.NIVEL_MAXIMO) -> DinoInstancia:
	var dino: DinoInstancia = DinoInstancia.new()
	dino.especie = p_especie
	dino.stats = p_stats.duplicate()
	dino.nivel = clampi(p_nivel, Balance.NIVEL_MINIMO, Balance.NIVEL_MAXIMO)
	dino.curar_todo()
	return dino


func nombre() -> String:
	return especie.nombre


func nombre_mayusculas() -> String:
	return especie.nombre.to_upper()


## Tipo principal.
func tipo() -> String:
	return especie.tipo


## Uno o dos tipos.
func tipos() -> Array[String]:
	return especie.tipos()


## PS máximos a su nivel: round((PS + 30) × factor).
func ps_max() -> int:
	return Niveles.stat_en_nivel(ps_max_total(), nivel)


## PS máximos a nivel 30 (no cambian con el nivel; los usan las fórmulas que suman PS a la potencia).
func ps_max_total() -> int:
	return GeneradorStats.ps_maximos(stats)


## Una estadística ("atq", "vel"…) a su nivel.
func stat_actual(nombre_stat: String) -> int:
	return Niveles.stat_en_nivel(stats[nombre_stat], nivel)


func exp_para_subir() -> int:
	return Niveles.exp_para_subir(nivel)


func en_nivel_maximo() -> bool:
	return nivel >= Balance.NIVEL_MAXIMO


## Suma experiencia y sube los niveles que toque. Los PS máximos crecen y los actuales suben lo
## mismo (el daño recibido se conserva). Devuelve cuántos niveles subió.
func ganar_experiencia(puntos: int) -> int:
	var subidos: int = 0
	if en_nivel_maximo():
		return 0
	experiencia += maxi(0, puntos)
	while not en_nivel_maximo() and experiencia >= exp_para_subir():
		experiencia -= exp_para_subir()
		subir_nivel()
		subidos += 1
	if en_nivel_maximo():
		experiencia = 0
	return subidos


func subir_nivel() -> void:
	if en_nivel_maximo():
		return
	var antes: int = ps_max()
	nivel += 1
	if ps_actual > 0:
		ps_actual = mini(ps_max(), ps_actual + ps_max() - antes)
	if puede_evolucionar():
		evolucion_pendiente = true


## Su especie evoluciona y ya tiene el nivel (lo que pide el Ámbar).
func puede_evolucionar() -> bool:
	return especie.evoluciona() and nivel >= especie.nivel_evolucion


## Pasa a la especie siguiente con sus stats de esta partida. Conserva el nivel, la experiencia y,
## en proporción, los PS y los PA de cada hueco de ataque (GDD 6.2).
func evolucionar(especie_nueva: DinoEspecie, stats_nuevas: Dictionary[String, int]) -> void:
	var parte_ps: float = float(ps_actual) / ps_max()
	var partes_pa: Array[float] = []
	for i: int in pa_actuales.size():
		partes_pa.append(float(pa_actuales[i]) / maxi(1, especie.movimientos[i].pa_max))
	especie = especie_nueva
	stats = stats_nuevas.duplicate()
	ps_actual = clampi(roundi(parte_ps * ps_max()), 1 if parte_ps > 0.0 else 0, ps_max())
	pa_actuales.clear()
	for i: int in especie.movimientos.size():
		var parte: float = partes_pa[i] if i < partes_pa.size() else 1.0
		pa_actuales.append(roundi(parte * especie.movimientos[i].pa_max))
	evolucion_pendiente = false


func movimientos() -> Array[Movimiento]:
	return especie.movimientos


func esta_debilitado() -> bool:
	return ps_actual <= 0


## Restaura PS y PA al máximo.
func curar_todo() -> void:
	ps_actual = ps_max()
	pa_actuales.clear()
	for mov: Movimiento in especie.movimientos:
		pa_actuales.append(mov.pa_max)


## Cura PS sin pasar del máximo. Devuelve los PS realmente curados.
func curar_ps(cantidad: int) -> int:
	var antes: int = ps_actual
	ps_actual = mini(ps_max(), ps_actual + cantidad)
	return ps_actual - antes


func faltan_pa(indice: int = -1) -> bool:
	if indice >= 0:
		return pa_actuales[indice] < especie.movimientos[indice].pa_max
	for i: int in pa_actuales.size():
		if faltan_pa(i):
			return true
	return false


func restaurar_pa(indice: int) -> void:
	pa_actuales[indice] = especie.movimientos[indice].pa_max


func a_diccionario() -> Dictionary:
	return {
		"especie": String(especie.id),
		"stats": stats.duplicate(),
		"ps_actual": ps_actual,
		"pa_actuales": pa_actuales.duplicate(),
		"nivel": nivel,
		"experiencia": experiencia,
		"evolucion_pendiente": evolucion_pendiente,
	}


## Reconstruye un dino desde un Dictionary (por ejemplo leído de JSON, donde los
## números llegan como float). Devuelve null si los datos no son válidos.
static func desde_diccionario(datos: Dictionary, p_especie: DinoEspecie) -> DinoInstancia:
	if p_especie == null:
		return null
	var dino: DinoInstancia = DinoInstancia.new()
	dino.especie = p_especie
	var stats_leidas: Dictionary = datos.get("stats", {})
	for stat: String in DinoEspecie.STATS:
		if not stats_leidas.has(stat):
			return null
		dino.stats[stat] = int(stats_leidas[stat])
	dino.nivel = clampi(int(datos.get("nivel", Balance.NIVEL_MINIMO)), Balance.NIVEL_MINIMO, Balance.NIVEL_MAXIMO)
	dino.experiencia = clampi(int(datos.get("experiencia", 0)), 0, maxi(0, dino.exp_para_subir() - 1))
	dino.evolucion_pendiente = bool(datos.get("evolucion_pendiente", false)) and dino.puede_evolucionar()
	dino.ps_actual = clampi(int(datos.get("ps_actual", dino.ps_max())), 0, dino.ps_max())
	var pa_leidos: Array = datos.get("pa_actuales", [])
	for i: int in p_especie.movimientos.size():
		var pa_max: int = p_especie.movimientos[i].pa_max
		dino.pa_actuales.append(clampi(int(pa_leidos[i]), 0, pa_max) if i < pa_leidos.size() else pa_max)
	return dino
