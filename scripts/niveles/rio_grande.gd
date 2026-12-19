extends NivelRio
## Río Grande (mundo.md 10, mapa 3; historia.md, capítulo 3, escena 4): el primer viaje montado en un dino
## acuático. El río se ensancha entre islas de juncos; hay entrenadores en las balsas y en las islas. Al fondo, en
## el Gran Lago, la isla de la pirámide: las canoas de los guardianes no dejan acercarse (hasta el 6.º líder).
## Cuanto más se avanza, más se oyen los tambores: el río desemboca en el Pantano Relámpago.

## Los de las balsas y las islas (mundo.md 10, mapa 3): [bandera, equipo, textos].
const REMERA: Array = [&"entrenador_rio_grande_remera", [[&"ictiorey", 17]], {
	"reto": "¡Agua clara! ¿Ves la pirámide? Dicen que dentro duerme algo enorme.",
	"vencido": "¡Y corriente! Remas bien. Digo… luchas bien.",
	"despues": "Nadie entra en la pirámide. Ni los guardianes saben qué hay dentro.",
	"gana": "¡Al agua, a remar!",
}]
const PESCADOR: Array = [&"entrenador_rio_grande_pescador", [[&"dunkletipus", 17], [&"manglespino", 18]], {
	"reto": ["¡Agua clara! Por fin vuelven los peces río abajo.", "¡Y tú me los espantas! ¡A luchar!"],
	"ultimo": "¡Manglespino, que no se escape!",
	"vencido": "Ni un pez y ahora ni un combate. Qué día.",
	"despues": "Los Estruendo pasaron remando hace nada. Iban hacia el pantano, tocando.",
	"gana": "¡Picaste!",
}]
const CHAMAN: Array = [&"entrenador_rio_grande_chaman", [[&"voltardilla", 18], [&"ferroboa", 18]], {
	"reto": ["El cuerno de concha suena antes de la tormenta.", "…Y la tormenta eres tú. ¡Veamos!"],
	"ultimo": "¡Ferroboa, enróscate como el rayo!",
	"vencido": "La tormenta ha pasado. Por ahora.",
	"despues": "En el pantano siempre truena. Sin los hongos, ni se ve por dónde se camina.",
	"gana": "Escucha el cuerno: anuncia tu derrota.",
}]
const REMERA_2: Array = [&"entrenador_rio_grande_remera_2", [[&"spirokraken", 19]], {
	"reto": "¡Agua clara! Mi Spirokraken se esconde en lo hondo. ¡Hasta que sale!",
	"vencido": "Lo sacaste de lo hondo. Eso no lo hace nadie.",
	"despues": "Donde el agua es oscura, es profunda. Ahí viven los dinos grandes del río.",
	"gana": "¡A lo hondo contigo!",
}]
## Los de las balsas no se mueven de ellas: solo retan a quien pasa justo delante.
const ALCANCE_BALSA: int = 1

## La pirámide del Gran Lago y las canoas de sus guardianes (se abrirá tras el 6.º líder).
const TEXTO_PIRAMIDE: String = "Una pirámide de piedra en medio del Gran Lago. Por las escaleras crece musgo."
const TEXTO_GUARDIAN: String = "Desde las canoas, un guardián grita: «¡Agua clara! A la pirámide no. Vuelve cuando seas fuerte de verdad.»"
const CASILLAS_PIRAMIDE: Array[Vector2i] = [Vector2i(9, 14), Vector2i(4, 13), Vector2i(7, 13)]
const CASILLAS_CANOAS: Array[Vector2i] = [Vector2i(12, 16), Vector2i(13, 15), Vector2i(10, 15)]

## Río abajo, los tambores (una sola vez) y el pantano.
const BANDERA_TAMBORES: StringName = &"rio_grande_tambores_oidos"
const TEXTO_TAMBORES: String = "Bum… bum-bum… Río abajo vuelven a sonar los tambores. Más fuertes que nunca."
const FILA_TAMBORES: int = 15
const TEXTO_SALIDA_SUR: String = "El río sigue hacia el Pantano Relámpago. (Próximamente)"


func _ready() -> void:
	super()
	for datos: Array in [[$Entidades/Remera, REMERA, ALCANCE_BALSA], [$Entidades/Pescador, PESCADOR, ALCANCE_BALSA],
			[$Entidades/Chaman, CHAMAN, Balance.ALCANCE_VISTA_ENTRENADOR], [$Entidades/Remera2, REMERA_2, Balance.ALCANCE_VISTA_ENTRENADOR]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
		vigilar(npc, entrenador[0], datos[2])
	for casilla: Vector2i in CASILLAS_PIRAMIDE:
		poner_examinable(casilla, TEXTO_PIRAMIDE)
	for casilla: Vector2i in CASILLAS_CANOAS:
		poner_examinable(casilla, TEXTO_GUARDIAN)
	var sur: Salida = $Salidas/SalidaSur
	sur.mensaje_bloqueada = TEXTO_SALIDA_SUR


func _al_terminar_paso(casilla: Vector2i) -> void:
	if casilla.y >= FILA_TAMBORES and not EstadoJuego.bandera(BANDERA_TAMBORES) and not jugador.bloqueado:
		EstadoJuego.poner_bandera(BANDERA_TAMBORES)
		jugador.bloqueado = true
		await Dialogo.decir(TEXTO_TAMBORES)
		jugador.bloqueado = false
	await super(casilla)
