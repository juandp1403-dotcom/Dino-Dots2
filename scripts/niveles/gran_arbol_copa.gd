extends NivelBosque
## La copa del Gran Árbol (historia.md, escena 3; mundo.md 9): plataformas de tablones entre las ramas. Olmo,
## líder 2 (Planta), dormita en su hamaca. Mientras haya pelea en los huertos no lucha; vencida Bellota, sus 2
## guerreros vigilan y, vencidos ellos, Olmo lucha como líder y da la Hoja de roble.

## Guerreros de la tribu del Bosque: [bandera, equipo, textos].
const GUERRERO: Array = [&"entrenador_bosque_guerrero", [[&"parasiphon", 11]], {
	"reto": "Para llegar a Olmo, primero yo. Sin prisa.",
	"vencido": "Bien. Muy bien. Ahora, a descansar.",
	"despues": "Olmo te espera. Bueno, eso cree él.",
	"gana": "Respira. Vuelve luego.",
}]
const GUERRERA: Array = [&"entrenador_bosque_guerrera", [[&"saberbeast", 10], [&"parasiphon", 11]], {
	"reto": "¿Despertar a Olmo? Eso cuesta un combate.",
	"ultimo": "¡Parasiphon, sopla fuerte!",
	"vencido": "Pasa. Pero no le hagas cosquillas.",
	"despues": "Olmo lleva tres días en la hamaca. Es su récord.",
	"gana": "Las hojas caen despacio. Tú también.",
}]
const TEXTO_GUERREROS_SIESTA: String = "Olmo duerme la siesta. Hay pelea en los huertos… luego, tranqui."
## Olmo, líder 2 (mundo.md 4.1): Parasiphon 10, Estegostrius 11 y su as, Brontopress 12.
const OLMO: Array = [&"lider_olmo_vencido", [[&"parasiphon", 10], [&"estegostrius", 11], [&"brontopress", 12]], {
	"reto": "Venga. Pero sin prisas, ¿eh?",
	"vencido": "Así se hace: sin prisa, pero sin parar.",
	"despues": "Sin prisa, pero sin parar. Eso ya lo sabes.",
	"gana": "Tranqui. La próxima vez, respira antes.",
}]
const NOMBRE_OLMO: String = "Olmo"
const BANDERA_TROFEO: StringName = &"trofeo_hoja_roble"
const TEXTO_OLMO_HUERTOS: String = "Mmm… hay pelea en los huertos. Luego luchamos, tranqui."
const TEXTO_OLMO_GUERREROS: String = "Mmm… primero mis guerreros. No hay prisa."
const TEXTO_OLMO_LLEGAS: String = "¿Calmaste a Bellota? Eso no lo consigue nadie."
const TEXTO_OLMO_SEMILLA: String = "Los de arriba y los de abajo… siempre igual. La Semilla no es de nadie. Es del bosque."
## La piedrita roja del premio: una pista de los cristales de Sekita (historia.md, capítulo 5, escena 7).
const TEXTO_OLMO_PIEDRA: String = "Lleva una piedra roja en el tallo. Como la Semilla, no es tuya ni mía. Solo la llevas un rato."
const TEXTO_RECIBE_TROFEO: String = "¡Recibiste la HOJA DE ROBLE, el trofeo de la tribu!"
## Cada cuánto da una cabezada Olmo mientras nadie le habla.
const SEGUNDOS_CABEZADA: Vector2 = Vector2(2.5, 4.5)

@onready var olmo: Npc = $Entidades/Olmo
@onready var guerrero: Npc = $Entidades/Guerrero
@onready var guerrera: Npc = $Entidades/Guerrera

var _dormitando: bool = true


func _ready() -> void:
	super()
	for datos: Array in [[guerrero, GUERRERO], [guerrera, GUERRERA]]:
		var npc: Npc = datos[0]
		var entrenador: Array = datos[1]
		npc.accion = func(_j: Node) -> void:
			if not bellota_vencida() and not EstadoJuego.bandera(entrenador[0]):
				await npc.decir(TEXTO_GUERREROS_SIESTA)
				return
			await luchar_entrenador(npc, entrenador[0], entrenador[1], entrenador[2])
		if bellota_vencida():
			vigilar(npc, entrenador[0])
	olmo.accion = _hablar_olmo
	if not olmo_vencido():
		_cabezadas()


## En lo alto del Gran Árbol se lucha sobre el fondo de Olmo.
func _escenario_combate() -> String:
	return "olmo"


func bellota_vencida() -> bool:
	return EstadoJuego.bandera(&"banda_bellota_vencida")


func guerreros_vencidos() -> bool:
	return EstadoJuego.bandera(GUERRERO[0]) and EstadoJuego.bandera(GUERRERA[0])


func olmo_vencido() -> bool:
	return EstadoJuego.bandera(OLMO[0])


func _hablar_olmo(_j: Node) -> void:
	if await revancha_lider(olmo, OLMO):
		return
	_dormitando = false
	if olmo_vencido():
		if not EstadoJuego.bandera(BANDERA_TROFEO):
			await dar_trofeo()   # ganó, pero la entrega se cortó
		else:
			await olmo.decir(OLMO[2]["despues"])
		return
	if not bellota_vencida():
		await olmo.decir(TEXTO_OLMO_HUERTOS)
		_dormitando = true
		return
	if not guerreros_vencidos():
		await olmo.decir(TEXTO_OLMO_GUERREROS)
		_dormitando = true
		return
	await olmo.decir(TEXTO_OLMO_LLEGAS)
	olmo.set_meta(&"ya_te_vio", true)   # ya está despierto: sin "!"
	if await luchar_entrenador(olmo, OLMO[0], OLMO[1], OLMO[2], Balance.MONEDAS_LIDER, IaRival.MODO_LIDER):
		EstadoJuego.ultimo_rival = NOMBRE_OLMO
		await dar_trofeo()
	else:
		_dormitando = true


func dar_trofeo() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await olmo.decir(TEXTO_OLMO_SEMILLA)
	EstadoJuego.agregar_objeto(Objetos.HOJA_ROBLE)
	EstadoJuego.poner_bandera(BANDERA_TROFEO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_RECIBE_TROFEO)
	await olmo.decir(TEXTO_OLMO_PIEDRA)
	jugador.bloqueado = false


## Olmo dormita: cada pocos segundos se le ven los puntos suspensivos y cabecea un poco.
func _cabezadas() -> void:
	while is_instance_valid(olmo) and not olmo_vencido():
		await get_tree().create_timer(randf_range(SEGUNDOS_CABEZADA.x, SEGUNDOS_CABEZADA.y)).timeout
		if not is_instance_valid(olmo):
			return
		if _dormitando and not Dialogo.activo and not jugador.bloqueado:
			var tween: Tween = olmo.sprite.create_tween()
			tween.tween_property(olmo.sprite, "position:y", 1.0, 0.5).set_trans(Tween.TRANS_SINE)
			tween.tween_property(olmo.sprite, "position:y", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
			await olmo.mostrar_emote(&"...", 1.2)
