class_name TablaTipos
extends RefCounted
## Reglas de tipos de Dino-dots 2 (tipos.md, GDD 9): efectividad ×2 / ×½ / ×0, que se multiplica
## contra los dinos de dos tipos, y qué estadística usa cada tipo de ataque. Sin bonificación por mismo tipo.

## Multiplicadores distintos de ×1 (tipo del ataque → tipo del que lo recibe), copiados de tipos.md.
const TABLA: Dictionary = {
	"Normal": {"Hierro": 0.5},
	"Fuego": {"Fuego": 0.5, "Agua": 0.5, "Planta": 2.0, "Hielo": 2.0, "Dragón": 0.5, "Hierro": 2.0},
	"Agua": {"Fuego": 2.0, "Agua": 0.5, "Planta": 0.5, "Tierra": 2.0, "Dragón": 0.5},
	"Planta": {"Fuego": 0.5, "Agua": 2.0, "Planta": 0.5, "Tierra": 2.0, "Volador": 0.5, "Dragón": 0.5, "Hierro": 0.5},
	"Eléctrico": {"Agua": 2.0, "Planta": 0.5, "Eléctrico": 0.5, "Tierra": 0.0, "Volador": 2.0, "Dragón": 0.5},
	"Hielo": {"Fuego": 0.5, "Agua": 0.5, "Planta": 2.0, "Hielo": 0.5, "Tierra": 2.0, "Volador": 2.0, "Dragón": 2.0, "Hierro": 0.5},
	"Lucha": {"Hielo": 2.0, "Volador": 0.5, "Hierro": 2.0},
	"Tierra": {"Fuego": 2.0, "Planta": 0.5, "Eléctrico": 2.0, "Volador": 0.0, "Hierro": 2.0},
	"Volador": {"Planta": 2.0, "Eléctrico": 0.5, "Lucha": 2.0, "Hierro": 0.5},
	"Dragón": {"Dragón": 2.0, "Hierro": 0.5},
	"Hierro": {"Fuego": 0.5, "Agua": 0.5, "Eléctrico": 0.5, "Hielo": 2.0, "Hierro": 0.5},
}
## Estados que no puede sufrir cada tipo (tipos.md).
const INMUNE_A: Dictionary[String, String] = {"Fuego": "quemar", "Hielo": "congelar", "Hierro": "envenenar"}


## Contra un solo tipo.
static func efectividad(tipo_movimiento: String, tipo_defensor: String) -> float:
	var fila: Dictionary = TABLA.get(tipo_movimiento, {})
	return fila.get(tipo_defensor, 1.0)


## Contra un dino de uno o dos tipos: los multiplicadores se multiplican (×4, ×¼, ×0…).
static func efectividad_contra(tipo_movimiento: String, tipos_defensor: Array[String]) -> float:
	var total: float = 1.0
	for tipo: String in tipos_defensor:
		total *= efectividad(tipo_movimiento, tipo)
	return total


## El primer tipo (en el orden de tipos.md) al que le hace ×2, o "" si no hay.
static func fuerte_contra(tipo: String) -> String:
	for otro: String in Movimiento.TIPOS:
		if es_muy_eficaz(efectividad(tipo, otro)):
			return otro
	return ""


## El primer tipo (en el orden de tipos.md) que le hace ×2, o "" si no hay.
static func debil_contra(tipo: String) -> String:
	for otro: String in Movimiento.TIPOS:
		if es_muy_eficaz(efectividad(otro, tipo)):
			return otro
	return ""


static func es_muy_eficaz(multiplicador: float) -> bool:
	return multiplicador > 1.0


static func es_poco_eficaz(multiplicador: float) -> bool:
	return multiplicador < 1.0 and not no_afecta(multiplicador)


static func no_afecta(multiplicador: float) -> bool:
	return is_zero_approx(multiplicador)


## true si un dino de esos tipos no puede sufrir ese efecto de estado ("quemar", "congelar", "envenenar").
static func es_inmune(tipos_defensor: Array[String], efecto: String) -> bool:
	for tipo: String in tipos_defensor:
		if INMUNE_A.get(tipo, "") == efecto:
			return true
	return false


## Ataque efectivo (A) del atacante para un ataque de ese tipo (GDD 9.2, Diseñoataques.md), con etapas.
static func ataque_efectivo(tipo_movimiento: String, atacante: Luchador) -> float:
	match tipo_movimiento:
		Movimiento.TIPO_FUEGO:
			return atacante.stat_efectiva("atqe")
		Movimiento.TIPO_AGUA:
			return _ayudada(atacante, "atq", "vel", Balance.FACTOR_VEL_AGUA)
		Movimiento.TIPO_PLANTA:
			return _ayudada(atacante, "atq", "ps", Balance.FACTOR_PS_PLANTA)
		Movimiento.TIPO_ELECTRICO:
			return _ayudada(atacante, "atqe", "vel", Balance.FACTOR_VEL_ELECTRICO)
		Movimiento.TIPO_VOLADOR:
			return _ayudada(atacante, "atq", "vel", Balance.FACTOR_VEL_VOLADOR)
		Movimiento.TIPO_HIERRO:
			return _ayudada(atacante, "atq", "def", Balance.FACTOR_DEF_HIERRO)
		Movimiento.TIPO_LUCHA:
			return atacante.stat_efectiva("atq")
		Movimiento.TIPO_TIERRA, Movimiento.TIPO_HIELO, Movimiento.TIPO_DRAGON:
			return (atacante.stat_efectiva("atq") + atacante.stat_efectiva("atqe")) / 2.0
		_:
			return (atacante.stat_efectiva("atq") + atacante.stat_efectiva("vel")) / Balance.DIVISOR_NORMAL \
					* Balance.FACTOR_PS_NORMAL * atacante.dino.ps_max_total()


## Defensa efectiva (D) del defensor contra un ataque de ese tipo (GDD 9.2), con etapas.
static func defensa_efectiva(tipo_movimiento: String, defensor: Luchador) -> float:
	match tipo_movimiento:
		Movimiento.TIPO_FUEGO, Movimiento.TIPO_ELECTRICO:
			return defensor.stat_efectiva("defe")
		Movimiento.TIPO_TIERRA, Movimiento.TIPO_HIELO, Movimiento.TIPO_DRAGON:
			return (defensor.stat_efectiva("def") + defensor.stat_efectiva("defe")) / 2.0
		_:
			return defensor.stat_efectiva("def")


## Una estadística ayudada por otra: (principal + factor·ayuda), dividida entre (1 + factor) si
## NORMALIZAR_ATAQUES está activo.
static func _ayudada(atacante: Luchador, principal: String, ayuda: String, factor: float) -> float:
	var valor: float = atacante.stat_efectiva(principal) + factor * atacante.stat_efectiva(ayuda)
	return valor / (1.0 + factor) if Balance.NORMALIZAR_ATAQUES else valor
