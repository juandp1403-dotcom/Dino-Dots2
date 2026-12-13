class_name Luchador
extends RefCounted
## Un dino dentro de un combate: su DinoInstancia (PS y PA persistentes) más el estado
## temporal del combate (etapas, quemadura, recarga, retroceso, bloqueo no consecutivo).
## Al terminar el combate este objeto se descarta, así que las etapas se reinician y la
## quemadura se cura (GDD 10.4 y 10.8).
## Estados (Diseñoataques.md), uno a la vez: quemado y congelado viven aquí (se curan al terminar el
## combate); paralizado y envenenado viven en el DinoInstancia (duran hasta curar al dino).

const ESTADO_QUEMADO: String = "quemado"
const ESTADO_CONGELADO: String = "congelado"
const ESTADO_PARALIZADO: String = DinoInstancia.ESTADO_PARALIZADO
const ESTADO_ENVENENADO: String = DinoInstancia.ESTADO_ENVENENADO

const STATS_CON_ETAPA: Array[String] = ["atq", "def", "atqe", "defe", "vel", "prec"]

var dino: DinoInstancia
var lado: int
## Nombre que se muestra en los mensajes ("T-REY" o "TRICE rival").
var etiqueta: String
## "prec" es la precisión de sus ataques. Puede cambiar de medio en medio punto.
var etapas: Dictionary[String, float] = {}
var quemadura_turnos: int = 0
var debe_recargar: bool = false
## Retrocedió: pierde este turno, si aún no actuó.
var retrocedio: bool = false
## Abrazo de oso: no puede moverse este turno.
var abrazado: bool = false
## Movimiento no consecutivo que no se puede elegir este turno.
var bloqueado: StringName = &""
## Movimiento no consecutivo usado en el turno en curso (pasa a `bloqueado` al final del turno).
var no_consecutivo_este_turno: StringName = &""
var debilitado_anunciado: bool = false
## Acciones que aún pierde congelado.
var congelado_turnos: int = 0
## Turnos que lleva envenenado en este combate (el daño crece cada dos).
var veneno_turnos: int = 0
## Aturdido: pierde su siguiente ataque (no se borra al final del turno; sí al cambiar de dino).
var aturdido: bool = false
## Atrapado: pierde `atrapado_ps` al final de cada turno y no puede cambiar de dino.
var atrapado_turnos: int = 0
var atrapado_ps: int = 0
## Quien lo atrapó: si sale del combate o se debilita, lo suelta.
var atrapado_por: Luchador = null
## Ataque de carga preparado: se suelta en su siguiente acción. Sumergido = no se le puede golpear.
var cargando: Movimiento = null
var sumergido: bool = false
## Lo ocurrido en el turno en curso (para las potencias condicionales y Contraplaca).
var actuo_este_turno: bool = false
var golpeado_este_turno: bool = false
var dano_recibido_este_turno: int = 0


func _init(p_dino: DinoInstancia, p_lado: int, p_etiqueta: String) -> void:
	dino = p_dino
	lado = p_lado
	etiqueta = p_etiqueta
	for stat: String in STATS_CON_ETAPA:
		etapas[stat] = 0.0


## Multiplicador de una etapa (GDD 10.4): (2+n)/2 si sube y 2/(2−n) si baja.
static func multiplicador_etapa(etapa: float) -> float:
	if etapa >= 0:
		return (2.0 + etapa) / 2.0
	return 2.0 / (2.0 - etapa)


## Estadística con su etapa aplicada. "ps" no tiene etapas.
func stat_efectiva(stat: String) -> float:
	var valor: float = dino.stat_actual(stat)
	if etapas.has(stat):
		valor *= multiplicador_etapa(etapas[stat])
	if stat == "vel" and esta_paralizado():
		valor = maxf(1.0, valor - Balance.PARALISIS_VELOCIDAD)
	return valor


func tipo() -> String:
	return dino.tipo()


func tipos() -> Array[String]:
	return dino.tipos()


func esta_debilitado() -> bool:
	return dino.esta_debilitado()


func esta_quemado() -> bool:
	return quemadura_turnos > 0


func esta_congelado() -> bool:
	return congelado_turnos > 0


func esta_paralizado() -> bool:
	return dino.estado == ESTADO_PARALIZADO


func esta_envenenado() -> bool:
	return dino.estado == ESTADO_ENVENENADO


func esta_atrapado() -> bool:
	return atrapado_turnos > 0


## Le quita `que` si lo tiene (curas de estado). True si estaba así.
func curar_estado(que: String) -> bool:
	if que.is_empty() or estado() != que:
		return false
	match que:
		ESTADO_QUEMADO:
			quemadura_turnos = 0
		ESTADO_CONGELADO:
			congelado_turnos = 0
		_:
			dino.estado = ""
			veneno_turnos = 0
	return true


## El estado que tiene ("" = ninguno).
func estado() -> String:
	if esta_quemado():
		return ESTADO_QUEMADO
	if esta_congelado():
		return ESTADO_CONGELADO
	return dino.estado


func soltar_carga() -> void:
	cargando = null
	sumergido = false


func ps_completos() -> bool:
	return dino.ps_actual >= dino.ps_max()
