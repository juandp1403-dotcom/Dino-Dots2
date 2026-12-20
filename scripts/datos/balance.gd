class_name Balance
extends RefCounted
## Todas las constantes de balance del juego en un solo lugar (GDD 8, 9, 10 y 11).

# --- Generación de estadísticas (GDD 8.1) ---
const PESO_POR_CATEGORIA: Dictionary[String, float] = {"alta": 1.25, "normal": 1.00, "baja": 0.75}
const AZAR_PESO_MIN: float = 0.60
const AZAR_PESO_MAX: float = 1.40
const STAT_MINIMA: int = 20
const MAX_INTENTOS_GENERACION: int = 1000
## PS máximos en combate = PS (estadística) + BONO_PS.
const BONO_PS: int = 30

# --- Daño (GDD 9.2 y 10.3) ---
const FACTOR_DANO: float = 0.4
const AZAR_DANO_MIN: float = 0.85
const AZAR_DANO_MAX: float = 1.00
const DANO_MINIMO: int = 1
## Golpe crítico (diseño, "Ataque crítico"): 7.8 % por golpe que hace daño.
const PROB_CRITICO: float = 0.078
const MULTIPLICADOR_CRITICO: float = 1.5
## Un dino con los PS al máximo no puede caer de un solo golpe: se queda con 1 PS.
const PROTECCION_GOLPE_UNICO: bool = true
## Agua: (Atq + 0.25·Vel) / 1.25 y Planta: (Atq + 0.5·PS) / 1.5 si es true.
const NORMALIZAR_ATAQUES: bool = true
const FACTOR_VEL_AGUA: float = 0.25
const FACTOR_PS_PLANTA: float = 0.5
## Dino-dots 2 (Diseñoataques.md): Eléctrico = (AtqE + 0.25·Vel), Volador = (Atq + 0.5·Vel), Hierro = (Atq + 0.5·Def).
const FACTOR_VEL_ELECTRICO: float = 0.25
const FACTOR_VEL_VOLADOR: float = 0.5
const FACTOR_DEF_HIERRO: float = 0.5
## Normal: (Atq + Vel) / 4 × (0.02 × PS máximos).
const DIVISOR_NORMAL: float = 4.0
const FACTOR_PS_NORMAL: float = 0.02
## Lo más que quita un ataque Normal, aun con crítico o estadísticas subidas: parte de los PS máximos del rival.
const TOPE_NORMAL: float = 0.4

# --- Etapas (GDD 10.4) ---
const ETAPA_MIN: int = -6
const ETAPA_MAX: int = 6
## La IA del líder no repite un movimiento de estado si ya tiene esta etapa.
const ETAPA_TOPE_IA: int = 2

# --- Estados (GDD 10.5) ---
const QUEMADURA_TURNOS: int = 3
const QUEMADURA_DANO: int = 3
# Estados de Dino-dots 2 (Diseñoataques.md). Un dino solo tiene uno a la vez.
## Parálisis: pierde estos puntos de Velocidad (nunca baja de 1) y esta probabilidad (%) de no moverse.
const PARALISIS_VELOCIDAD: int = 10
const PARALISIS_PROB: int = 45
## Congelado: acciones que pierde antes de descongelarse.
const CONGELADO_TURNOS: int = 3
## Envenenado: 2 PS los turnos 1–2, 4 los 3–4… hasta 12 (crece cada dos turnos).
const VENENO_DANO_MIN: int = 2
const VENENO_DANO_MAX: int = 12
const FORCEJEO_FRACCION: float = 0.25

# --- IA (GDD 10.7) ---
const IA_SUAVE_PROB_MAS_DEBIL: float = 0.60
const IA_LIDER_PROB_MEJOR: float = 0.70
const IA_ENTRENADOR_PROB_MEJOR: float = 0.50

# --- Economía (GDD 11) ---
const MONEDAS_INICIALES: int = 150
const MONEDAS_VICTORIA: int = 25
const MONEDAS_DERROTA: int = 15
## Vencer a un líder (Steller, Rosendo o Kelvin) da 100 en lugar de 25.
const MONEDAS_LIDER: int = 100
## Dino-dots 2: vencer a un dino salvaje da monedas (el autor, 2026-12-12), para no quedarse sin redes.
const MONEDAS_SALVAJE: int = 15
## Casillas que ve un entrenador delante de él: si el jugador pasa por ahí, viene a retarlo (como en Pokémon).
const ALCANCE_VISTA_ENTRENADOR: int = 4
## Dino-dots 2 (objetos.md, Cuánto dinero hay): los entrenadores pagan según el nivel de su as, así
## que el premio crece a la par que los precios de la tienda de Harry.
const MONEDAS_POR_NIVEL_ENTRENADOR: int = 10
const MONEDAS_POR_NIVEL_JEFE: int = 20
const MONEDAS_POR_NIVEL_LIDER: int = 40
const PRECIO_POCION: int = 50
const PRECIO_MEGAPOCION: int = 900
const PRECIO_SUPERPOCION: int = 150
const PRECIO_HIERBA: int = 75
## Raíz vigorosa (objetos.md): Harry la vende desde el 5.º líder.
const PRECIO_RAIZ_VIGOROSA: int = 300
## Curas de estado y Ámbar (objetos.md).
const PRECIO_HOJA_CALMANTE: int = 60
const PRECIO_UNGUENTO: int = 60
const PRECIO_ANTIDOTO: int = 80
const PRECIO_AMBAR: int = 500
## Redes (objetos.md, Redes).
const PRECIO_RED: int = 40
const PRECIO_RED_CUERO: int = 120
const PRECIO_RED_HUESO: int = 300
const PRECIO_RED_METALICA: int = 3000
## En el postgame Harry vende la Red de hierro (que ya no falla) más barata.
const PRECIO_RED_METALICA_POSTGAME: int = 1500
## Redes que regala el tipo raro en el Campamento del Deshielo (mundo.md 8).
const REDES_DE_REGALO: int = 5

# --- Captura y salvajes (objetos.md, Redes; mundo.md 3) ---
## atrapar = dificultad de la especie × red × vida × estado (máximo 1).
const DIFICULTAD_BASE: float = 0.60        # formas base de 280–330
const DIFICULTAD_BASE_FUERTE: float = 0.45 # formas base de 360–400
const DIFICULTAD_EVOLUCION: float = 0.25   # evoluciones (460–540)
const DIFICULTAD_MUY_RARO: float = 0.12    # Elasmodraco
const DIFICULTAD_LEGENDARIO: float = 0.05
const TOTAL_BASE_FUERTE: int = 350
const TOTAL_EVOLUCION: int = 460
const ESPECIES_MUY_RARAS: Array[StringName] = [&"elasmodraco"]
const CAPTURA_PARALIZADO_CONGELADO: float = 1.5
const CAPTURA_QUEMADO_ENVENENADO: float = 1.2
## Por cada paso en hierba alta, % de que salga un dino salvaje.
const PROB_ENCUENTRO: int = 10
const POCIONES_INICIALES: int = 5
const CURA_POCION: int = 20
const CURA_SUPERPOCION: int = 40
## La Megapoción siempre llena la vida (objetos.md): cura más de lo que tiene cualquier dino.
const CURA_MEGAPOCION: int = 9999

# --- Niveles y experiencia (Dino-dots 2, GDD 6.1) ---
const NIVEL_MINIMO: int = 5
const NIVEL_MAXIMO: int = 30
## factor(nivel) = (nivel + SUMA_FACTOR_NIVEL) / DIVISOR_FACTOR_NIVEL: 50 % a nivel 5 y 100 % a nivel 30.
const SUMA_FACTOR_NIVEL: float = 20.0
const DIVISOR_FACTOR_NIVEL: float = 50.0
## Para pasar del nivel n al siguiente hacen falta EXP_POR_NIVEL × n² puntos.
const EXP_POR_NIVEL: int = 3
## Al vencer a un dino: total de su especie / DIVISOR_EXP_TOTAL × su nivel / DIVISOR_EXP_NIVEL.
const DIVISOR_EXP_TOTAL: float = 10.0
const DIVISOR_EXP_NIVEL: float = 5.0
## ×1.5 si es de un entrenador o de un líder (no de un salvaje).
const MULTIPLICADOR_EXP_ENTRENADOR: float = 1.5
## ×0.5 si el ganador le saca DIFERENCIA_EXP_REDUCIDA niveles o más.
const DIFERENCIA_EXP_REDUCIDA: int = 5
const MULTIPLICADOR_EXP_REDUCIDA: float = 0.5
## Reparto: el dino que luchó se lleva el 100 % y los demás que no estén debilitados, el 50 %.
const PARTE_EXP_EQUIPO: float = 0.5

# --- Equipo (GDD 8.5) ---
const MAX_EQUIPO: int = 6
## El corral de Rufina (el autor, 2026-12-12): 5 corrales, uno por región, de 15 espacios cada uno.
const CORRALES: int = 5
const ESPACIOS_POR_CORRAL: int = 15
const ESPACIOS_CORRAL: int = CORRALES * ESPACIOS_POR_CORRAL


## Lo que paga un rival de Dino-dots 2 al perder: `por_nivel` × el nivel de su as (su dino más alto).
static func monedas_por_equipo(niveles: Array, por_nivel: int = MONEDAS_POR_NIVEL_ENTRENADOR) -> int:
	var as_nivel: int = NIVEL_MINIMO
	for nivel: Variant in niveles:
		as_nivel = maxi(as_nivel, int(nivel))
	return por_nivel * as_nivel
