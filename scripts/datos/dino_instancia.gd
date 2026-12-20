class_name DinoInstancia
extends RefCounted
## Un dino concreto (el del jugador o uno de un rival): especie, stats generadas,
## nivel, experiencia, sus ataques (hasta 4, con sus PA), PS y estado.
## `stats` es el reparto de la especie a nivel 30 (su máximo, GDD 6.1). Lo que se usa en el
## combate es `stat_actual()` y `ps_max()`, que lo escalan según el nivel.
## Los datos temporales del combate (etapas, quemadura…) NO van aquí, sino en el Luchador.

## Estados que duran hasta curar al dino (Diseñoataques.md). Quemado y congelado son del combate.
const ESTADO_PARALIZADO: String = "paralizado"
const ESTADO_ENVENENADO: String = "envenenado"
## Cuántos ataques sabe a la vez (aprendizaje.md).
const MAX_ATAQUES: int = 4
const RUTA_MOVIMIENTO: String = "res://data/movimientos/%s.tres"

var especie: DinoEspecie
var stats: Dictionary[String, int] = {}
var ps_actual: int = 0
## Los ataques que sabe este dino (Dino-dots 2): aprende y olvida al subir de nivel.
var ataques: Array[Movimiento] = []
## PA de cada ataque, en el orden de `ataques`.
var pa_actuales: Array[int] = []
## "" o ESTADO_PARALIZADO / ESTADO_ENVENENADO.
var estado: String = ""
var nivel: int = Balance.NIVEL_MAXIMO
## Puntos acumulados para pasar al siguiente nivel (de 0 a `exp_para_subir()` − 1).
var experiencia: int = 0
## Evolucionará al terminar el combate (GDD 6.2). Se marca al subir de nivel si ya tiene el nivel
## de su evolución; se borra al evolucionar o si el jugador la cancela (vuelve a marcarse en la
## siguiente subida).
var evolucion_pendiente: bool = false
## Mote que le puso el jugador al atraparlo (objetos.md, Redes). Vacío = el nombre de la especie.
var mote: String = ""


## Sin `p_nivel`, el dino queda a nivel 30: sus stats son exactamente `p_stats`.
## Sin `p_ataques`, sabe los 4 ataques de su especie (`especie.movimientos`).
## Los dinos del juego se crean con `EstadoJuego.crear_dino()`, que los deja a nivel 5 con los
## ataques que les tocan por su nivel (aprendizaje.md).
static func crear(p_especie: DinoEspecie, p_stats: Dictionary[String, int], p_nivel: int = Balance.NIVEL_MAXIMO, p_ataques: Array[Movimiento] = []) -> DinoInstancia:
	var dino: DinoInstancia = DinoInstancia.new()
	dino.especie = p_especie
	dino.stats = p_stats.duplicate()
	dino.nivel = clampi(p_nivel, Balance.NIVEL_MINIMO, Balance.NIVEL_MAXIMO)
	dino.ataques = p_ataques.duplicate() if not p_ataques.is_empty() else p_especie.movimientos.duplicate()
	dino.curar_todo()
	return dino


## Carga un ataque por su id (sin pasar por el Catalogo, que es un autoload).
static func cargar_movimiento(id: StringName) -> Movimiento:
	var ruta: String = RUTA_MOVIMIENTO % id
	return load(ruta) as Movimiento if ResourceLoader.exists(ruta) else null


func nombre() -> String:
	return especie.nombre if mote.is_empty() else mote


func nombre_mayusculas() -> String:
	return nombre().to_upper()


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


## Pasa a la especie siguiente con sus stats de esta partida. Conserva el nivel, la experiencia,
## sus ataques con sus PA y, en proporción, los PS (GDD 6.2). El primer ataque de la forma nueva
## se aprende aparte (`primer_ataque_de_la_forma()`, aprendizaje.md).
func evolucionar(especie_nueva: DinoEspecie, stats_nuevas: Dictionary[String, int]) -> void:
	var parte_ps: float = float(ps_actual) / ps_max()
	especie = especie_nueva
	stats = stats_nuevas.duplicate()
	ps_actual = clampi(roundi(parte_ps * ps_max()), 1 if parte_ps > 0.0 else 0, ps_max())
	evolucion_pendiente = false


func movimientos() -> Array[Movimiento]:
	return ataques


func sabe(mov: Movimiento) -> bool:
	return mov != null and ataques.any(func(m: Movimiento) -> bool: return m.id == mov.id)


## Los ataques que su forma actual aprende justo en `p_nivel` y que aún no sabe (aprendizaje.md).
func ataques_del_nivel(p_nivel: int) -> Array[Movimiento]:
	var lista: Array[Movimiento] = []
	for entrada: Dictionary in especie.aprendizaje:
		if int(entrada["nivel"]) != p_nivel:
			continue
		var mov: Movimiento = cargar_movimiento(StringName(entrada["movimiento"]))
		if mov != null and not sabe(mov) and not lista.has(mov):
			lista.append(mov)
	return lista


## Al evolucionar aprende al momento el primero de su forma nueva (null si ya lo sabe o no hay).
func primer_ataque_de_la_forma() -> Movimiento:
	if especie.aprendizaje.is_empty():
		return null
	var mov: Movimiento = cargar_movimiento(StringName(especie.aprendizaje[0]["movimiento"]))
	return null if sabe(mov) else mov


## Lo aprende si tiene un hueco libre (con todos sus PA). Devuelve false si ya sabe 4 o ya lo sabe.
func aprender(mov: Movimiento) -> bool:
	if mov == null or sabe(mov) or ataques.size() >= MAX_ATAQUES:
		return false
	ataques.append(mov)
	pa_actuales.append(mov.pa_max)
	return true


## Olvida el ataque `indice` y aprende `mov` en su lugar, con todos sus PA.
func reemplazar_ataque(indice: int, mov: Movimiento) -> void:
	ataques[indice] = mov
	pa_actuales[indice] = mov.pa_max


func esta_debilitado() -> bool:
	return ps_actual <= 0


## Restaura PS y PA al máximo y quita el estado.
func curar_todo() -> void:
	ps_actual = ps_max()
	estado = ""
	pa_actuales.clear()
	for mov: Movimiento in ataques:
		pa_actuales.append(mov.pa_max)


## Cura PS sin pasar del máximo. Devuelve los PS realmente curados.
func curar_ps(cantidad: int) -> int:
	var antes: int = ps_actual
	ps_actual = mini(ps_max(), ps_actual + cantidad)
	return ps_actual - antes


func faltan_pa(indice: int = -1) -> bool:
	if indice >= 0:
		return pa_actuales[indice] < ataques[indice].pa_max
	for i: int in pa_actuales.size():
		if faltan_pa(i):
			return true
	return false


func restaurar_pa(indice: int) -> void:
	pa_actuales[indice] = ataques[indice].pa_max


## Raíz vigorosa: todos los ataques con sus PA llenos.
func restaurar_todos_pa() -> void:
	for i: int in pa_actuales.size():
		restaurar_pa(i)


func a_diccionario() -> Dictionary:
	return {
		"especie": String(especie.id),
		"stats": stats.duplicate(),
		"ps_actual": ps_actual,
		"ataques": ataques.map(func(m: Movimiento) -> String: return String(m.id)),
		"pa_actuales": pa_actuales.duplicate(),
		"estado": estado,
		"nivel": nivel,
		"experiencia": experiencia,
		"evolucion_pendiente": evolucion_pendiente,
		"mote": mote,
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
	dino.mote = String(datos.get("mote", ""))
	var leido: String = String(datos.get("estado", ""))
	dino.estado = leido if leido in [ESTADO_PARALIZADO, ESTADO_ENVENENADO] else ""
	# Partidas anteriores al Hito 3b: sabe los 4 ataques de su especie.
	if datos.has("ataques"):
		for id: Variant in datos["ataques"]:
			var mov: Movimiento = cargar_movimiento(StringName(String(id)))
			if mov != null and dino.ataques.size() < MAX_ATAQUES:
				dino.ataques.append(mov)
	if dino.ataques.is_empty():
		dino.ataques = p_especie.movimientos.duplicate()
	var pa_leidos: Array = datos.get("pa_actuales", [])
	for i: int in dino.ataques.size():
		var pa_max: int = dino.ataques[i].pa_max
		dino.pa_actuales.append(clampi(int(pa_leidos[i]), 0, pa_max) if i < pa_leidos.size() else pa_max)
	return dino
