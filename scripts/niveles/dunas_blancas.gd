extends NivelDesierto
## Dunas Blancas (mundo.md 11, mapa 1; historia.md, capítulo 4, escena 1). El pantano se seca de golpe y empieza
## la arena; el viento no para y la gente no sonríe. Dos nómadas y el Cazador de las dunas retan al verte pasar.
## La Mujer sin dino perdió a su Phorusrhacos a manos de los Buitres. A mitad del camino espera el rival
## (4.ª batalla, mundo.md 6.3): al pisar el camino a su altura, sube hasta el jugador, lucha y se va al sur.
## Al sur, Oasis Hueso.

const NOMADA: Array = [&"entrenador_dunas_nomada", [[&"phorusrhacos", 20], [&"phorusrhacos", 21]], {
	"reto": ["¿Qué miras? Aquí no regalamos nada.", "Ni el paso."],
	"vencido": "Hm. Corren bien tus dinos.",
	"despues": "El viento borra las huellas. Las tuyas también, forastero.",
	"gana": "Lo dicho: aquí no se regala nada.",
}]
const NOMADA_2: Array = [&"entrenador_dunas_nomada_2", [[&"carnivex", 21]], {
	"reto": ["Uno solo. Con uno me basta."],
	"vencido": "…Me bastaba. Hasta hoy.",
	"despues": "Los Buitres pasan de noche. Duerme con un ojo abierto.",
	"gana": "Te lo dije: uno basta.",
}]
const CAZADOR: Array = [&"entrenador_dunas_cazador", [[&"minmetal", 21], [&"hieratorei", 22]], {
	"reto": ["Llevo tres días siguiendo a un Hieratorei. Y tú me espantas la presa.",
		"Ahora me pagas el día."],
	"vencido": "Hm. Buen tiro. Mejor que el mío.",
	"despues": "Los huesos de las dunas son de dinos que se perdieron. No te pierdas.",
	"gana": "La arena no perdona. Yo tampoco.",
}]
const TEXTOS_MUJER: PackedStringArray = [
	"Me quitaron a mi Phorusrhacos. Los Buitres. Y nadie hizo nada.",
	"Aquí la correa. Vacía. Todavía huele a él.",
]
## Lo que se mira en el mapa.
const EXAMINABLES: Dictionary[Vector2i, String] = {
	Vector2i(8, 9): "Una carpa de cuero cosida con tendones. Dentro solo hay sombra… y arena.",
	Vector2i(11, 8): "Un trapo atado a un palo. Marca el campamento para que el viento no lo esconda.",
	Vector2i(10, 10): "Una fogata apagada. Las cenizas están frías: aquí nadie quiere que lo vean de noche.",
	Vector2i(11, 10): "Una fogata apagada. Las cenizas están frías: aquí nadie quiere que lo vean de noche.",
	Vector2i(16, 7): "Un cactus redondo. Mejor mirarlo de lejos.",
	Vector2i(17, 7): "Un cactus redondo. Mejor mirarlo de lejos.",
	Vector2i(19, 6): "El esqueleto de un dino grande, medio enterrado. La arena le pule los huesos.",
	Vector2i(20, 6): "El esqueleto de un dino grande, medio enterrado. La arena le pule los huesos.",
	Vector2i(6, 16): "Un cráneo enorme mira hacia el norte. Como si aún esperara algo.",
	Vector2i(7, 16): "Un cráneo enorme mira hacia el norte. Como si aún esperara algo.",
}

## El rival (4.ª batalla, mundo.md 6.3): 4 dinos, as 23. Sus dos de antes ya evolucionaron, atrapó un
## Phorusrhacos en las dunas y su inicial es el as.
const BANDERA_RIVAL: StringName = &"rival_dunas_hecho"
const NIVEL_AS_RIVAL: int = 23
const OTROS_RIVAL: Dictionary[StringName, Array] = {
	&"t_rey": [[&"tundruthus", 21], [&"xiphaudax", 21], [&"phorusrhacos", 22]],
	&"mozza": [[&"fulgopetauro", 21], [&"diploquake", 21], [&"phorusrhacos", 22]],
	&"trice": [[&"glacitaurus", 21], [&"quetzalodon", 21], [&"phorusrhacos", 22]],
}
## Las casillas del camino donde el rival ve al jugador: la curva de la mitad del mapa.
const CAMINO_RIVAL: Array[Vector2i] = [
	Vector2i(14, 11), Vector2i(15, 11), Vector2i(16, 11), Vector2i(17, 11), Vector2i(18, 11),
]
const TEXTOS_RETO_RIVAL: Array[String] = [
	"¡Ey, ey, ey! Aquí te roban hasta la sombra. ¡A mí casi me quitan un dino!",
	"Pero a ti no te escapas: ¡combate!",
]
const TEXTO_RIVAL_PIERDE: String = "¡Arena en los ojos! ¡Así no se vale!"
const TEXTO_RIVAL_GANA: String = "¡Ja! Ni el viento me para."
## La historia de Sekita, segunda parte: quién lo detuvo.
const TEXTOS_RIVAL_ADIOS: Array[String] = [
	"Sabes, seguí explorando y descubrí aún más.",
	"Resulta que al loco que casi destruye el mundo lo detuvo un dino: ¡ARCTODUS!",
	"En esa época era algo rarísimo… lo consideraban legendario.",
	"¡Qué loco! ¿No? Yo he visto varios por ahí.",
	"Bueeeeeno. Ten cuidado con los Buitres. Van en serio.",
	"Yo me escondí tres horas detrás de un cactus. El cactus ganó.",
]
## Por dónde se va: por el camino hacia el sur, fuera del mapa.
const COLUMNA_SALIDA_RIVAL: int = 22
const FILA_FUERA: int = 20

@onready var rival: Npc = $Entidades/Rival


func _ready() -> void:
	super()
	preparar_entrenador($Entidades/Nomada, NOMADA)
	preparar_entrenador($Entidades/Nomada2, NOMADA_2)
	preparar_entrenador($Entidades/Cazador, CAZADOR)
	var mujer: Npc = $Entidades/MujerSinDino
	mujer.textos = TEXTOS_MUJER
	for casilla: Vector2i in EXAMINABLES:
		poner_examinable(casilla, EXAMINABLES[casilla])
	if EstadoJuego.bandera(BANDERA_RIVAL):
		rival.queue_free()
	else:
		_vestir_rival()


# ------------------------------------------------------------------ EL RIVAL, A MITAD DE LAS DUNAS

## El rival es el personaje que el jugador no escogió.
func _vestir_rival() -> void:
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.sprite.texture = rival.textura
	rival.nombre = EstadoJuego.nombre_contraparte()
	rival.accion = func(_j: Node) -> void: await encuentro_rival()


func _al_terminar_paso(casilla: Vector2i) -> void:
	if _rival_esperando() and casilla in CAMINO_RIVAL and not jugador.bloqueado:
		await encuentro_rival()
		return
	await super(casilla)


func _rival_esperando() -> bool:
	return is_instance_valid(rival) and not EstadoJuego.bandera(BANDERA_RIVAL)


## Su equipo: los tres de OTROS_RIVAL según el inicial del jugador y su inicial, ya evolucionado, de as.
func equipo_rival() -> Array:
	var propio: StringName = EstadoJuego.inicial_del_jugador()
	var inicial: StringName = EstadoJuego.inicial_del_rival()
	var evolucion: StringName = Catalogo.obtener_especie(inicial).evoluciona_a
	var equipo: Array = (OTROS_RIVAL.get(propio, OTROS_RIVAL[&"t_rey"]) as Array).duplicate(true)
	equipo.append([evolucion if evolucion != &"" else inicial, NIVEL_AS_RIVAL])
	return equipo


## Escena 1: el "!", sube por la arena hasta el jugador, reta, luchan y, gane o pierda, se va hacia el sur.
func encuentro_rival() -> void:
	if not _rival_esperando():
		return
	jugador.bloqueado = true
	await rival.mostrar_emote(&"!", 0.7)
	await rival.seguir_ruta(_ruta_hasta_jugador(), true)
	rival.mirar(Vector2i.UP)
	jugador.colocar(jugador.casilla, Vector2i.DOWN)
	await rival.decir(TEXTOS_RETO_RIVAL)
	await _combate_rival()
	await rival.decir(TEXTOS_RIVAL_ADIOS)
	EstadoJuego.poner_bandera(BANDERA_RIVAL)
	await rival.seguir_ruta(_ruta_salida(), true)
	rival.queue_free()
	jugador.bloqueado = false


## Combate de la historia: si el jugador pierde no vuelve a curarse (el rival se va igual); el equipo se cura.
func _combate_rival() -> void:
	var equipo: Array = equipo_rival()
	var rivales: Array[DinoInstancia] = []
	for par: Array in equipo:
		rivales.append(EstadoJuego.crear_dino(par[0], par[1]))
	var opciones: Dictionary = {
		"modo_ia": IaRival.MODO_ENTRENADOR,
		"nombre_entrenador": rival.nombre,
		"quien": rival.nombre,
		"escenario": _escenario_combate(),
		"monedas_derrota": 0,
		"premios_victoria": [TEXTO_RIVAL_PIERDE,
			{"monedas": Balance.monedas_por_equipo(equipo.map(func(par: Array) -> int: return par[1]))}],
		"textos_derrota": [TEXTO_RIVAL_GANA],
	}
	var retrato: Texture2D = retrato_de(rival)
	if retrato != null:
		opciones["retrato_entrenador"] = retrato
	var pantalla: PantallaCombate = ESCENA_COMBATE.instantiate()
	add_child(pantalla)
	var resultado: int = await pantalla.combatir(EstadoJuego.equipo, rivales, opciones)
	pantalla.queue_free()
	resultados_entrenadores.append(resultado)
	if resultado != MotorCombate.Resultado.VICTORIA:
		EstadoJuego.curar_equipo()


## Sube por la arena hasta la casilla de debajo del jugador.
func _ruta_hasta_jugador() -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var c: Vector2i = rival.casilla
	while c.y > jugador.casilla.y + 1:
		c += Vector2i.UP
		pasos.append(Vector2i.UP)
	while c.x != jugador.casilla.x:
		var lado: Vector2i = Vector2i(signi(jugador.casilla.x - c.x), 0)
		c += lado
		pasos.append(lado)
	return pasos


## Hacia la columna del camino del sur y por ella abajo, fuera del mapa.
func _ruta_salida() -> Array[Vector2i]:
	var pasos: Array[Vector2i] = []
	var c: Vector2i = rival.casilla
	while c.x != COLUMNA_SALIDA_RIVAL:
		var lado: Vector2i = Vector2i(signi(COLUMNA_SALIDA_RIVAL - c.x), 0)
		c += lado
		pasos.append(lado)
	while c.y < FILA_FUERA:
		c += Vector2i.DOWN
		pasos.append(Vector2i.DOWN)
	return pasos
