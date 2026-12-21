class_name AprenderAtaque
extends RefCounted
## Aprender un ataque (aprendizaje.md): si el dino tiene un hueco, lo aprende sin más; si ya sabe 4,
## el jugador elige en PantallaAprender cuál olvida (viendo qué hace cada uno) o si no lo aprende. Se usa al subir de nivel en combate y al
## evolucionar (el primer ataque de la forma nueva). Habla con la caja de Dialogo.
## Uso:  var olvidado: int = await AprenderAtaque.ofrecer(dino, movimiento)

const OPCIONES_SI_NO: PackedStringArray = ["SÍ", "NO"]


## Devuelve el hueco donde quedó el ataque nuevo, o -1 si no lo aprendió.
static func ofrecer(dino: DinoInstancia, mov: Movimiento) -> int:
	var nombre: String = dino.nombre_mayusculas()
	var ataque: String = mov.nombre.to_upper()
	if dino.sabe(mov):
		return -1
	if dino.aprender(mov):
		Sonido.efecto(&"subir_nivel")
		await Dialogo.decir("¡%s aprendió %s!" % [nombre, ataque])
		return dino.ataques.size() - 1
	await Dialogo.decir(["%s quiere aprender %s." % [nombre, ataque],
			"Pero %s ya sabe %d ataques." % [nombre, DinoInstancia.MAX_ATAQUES]])
	var ver: bool = await Dialogo.preguntar("¿Olvidar un ataque para aprender %s?" % ataque, OPCIONES_SI_NO) == 0
	while true:
		if ver:
			# La pantalla de ataques: los 4 que sabe, el nuevo y lo que hace cada uno.
			var indice: int = await PantallaAprender.elegir(dino, mov)
			if indice >= 0:
				var olvidado: String = dino.ataques[indice].nombre.to_upper()
				dino.reemplazar_ataque(indice, mov)
				Sonido.efecto(&"subir_nivel")
				await Dialogo.decir(["A ver, a ver… ¡listo!", "%s olvidó %s." % [nombre, olvidado],
						"¡Y ahora %s sabe %s!" % [nombre, ataque]])
				return indice
		if await Dialogo.preguntar("¿Entonces no aprende %s?" % ataque, OPCIONES_SI_NO, false) == 0:
			await Dialogo.decir("%s no aprendió %s." % [nombre, ataque])
			return -1
		ver = true
	return -1
