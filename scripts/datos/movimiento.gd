class_name Movimiento
extends Resource
## Datos de un movimiento (GDD 10.6). Los valores viven en res://data/movimientos/*.tres.
##
## Formato de `efectos` (cada efecto es un Dictionary con la clave "efecto"):
##   {"efecto":"quemar", "prob":15}
##   {"efecto":"etapa", "objetivo":"rival"|"usuario", "stat":"def", "cambio":-1, "prob":100}
##   {"efecto":"retroceso", "prob":10}             (el rival pierde este turno, si aún no actuó)
##   {"efecto":"robo_vida", "porcentaje":40}
##   {"efecto":"multigolpe", "min":3, "max":6}
##   {"efecto":"recarga"}
##   {"efecto":"no_consecutivo"}
##   {"efecto":"retroceso_al_fallar", "potencia":30}
##   {"efecto":"curar", "porcentaje":50}           (parte de los PS máximos)
##   {"efecto":"infalible"}                        (nunca falla)
##   {"efecto":"potencia_por_vida", "porcentaje":15}  (suma a la potencia esa parte de los PS máximos del usuario)
##   {"efecto":"prioridad"}                        (actúa antes, sin importar la Velocidad)
##   {"efecto":"abrazo"}                           (el rival no puede moverse este turno)
##   {"efecto":"autodano", "fraccion":0.25}        (el usuario recibe esa fracción del daño causado)
## Dino-dots 2 (Diseñoataques.md). En el Hito 3 solo son datos; el combate los usa desde el Hito 3b:
##   {"efecto":"paralizar", "prob":20}
##   {"efecto":"congelar", "prob":15}
##   {"efecto":"envenenar", "prob":40}
##   {"efecto":"atrapar", "turnos":3, "ps":3}       (pierde PS al final de cada turno y no puede cambiar)
##   {"efecto":"aturdir", "prob":30}               (el rival pierde su siguiente acción)
##   {"efecto":"carga", "sumergido":false}         (prepara un turno y ataca en el siguiente)
##   {"efecto":"critico_alto", "prob":25}
##   {"efecto":"ignora_defensa"}                   (no cuenta las subidas de Defensa del rival)
##   {"efecto":"siempre_ultimo"}
##   {"efecto":"potencia_si", "condicion":"rival_quemado", "potencia":120}  (ver CONDICION_*)
##   {"efecto":"devolver_dano", "multiplicador":2} (Contraplaca)
##   {"efecto":"manada", "max":6}                  (un golpe por cada dino del equipo en pie)
##   {"efecto":"nunca_poco_eficaz"}
##   {"efecto":"criticos_si_aturdido"}

const TIPO_NORMAL: String = "Normal"
const TIPO_FUEGO: String = "Fuego"
const TIPO_AGUA: String = "Agua"
const TIPO_PLANTA: String = "Planta"
const TIPO_TIERRA: String = "Tierra"
const TIPO_HIELO: String = "Hielo"
const TIPO_ELECTRICO: String = "Eléctrico"
const TIPO_VOLADOR: String = "Volador"
const TIPO_LUCHA: String = "Lucha"
const TIPO_HIERRO: String = "Hierro"
const TIPO_DRAGON: String = "Dragón"
## Los 11 tipos (tipos.md), en el orden del documento. Normal solo existe para los ataques.
const TIPOS: Array[String] = [TIPO_NORMAL, TIPO_FUEGO, TIPO_AGUA, TIPO_PLANTA, TIPO_TIERRA, TIPO_HIELO,
		TIPO_ELECTRICO, TIPO_VOLADOR, TIPO_LUCHA, TIPO_HIERRO, TIPO_DRAGON]

const CATEGORIA_DANO: String = "Dano"
const CATEGORIA_ESTADO: String = "Estado"
const CATEGORIA_CURACION: String = "Curacion"

const EFECTO_QUEMAR: String = "quemar"
const EFECTO_ETAPA: String = "etapa"
const EFECTO_RETROCESO: String = "retroceso"
const EFECTO_ROBO_VIDA: String = "robo_vida"
const EFECTO_MULTIGOLPE: String = "multigolpe"
const EFECTO_RECARGA: String = "recarga"
const EFECTO_NO_CONSECUTIVO: String = "no_consecutivo"
const EFECTO_RETROCESO_AL_FALLAR: String = "retroceso_al_fallar"
const EFECTO_CURAR: String = "curar"
const EFECTO_PRIORIDAD: String = "prioridad"
const EFECTO_ABRAZO: String = "abrazo"
const EFECTO_AUTODANO: String = "autodano"
const EFECTO_INFALIBLE: String = "infalible"
const EFECTO_POTENCIA_POR_VIDA: String = "potencia_por_vida"
const EFECTO_PARALIZAR: String = "paralizar"
const EFECTO_CONGELAR: String = "congelar"
const EFECTO_ENVENENAR: String = "envenenar"
const EFECTO_ATRAPAR: String = "atrapar"
const EFECTO_ATURDIR: String = "aturdir"
const EFECTO_CARGA: String = "carga"
const EFECTO_CRITICO_ALTO: String = "critico_alto"
const EFECTO_IGNORA_DEFENSA: String = "ignora_defensa"
const EFECTO_SIEMPRE_ULTIMO: String = "siempre_ultimo"
const EFECTO_POTENCIA_SI: String = "potencia_si"
const EFECTO_DEVOLVER_DANO: String = "devolver_dano"
const EFECTO_MANADA: String = "manada"
const EFECTO_NUNCA_POCO_EFICAZ: String = "nunca_poco_eficaz"
const EFECTO_CRITICOS_SI_ATURDIDO: String = "criticos_si_aturdido"

## Condiciones de "potencia_si".
const CONDICION_RIVAL_QUEMADO: String = "rival_quemado"
const CONDICION_RIVAL_PARALIZADO: String = "rival_paralizado"
const CONDICION_RIVAL_DE_TIPO: String = "rival_de_tipo"  # con "tipo"
const CONDICION_GOLPEADO: String = "golpeado_este_turno"
const CONDICION_ATACA_PRIMERO: String = "ataca_primero"
const CONDICION_MAS_PS: String = "mas_ps_que_rival"
const CONDICION_MENOS_MITAD: String = "menos_mitad_ps"
const TEXTO_CONDICION: Dictionary[String, String] = {
	CONDICION_RIVAL_QUEMADO: "si el rival está quemado",
	CONDICION_RIVAL_PARALIZADO: "si el rival está paralizado",
	CONDICION_RIVAL_DE_TIPO: "contra el tipo %s",
	CONDICION_GOLPEADO: "si el rival lo golpeó en ese turno",
	CONDICION_ATACA_PRIMERO: "si ataca antes que el rival",
	CONDICION_MAS_PS: "si tiene más PS que el rival",
	CONDICION_MENOS_MITAD: "si le queda menos de la mitad de sus PS",
}

const OBJETIVO_RIVAL: String = "rival"
const OBJETIVO_USUARIO: String = "usuario"

@export var id: StringName
@export var nombre: String
@export_enum("Normal", "Fuego", "Agua", "Planta", "Tierra", "Hielo", "Eléctrico", "Volador", "Lucha", "Hierro", "Dragón") var tipo: String = ""
@export_enum("Dano", "Estado", "Curacion") var categoria: String = ""
## ★ El ataque emblema de algún dino (Diseñoataques.md). Nunca es un ataque extra (aprendizaje.md).
@export var emblema: bool = false
@export var potencia: int = 0
## PA máximos. 0 significa PA infinitos (solo Forcejeo).
@export var pa_max: int = 10
@export_range(1, 100) var precision: int = 100
@export var efectos: Array[Dictionary] = []


## Nombre de cada estadística en las descripciones.
const NOMBRES_STAT: Dictionary[String, String] = {
	"atq": "el Ataque", "def": "la Defensa", "atqe": "el Ataque especial", "defe": "la Defensa especial", "vel": "la Velocidad",
	"prec": "la Precisión",
}


## Lo que hace el ataque, en palabras ("Daña al rival. Puede quemarlo (15 %).").
func describir() -> String:
	var frases: PackedStringArray = []
	if es_de_dano():
		frases.append("Daña al rival.")
	for e: Dictionary in efectos:
		match e.get("efecto", ""):
			EFECTO_QUEMAR:
				frases.append("Puede quemarlo (%d %%)." % int(e["prob"]))
			EFECTO_ETAPA:
				var cambio: float = float(e["cambio"])
				var frase: String = "%s %s punto%s %s%s" % ["Sube" if cambio > 0 else "Baja", str(snappedf(absf(cambio), 0.1)).trim_suffix(".0").replace(".", ","), "" if absf(cambio) <= 1.0 else "s",
						NOMBRES_STAT.get(e["stat"], ""), " del rival" if e["objetivo"] == OBJETIVO_RIVAL else " de tu dino"]
				frases.append(frase + (" (%d %%)." % int(e["prob"]) if int(e.get("prob", 100)) < 100 else "."))
			EFECTO_RETROCESO:
				frases.append("Si aún no atacó, pierde su turno." if int(e["prob"]) >= 100 \
						else "Si aún no atacó, puede perder su turno (%d %%)." % int(e["prob"]))
			EFECTO_PRIORIDAD:
				frases.append("Actúa primero.")
			EFECTO_ABRAZO:
				frases.append("El rival no puede moverse este turno.")
			EFECTO_ROBO_VIDA:
				frases.append("Tu dino recupera el %d %% del daño." % int(e["porcentaje"]))
			EFECTO_MULTIGOLPE:
				frases.append("Golpea de %d a %d veces." % [int(e["min"]), int(e["max"])])
			EFECTO_RECARGA:
				frases.append("Si acierta, tu dino descansa un turno.")
			EFECTO_NO_CONSECUTIVO:
				frases.append("Si acierta, no se puede usar seguido.")
			EFECTO_RETROCESO_AL_FALLAR:
				frases.append("Si falla, tu dino se hace daño.")
			EFECTO_INFALIBLE:
				frases.append("Nunca falla.")
			EFECTO_POTENCIA_POR_VIDA:
				frases.append("Suma a su potencia el %d %% de la vida total de tu dino." % int(e["porcentaje"]))
			EFECTO_CURAR:
				frases.append("Tu dino recupera el %d %% de su vida total." % int(e["porcentaje"]))
			EFECTO_AUTODANO:
				frases.append("Tu dino recibe 1/%d del daño que causa." % roundi(1.0 / float(e["fraccion"])))
			EFECTO_PARALIZAR:
				frases.append(_con_prob("Paraliza al rival", e))
			EFECTO_CONGELAR:
				frases.append(_con_prob("Congela al rival", e))
			EFECTO_ENVENENAR:
				frases.append(_con_prob("Envenena al rival", e))
			EFECTO_ATURDIR:
				frases.append(_con_prob("Aturde al rival", e))
			EFECTO_ATRAPAR:
				frases.append("Lo atrapa %d turnos: pierde %d PS cada turno y no puede cambiar." % [int(e["turnos"]), int(e["ps"])])
			EFECTO_CARGA:
				frases.append("Se sumerge un turno y ataca en el siguiente." if e.get("sumergido", false) \
						else "Se prepara un turno y ataca en el siguiente.")
			EFECTO_CRITICO_ALTO:
				frases.append("%d %% de golpe crítico." % int(e["prob"]))
			EFECTO_IGNORA_DEFENSA:
				frases.append("Ignora las subidas de Defensa del rival.")
			EFECTO_SIEMPRE_ULTIMO:
				frases.append("Siempre actúa al último.")
			EFECTO_POTENCIA_SI:
				var condicion: String = TEXTO_CONDICION.get(e["condicion"], "")
				if e["condicion"] == CONDICION_RIVAL_DE_TIPO:
					condicion = condicion % e["tipo"]
				frases.append("Potencia %d %s." % [int(e["potencia"]), condicion])
			EFECTO_DEVOLVER_DANO:
				frases.append("Si el rival lo golpeó, le devuelve el doble del daño; si no, falla.")
			EFECTO_MANADA:
				frases.append("Un golpe por cada dino de tu equipo en pie.")
			EFECTO_NUNCA_POCO_EFICAZ:
				frases.append("Nunca es poco eficaz.")
			EFECTO_CRITICOS_SI_ATURDIDO:
				frases.append("Contra un rival aturdido, los golpes son críticos.")
	return " ".join(frases)


static func _con_prob(frase: String, efecto: Dictionary) -> String:
	var prob: int = int(efecto.get("prob", 100))
	return frase + ("." if prob >= 100 else " (%d %%)." % prob)


func es_de_dano() -> bool:
	return categoria == CATEGORIA_DANO


## Daño o cambios de estadística al rival (no curas ni mejoras propias).
func apunta_al_rival() -> bool:
	return es_de_dano() or efectos.any(func(e: Dictionary) -> bool: return e.get("objetivo", "") == OBJETIVO_RIVAL)


func tiene_efecto(nombre_efecto: String) -> bool:
	return not obtener_efecto(nombre_efecto).is_empty()


## Devuelve el primer efecto con ese nombre, o un Dictionary vacío.
func obtener_efecto(nombre_efecto: String) -> Dictionary:
	for efecto: Dictionary in efectos:
		if efecto.get("efecto", "") == nombre_efecto:
			return efecto
	return {}


## Devuelve todos los efectos con ese nombre (p. ej. varias etapas).
func obtener_efectos(nombre_efecto: String) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for efecto: Dictionary in efectos:
		if efecto.get("efecto", "") == nombre_efecto:
			lista.append(efecto)
	return lista
