extends NivelEspejismo
## Cima de las gemas (mundo.md 13, mapa 3; historia.md, capítulo 6, escenas 3-4): la cima abierta sobre Pueblo
## Espejismo, llena de piedras preciosas, con la piedra grande que parece un rubí en el centro. Se llega desde abajo,
## por la boca de la cueva del Camino alto. Al acercarse a la piedra, los ocho premios de los líderes salen de la
## mochila, flotan en fila y lanzan un hilo de luz a la piedra: se forma el espejismo de Sekita y reta al combate
## final. Si el jugador pierde, los premios vuelven a la mochila y Sekita espera; si gana, Sekita se desvanece y el
## jugador deja los ocho premios al pie de la piedra («soltar»). Su salida de la piedra, su risa y su despedida se
## ven en cinemática a pantalla completa (CinematicaSekita).

const BANDERA_LLEGADA: StringName = &"cima_gemas_alcanzada"
const BANDERA_VISTO: StringName = &"espejismo_de_sekita_visto"
const BANDERA_PERDIO: StringName = &"sekita_te_vencio"
const BANDERA_SEKITA: StringName = &"sekita_vencido"

## Los ocho premios de los líderes, en el orden en que se ganaron.
const PREMIOS: Array[StringName] = [Objetos.COLMILLO_HIELO, Objetos.HOJA_ROBLE, Objetos.PLUMA_VIENTO,
	Objetos.ESCAMA_RIO, Objetos.RAYO_AMBAR, Objetos.SOL_ARENA, Objetos.MARTILLO_OBSIDIANA, Objetos.BRASA_ETERNA]
const RUTA_ICONO: String = "res://assets/sprites/ui/objetos/%s.png"
## El centro de la piedra roja (píxeles del mapa) y la fila donde quedan los premios a sus pies.
const CENTRO_RUBI: Vector2 = Vector2(240, 106)
const PIE_RUBI: Vector2 = Vector2(240, 152)
## Desde dónde se mira la piedra (abajo, en la plaza) y las casillas del pedestal.
const CASILLA_ANTE_RUBI: Vector2i = Vector2i(14, 10)
const CASILLAS_RUBI: Array[Vector2i] = [Vector2i(14, 9), Vector2i(15, 9)]
const COLORES_PREMIOS: Array[Color] = [
	Color(0.6, 0.85, 1.0), Color(0.45, 1.0, 0.5), Color(0.85, 0.95, 1.0), Color(0.35, 0.62, 1.0),
	Color(1.0, 0.85, 0.3), Color(1.0, 0.7, 0.3), Color(0.6, 0.5, 0.8), Color(1.0, 0.35, 0.2),
]
## Transparente y temblorosa, como el aire sobre la lava.
const ALFA_ESPEJISMO: float = 0.55

const TEXTOS_REFLEJO: Array[String] = [
	"(La piedra roja es lisa como el agua. En ella ves tu reflejo… y el de tus dinos.)",
	"(Algo vibra en la mochila. Los premios de los líderes salen solos y flotan sobre tu cabeza.)",
]
const TEXTO_HILOS: String = "(La gema de cada premio lanza un hilo de luz a la piedra. Detrás de tu reflejo aparece otra figura.)"
const TEXTOS_LLEGADA: Array[String] = [
	"Vaya, vaya, vaya…",
	"Miles de años esperando… y llega {un pelaíto|una pelaíta} con un dino. Qué poético.",
	"Y además me traes las llaves. Qué amable.",
]
const TEXTOS_PASADO: Array[String] = [
	"Hace mucho, en la cima de otro volcán, alguien como tú me plantó cara.",
	"Perdió. Le quité su bestia… y con ella, el mundo.",
	"¿Sabes qué se siente al tenerlo todo? Yo tampoco. Siempre faltaba algo más.",
	"Lava, ceniza, invierno. Todo lo que ves nació de aquel día.",
	"Mis dinos me ayudaron a guardar un poco de mí en estas piedras. Para ver qué crecía sobre las ruinas.",
	"Y para una última batalla.",
	"Veamos si este mundo nuevo sabe pelear mejor que el viejo.",
]
const TEXTOS_OTRA_VEZ: Array[String] = [
	"¿Otra vez aquí? Bien.",
	"Veamos si esta vez aprendiste algo.",
]
const TEXTOS_ULTIMO: Array[String] = [
	"Las dos bestias, otra vez… como aquel día. Tú no lo recuerdas. Yo sí.",
	"¡Vamos, viejo Mamuthus!",
]
const TEXTOS_PIERDES: Array[String] = [
	"Este mundo ha avanzado, pero todos siguen siendo mochos.",
	"Jajajajaja. Podría reinar si quisiera… si tan solo tuviera un cuerpo.",
	"Aunque… tal vez pueda volver a este mundo. Con el caos.",
	"Baja, cura a tus dinos y vuelve. Hasta vencerme.",
]
const TEXTO_PREMIOS_VUELVEN: String = "(Los premios caen y vuelven solos a la mochila, todavía brillando.)"
const TEXTOS_GANAS: Array[String] = [
	"Vaya…",
	"Pasa el tiempo y se pierde la práctica, jaja.",
	"Wow, parece que fue ayer cuando…",
	"…cuando liberé el caos en esta tierra.",
	"Parece que del caos nace el orden…",
	"Curioso, la verdad…",
	"Aún eres joven. Aprovecha tu vida.",
	"Y no persigas un sueño que te mata…",
	"Adiós, y suerte en este nuevo mundo.",
]
const TEXTOS_SE_DESVANECE: Array[String] = [
	"(La energía de Sekita se desvanece. Las gemas de la cima dejan de temblar y brillan tranquilas.)",
	"(Los premios bajan despacio a tus manos. Sus piedras ya no vibran: ahora son transparentes, como el agua.)",
]
const TEXTOS_SOLTAR: Array[String] = [
	"(Dejas los ocho premios al pie de la piedra roja, en fila.)",
	"(La piedra refleja la fila de premios y, junto a ellos, a ti y a tus dinos. Libres.)",
]
const TEXTO_PREMIOS_AL_PIE: String = "Los ocho premios, en fila al pie de la piedra. Sus gemas son transparentes, como el agua."
const TEXTO_RUBI_TRANQUILO: String = "La piedra roja ya no tiembla. Solo refleja el cielo."

## El equipo de Sekita (mundo.md 13.2), todos a nivel 30 y en su última evolución: abre el inicial fuerte contra el
## del jugador; las dos bestias de Dino-dots 1 van al final.
const NIVEL_SEKITA: int = 30
const INICIAL_FUERTE: Dictionary[StringName, StringName] = {&"t_rey": &"deprax", &"mozza": &"styleaf", &"trice": &"t_doom"}
const RESTO_SEKITA: Array[StringName] = [&"pyrobeast", &"gigactopus", &"lambeaurorus", &"meganflow", &"tundruthus"]

@onready var sekita: Npc = $Entidades/Sekita

var _capa_gemas: Node2D
var _premios: Array[Sprite2D] = []
var _hilos: Array[Line2D] = []
var _temblor: Tween


func _ready() -> void:
	super()
	EstadoJuego.poner_bandera(BANDERA_LLEGADA)
	var humo_tova: HumoTova = HumoTova.new()
	humo_tova.configurar($Fondo as Sprite2D)
	_sobre_el_fondo(humo_tova)
	_capa_gemas = Node2D.new()
	_capa_gemas.name = "Gemas"
	_sobre_el_fondo(_capa_gemas)
	poner_gemas(GEMAS, _capa_gemas)
	_capa_gemas.modulate.a = 0.6
	sekita.visible = false
	sekita.accion = func(_j: Node) -> void: await hablar_rubi()
	for casilla: Vector2i in CASILLAS_RUBI:
		var rubi: Interactuable = _interactuable_en(casilla, "Rubi_%d_%d" % [casilla.x, casilla.y])
		rubi.accion = func(_j: Node) -> void: await hablar_rubi()
	if EstadoJuego.bandera(BANDERA_SEKITA):
		_poner_premios_al_pie()
	elif EstadoJuego.bandera(BANDERA_PERDIO):
		# Ganó la última vez: sigue esperando junto a la piedra, donde estaba. Hablarle es volver a retarlo.
		_aparecer_sekita()


## Las gemas de la cima (píxeles del mapa de 480×320) y su color.
const GEMAS: Array[Array] = [
	[Vector2(131, 56), ROJO], [Vector2(194, 60), AZUL], [Vector2(296, 60), MORADO], [Vector2(382, 85), VERDE],
	[Vector2(104, 75), VERDE], [Vector2(40, 106), ROJO], [Vector2(28, 140), MORADO], [Vector2(331, 112), MORADO],
	[Vector2(410, 105), ROJO], [Vector2(448, 135), MORADO], [Vector2(352, 178), MORADO], [Vector2(375, 190), VERDE],
	[Vector2(400, 238), MORADO], [Vector2(437, 243), ROJO], [Vector2(440, 285), AZUL], [Vector2(305, 282), ROJO],
	[Vector2(186, 282), MORADO], [Vector2(43, 285), ROJO], [Vector2(240, 106), BLANCO],
]


## Mirar la piedra: el espejismo (la primera vez, con toda la escena) y el combate; ya vencido, la piedra tranquila.
func hablar_rubi() -> void:
	if EstadoJuego.bandera(BANDERA_SEKITA):
		await Dialogo.decir(TEXTO_PREMIOS_AL_PIE if not _premios.is_empty() else TEXTO_RUBI_TRANQUILO)
		return
	jugador.bloqueado = true
	await escena_espejismo()
	var resultado: int = await _combate_sekita()
	if resultado == MotorCombate.Resultado.VICTORIA:
		await _al_ganar()
		await PantallaFinal.empezar(PantallaFinal.GANAR)
		return
	await _al_perder()
	if not EstadoJuego.bandera(PantallaFinal.BANDERA_FINAL):
		await PantallaFinal.empezar(PantallaFinal.PERDER)
		return
	jugador.bloqueado = false


## Los premios salen de la mochila, lanzan sus hilos de luz a la piedra y se forma el espejismo de Sekita.
func escena_espejismo() -> void:
	var primera: bool = not EstadoJuego.bandera(BANDERA_VISTO)
	jugador.colocar(jugador.casilla, Vector2i.UP)
	var aviva: Tween = create_tween()
	aviva.tween_property(_capa_gemas, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_SINE)
	if primera:
		await Dialogo.decir(TEXTOS_REFLEJO)
	await _sacar_premios()
	if primera:
		await Dialogo.decir(TEXTO_HILOS)
	await _tender_hilos()
	if sekita.visible:
		await _aparecer_sekita()
	else:
		# La cinemática: Sekita sale de la piedra; al cerrarla ya está en el mapa, frente a ella.
		var cine: CinematicaSekita = CinematicaSekita.abrir(self)
		var iconos: Array[Texture2D] = []
		for id: StringName in PREMIOS:
			iconos.append(TexturaHD.cargar(RUTA_ICONO % id))
		await cine.emerger(iconos, COLORES_PREMIOS)
		await _aparecer_sekita(0.0)
		await cine.cerrar()
	if primera:
		await sekita.decir(TEXTOS_LLEGADA)
		await sekita.decir(TEXTOS_PASADO)
		EstadoJuego.poner_bandera(BANDERA_VISTO)
	else:
		await sekita.decir(TEXTOS_OTRA_VEZ)


## Los ocho premios suben desde el jugador y se ponen en fila sobre su cabeza, mirando a la piedra; flotan.
func _sacar_premios() -> void:
	_quitar_premios()
	var centro: Vector2 = jugador.position + Vector2(0, -40)
	var ancho: float = 14.0
	for i: int in PREMIOS.size():
		var premio: Sprite2D = Sprite2D.new()
		premio.texture = TexturaHD.cargar(RUTA_ICONO % PREMIOS[i])
		TexturaHD.filtrar(premio)
		premio.scale = Vector2.ONE * 0.75
		premio.position = jugador.position + Vector2(0, -12)
		premio.modulate.a = 0.0
		premio.z_index = 20
		add_child(premio)
		_premios.append(premio)
		var destino: Vector2 = centro + Vector2((i - (PREMIOS.size() - 1) / 2.0) * ancho, 0)
		var sube: Tween = create_tween().set_parallel()
		sube.tween_property(premio, "position", destino, 0.7).set_delay(i * 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		sube.tween_property(premio, "modulate:a", 1.0, 0.4).set_delay(i * 0.12)
	await get_tree().create_timer(0.7 + PREMIOS.size() * 0.12).timeout
	for i: int in _premios.size():
		var flota: Tween = _premios[i].create_tween().set_loops()
		var y: float = _premios[i].position.y
		flota.tween_property(_premios[i], "position:y", y - 2.0, 0.8 + i * 0.05).set_trans(Tween.TRANS_SINE)
		flota.tween_property(_premios[i], "position:y", y + 1.0, 0.8 + i * 0.05).set_trans(Tween.TRANS_SINE)


## Un hilo de luz de cada premio a la piedra, que se va estirando.
func _tender_hilos() -> void:
	for i: int in _premios.size():
		var hilo: Line2D = Line2D.new()
		hilo.width = 1.0
		hilo.default_color = Color(COLORES_PREMIOS[i], 0.85)
		hilo.z_index = 19
		var mezcla: CanvasItemMaterial = CanvasItemMaterial.new()
		mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		hilo.material = mezcla
		hilo.points = PackedVector2Array([_premios[i].position, _premios[i].position])
		add_child(hilo)
		_hilos.append(hilo)
		var estira: Tween = create_tween()
		estira.tween_method(func(t: float) -> void:
			if is_instance_valid(hilo) and i < _premios.size():
				hilo.points = PackedVector2Array([_premios[i].position, _premios[i].position.lerp(CENTRO_RUBI, t)]),
			0.0, 1.0, 0.6).set_delay(i * 0.1)
	await get_tree().create_timer(0.6 + _premios.size() * 0.1).timeout


## Sekita aparece transparente delante de la piedra y tiembla, como el aire sobre la lava.
func _aparecer_sekita(segundos: float = 1.4) -> void:
	if not sekita.visible:
		sekita.modulate = Color(1.0, 0.85, 0.9, 0.0)
	sekita.visible = true
	sekita.mirar(Vector2i.DOWN)
	var aparece: Tween = create_tween()
	aparece.tween_property(sekita, "modulate:a", ALFA_ESPEJISMO, maxf(segundos, 0.01)).set_trans(Tween.TRANS_SINE)
	if _temblor == null or not _temblor.is_valid():
		var x: float = sekita.sprite.position.x
		_temblor = sekita.sprite.create_tween().set_loops()
		_temblor.tween_property(sekita.sprite, "position:x", x + 0.8, 0.12)
		_temblor.tween_property(sekita.sprite, "position:x", x - 0.8, 0.12)
	await aparece.finished


func _desvanecer_sekita(segundos: float = 2.0) -> void:
	var se_va: Tween = create_tween()
	se_va.tween_property(sekita, "modulate:a", 0.0, maxf(segundos, 0.01)).set_trans(Tween.TRANS_SINE)
	await se_va.finished
	sekita.visible = false
	if _temblor != null:
		_temblor.kill()
	for hilo: Line2D in _hilos:
		hilo.queue_free()
	_hilos.clear()
	var calma: Tween = create_tween()
	calma.tween_property(_capa_gemas, "modulate:a", 0.6, 1.5).set_trans(Tween.TRANS_SINE)


func _quitar_premios() -> void:
	for premio: Sprite2D in _premios:
		premio.queue_free()
	_premios.clear()
	for hilo: Line2D in _hilos:
		hilo.queue_free()
	_hilos.clear()


# ------------------------------------------------------------------ EL COMBATE FINAL

## El equipo de Sekita según el inicial del jugador.
func equipo_sekita() -> Array[StringName]:
	var equipo: Array[StringName] = [INICIAL_FUERTE.get(EstadoJuego.inicial_del_jugador(), &"deprax")]
	equipo.append_array(RESTO_SEKITA)
	return equipo


func _combate_sekita() -> int:
	var rivales: Array[DinoInstancia] = []
	for especie: StringName in equipo_sekita():
		rivales.append(EstadoJuego.crear_dino(especie, NIVEL_SEKITA))
	var opciones: Dictionary = {
		"modo_ia": IaRival.MODO_ENTRENADOR,
		"nombre_entrenador": sekita.nombre,
		"quien": sekita.nombre,
		"escenario": "cima",
		"monedas_derrota": 0,
		"espejismo": true,
		"textos_entre_dinos": {rivales.size() - 1: TEXTOS_ULTIMO},
		"premios_victoria": [],
		"textos_derrota": [],
	}
	var retrato: Texture2D = retrato_de(sekita)
	if retrato != null:
		opciones["retrato_entrenador"] = retrato
	var resultado: int = await _combatir(rivales, opciones)
	resultados_entrenadores.append(resultado)
	return resultado


## Escena 4a: Sekita se ríe, los premios vuelven a la mochila y el equipo se cura. Sekita sigue esperando.
func _al_perder() -> void:
	EstadoJuego.curar_equipo()
	EstadoJuego.poner_bandera(BANDERA_PERDIO)
	var cine: CinematicaSekita = CinematicaSekita.abrir(self)
	await cine.reirse(sekita, TEXTOS_PIERDES)
	await cine.cerrar()
	for premio: Sprite2D in _premios:
		var cae: Tween = create_tween().set_parallel()
		cae.tween_property(premio, "position", jugador.position + Vector2(0, -12), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		cae.tween_property(premio, "modulate:a", 0.0, 0.5)
	await Dialogo.decir(TEXTO_PREMIOS_VUELVEN)
	_quitar_premios()
	# Sekita no se va: se queda esperando junto a la piedra.
	for hilo: Line2D in _hilos:
		hilo.queue_free()
	_hilos.clear()


## Escena 4b: Sekita se despide y se desvanece; los premios bajan a las manos del jugador, ya transparentes, y él
## los deja en fila al pie de la piedra.
func _al_ganar() -> void:
	var cine: CinematicaSekita = CinematicaSekita.abrir(self)
	await cine.despedirse(sekita, TEXTOS_GANAS)
	await _desvanecer_sekita(0.0)
	await cine.cerrar()
	for premio: Sprite2D in _premios:
		var baja: Tween = create_tween().set_parallel()
		baja.tween_property(premio, "position", jugador.position + Vector2(0, -16), 0.9).set_trans(Tween.TRANS_SINE)
		baja.tween_property(premio, "modulate", Color(0.8, 0.95, 1.0, 0.7), 0.9)
	await Dialogo.decir(TEXTOS_SE_DESVANECE)
	EstadoJuego.poner_bandera(BANDERA_SEKITA)
	for id: StringName in PREMIOS:
		EstadoJuego.quitar_objeto(id)
	_quitar_premios()
	_poner_premios_al_pie()
	await Dialogo.decir(TEXTOS_SOLTAR)


## Los ocho premios en fila al pie de la piedra, transparentes; se quedan ahí para siempre.
func _poner_premios_al_pie() -> void:
	_quitar_premios()
	for i: int in PREMIOS.size():
		var premio: Sprite2D = Sprite2D.new()
		premio.texture = TexturaHD.cargar(RUTA_ICONO % PREMIOS[i])
		TexturaHD.filtrar(premio)
		premio.scale = Vector2.ONE * 0.6
		premio.modulate = Color(0.8, 0.95, 1.0, 0.7)
		premio.position = PIE_RUBI + Vector2((i - (PREMIOS.size() - 1) / 2.0) * 9.0, 0)
		_sobre_el_fondo(premio)
		_premios.append(premio)
