class_name Niveles
extends RefCounted
## Fórmulas de niveles y experiencia (GDD 6.1). Las constantes están en Balance.


## Parte del máximo (el reparto de nivel 30) que tiene un dino de este nivel: 0.5 a nivel 5, 1.0 a nivel 30.
static func factor(nivel: int) -> float:
	return (clampi(nivel, Balance.NIVEL_MINIMO, Balance.NIVEL_MAXIMO) + Balance.SUMA_FACTOR_NIVEL) / Balance.DIVISOR_FACTOR_NIVEL


## Una estadística a este nivel, a partir de su valor máximo.
static func stat_en_nivel(maxima: int, nivel: int) -> int:
	return maxi(1, roundi(maxima * factor(nivel)))


## Puntos que hacen falta para pasar de `nivel` al siguiente (0 en el máximo).
static func exp_para_subir(nivel: int) -> int:
	if nivel >= Balance.NIVEL_MAXIMO:
		return 0
	return Balance.EXP_POR_NIVEL * nivel * nivel


## Experiencia por vencer a `vencido` (para el dino que luchó, el 100 %).
static func exp_por_vencer(vencido: DinoInstancia, nivel_ganador: int, de_entrenador: bool) -> int:
	var puntos: float = vencido.especie.total_stats / Balance.DIVISOR_EXP_TOTAL * vencido.nivel / Balance.DIVISOR_EXP_NIVEL
	if de_entrenador:
		puntos *= Balance.MULTIPLICADOR_EXP_ENTRENADOR
	if nivel_ganador - vencido.nivel >= Balance.DIFERENCIA_EXP_REDUCIDA:
		puntos *= Balance.MULTIPLICADOR_EXP_REDUCIDA
	return maxi(1, roundi(puntos))


## Lo que se lleva un dino del equipo que no luchó.
static func parte_equipo(puntos: int) -> int:
	return maxi(1, roundi(puntos * Balance.PARTE_EXP_EQUIPO))
