class_name PantallaFinal
extends Node2D
## Historia.md, capítulo 6, escenas 4a y 4b (Hito 34): la pantalla final en pixel art, tras el vuelo a casa y la
## charla con mamá. Al perder: el protagonista y su madre junto a la hoguera, en una montaña de la tundra. Al
## ganar: los dos en la cima de las gemas, reflejados en la piedra roja, con los ocho premios al pie. Los dinos
## del equipo están alrededor, vivos (respiran, saltan, se mueven). Luego el texto final y «Continuar», que
## guarda y empieza el postgame en Velecium.

const ESCENA: String = "res://scenes/cinematicas/pantalla_final.tscn"
const VELECIUM: String = "res://scenes/niveles/velecium.tscn"
const PUNTO_POSTGAME: StringName = &"Hoguera"
const PERDER: StringName = &"perder"
const GANAR: StringName = &"ganar"
## Se pone al ver un final: desde aquí es el postgame (trajes de Espejismo, revanchas).
const BANDERA_FINAL: StringName = &"final_visto"
const BANDERA_FINAL_GANAR: StringName = &"final_ganar_visto"

## Alturas (en píxeles del juego) de los dinos: delante, más grandes; atrás, más pequeños.
const ALTO_DELANTE: float = 30.0
const ALTO_ATRAS: float = 19.0
## Dónde pisan los dinos en cada pantalla: [pies, mira a la derecha, delante]. Zonas libres de los lados.
const SITIOS: Dictionary[StringName, Array] = {
	PERDER: [
		[Vector2(24, 150), true, true], [Vector2(212, 146), false, true], [Vector2(50, 159), true, true],
		[Vector2(230, 158), false, true], [Vector2(16, 122), true, false], [Vector2(222, 118), false, false],
	],
	GANAR: [
		[Vector2(30, 146), true, true], [Vector2(206, 146), false, true], [Vector2(62, 158), true, true],
		[Vector2(176, 158), false, true], [Vector2(20, 116), true, false], [Vector2(222, 116), false, false],
	],
}

const TEXTOS_MADRE_CIMA: Dictionary = {
	"hombre": ["¿Aquí estaba?", "…Brilla bonito, para ser un sitio tan triste.", "¿Y los dejaste aquí? ¿Todos?",
		"Tu abuela decía que lo que uno suelta… también lo deja libre a uno."],
	"mujer": ["¿Aquí estaba?", "…Brilla bonito, para ser un sitio tan triste.", "¿Y los dejaste aquí? ¿Todos?",
		"Tu abuela decía que lo que uno suelta… también lo deja libre a una."],
}
const TEXTO_CUELLO: String = "(Mamá se agacha y te arregla el cuello de la ropa, como cuando eras pequeño.)"
const TEXTO_CUELLO_CHICA: String = "(Mamá se agacha y te arregla el cuello de la ropa, como cuando eras pequeña.)"
const TEXTOS_MADRE_FINAL: Dictionary = {
	"hombre": ["Te fuiste siendo mi niño… y vuelves sabiendo soltar.", "Ya está, mi campeón. Ya podemos ir a casa."],
	"mujer": ["Te fuiste siendo mi niña… y vuelves sabiendo soltar.", "Ya está, mi campeona. Ya podemos ir a casa."],
}
const TEXTO_FIN_PERDER: String = "Sekita sigue esperando en la cima de las gemas…\nTu aventura todavía no ha terminado."
const TEXTO_FIN_GANAR: String = "Gracias por jugar esta aventura.\nAhora evoluciona y cubre tus debilidades,\ncomo hicieron los dinos con el tiempo."
const TEXTO_CONTINUAR: String = "Continuar ▶"

## El final que se va a ver (lo pone la cima al terminar el combate con Sekita; lo lee el vuelo y Velecium).
static var pendiente: StringName = &""

var tipo: StringName = PERDER
var fondo: Sprite2D
var dinos: Array[DinoVivo] = []
var _escena: EscenaViva
var _continuar: Label
var _reloj: float = 0.0
var _salto_cada: float = 1.5


## Empieza un final: el vuelo a casa (que baja en Velecium, donde espera mamá).
static func empezar(cual: StringName) -> void:
	pendiente = cual
	await Transicion.cambiar_escena(VueloACasa.ESCENA)


static func personaje() -> String:
	return "mujer" if EstadoJuego.personaje_visible() == "mujer" else "hombre"


func _ready() -> void:
	tipo = GANAR if pendiente == GANAR else PERDER
	Sonido.musica(&"final_feliz" if tipo == GANAR else &"final_triste")
	Sonido.ambiente(&"cueva_cristal" if tipo == GANAR else &"fuego")
	var chico: String = "chica" if personaje() == "mujer" else "chico"
	var lugar: String = "cima" if tipo == GANAR else "tundra"
	_escena = EscenaViva.new(["final_%s_%s" % [lugar, chico]])
	add_child(_escena)
	fondo = _escena.capas[0]
	_poner_dinos()
	if tipo == GANAR:
		_brillos()
	else:
		_nieve()
		_fuego()
	_poner_continuar()
	_contar()


func _process(delta: float) -> void:
	_reloj += delta
	_salto_cada -= delta
	if _salto_cada <= 0.0 and not dinos.is_empty():
		_salto_cada = randf_range(1.2, 2.4)
		_jugar(dinos.pick_random())
	if _continuar.visible:
		_continuar.modulate.a = 0.55 + 0.45 * sin(_reloj * 4.0)


## Los dinos del equipo (hasta seis) en las zonas libres de los lados, mirando hacia el centro.
func _poner_dinos() -> void:
	var sitios: Array = SITIOS[tipo]
	var cuantos: int = mini(EstadoJuego.equipo.size(), sitios.size())
	# Primero los de atrás (que queden detrás de los de delante).
	var orden: Array[int] = []
	for i: int in cuantos:
		if not sitios[i][2]:
			orden.append(i)
	for i: int in cuantos:
		if sitios[i][2]:
			orden.append(i)
	for i: int in orden:
		var dino_juego: DinoInstancia = EstadoJuego.equipo[i]
		var sitio: Array = sitios[i]
		var dino: DinoVivo = _escena._dino(fondo, String(dino_juego.especie.id), sitio[0], sitio[1])
		var alto: float = ALTO_DELANTE if sitio[2] else ALTO_ATRAS
		var escala: float = minf(alto / dino.texture.get_height(), 0.5)
		dino.scale = Vector2(signf(dino.scale.x) * escala, escala)
		if tipo == PERDER:
			dino.modulate = Color(1.0, 0.92, 0.86)
		dinos.append(dino)


## Un dino juega: un saltito en su sitio, o se agacha y se vuelve a levantar.
func _jugar(dino: DinoVivo) -> void:
	if randf() < 0.6:
		var pies: Vector2 = dino.position
		var salto: Tween = dino.create_tween()
		salto.tween_property(dino, "position:y", pies.y - 5.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		salto.tween_property(dino, "position:y", pies.y, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	else:
		var agacha: Tween = dino.create_tween()
		agacha.tween_property(dino, "agacha", 1.0, 0.4).set_trans(Tween.TRANS_SINE)
		agacha.tween_interval(0.5)
		agacha.tween_property(dino, "agacha", 0.0, 0.4).set_trans(Tween.TRANS_SINE)


## Al ganar: destellos en los cristales y la piedra roja.
func _brillos() -> void:
	var sitios: Array[Vector2] = [Vector2(120, 62), Vector2(30, 70), Vector2(75, 50), Vector2(165, 52),
			Vector2(215, 68), Vector2(230, 90), Vector2(10, 88), Vector2(110, 80), Vector2(132, 52)]
	var cada: Timer = Timer.new()
	cada.wait_time = 0.45
	cada.autostart = true
	add_child(cada)
	cada.timeout.connect(func() -> void: _escena._brillo(fondo, sitios.pick_random()))


## Al perder: nieve que cae despacio.
func _nieve() -> void:
	var nieve: CPUParticles2D = CPUParticles2D.new()
	nieve.texture = EscenaViva.textura_punto()
	nieve.position = Vector2(120, -6)
	nieve.amount = 40
	nieve.lifetime = 7.0
	nieve.preprocess = 7.0
	nieve.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	nieve.emission_rect_extents = Vector2(130, 2)
	nieve.direction = Vector2(-0.3, 1)
	nieve.spread = 15.0
	nieve.gravity = Vector2.ZERO
	nieve.initial_velocity_min = 14.0
	nieve.initial_velocity_max = 24.0
	nieve.scale_amount_min = 0.5
	nieve.scale_amount_max = 1.0
	nieve.color = Color(1, 1, 1, 0.8)
	add_child(nieve)


## La hoguera: chispas que suben.
func _fuego() -> void:
	var chispas: CPUParticles2D = CPUParticles2D.new()
	chispas.texture = EscenaViva.textura_punto()
	chispas.position = Vector2(77, 124)
	chispas.amount = 10
	chispas.lifetime = 1.4
	chispas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	chispas.emission_rect_extents = Vector2(6, 2)
	chispas.direction = Vector2.UP
	chispas.spread = 20.0
	chispas.gravity = Vector2.ZERO
	chispas.initial_velocity_min = 10.0
	chispas.initial_velocity_max = 20.0
	chispas.scale_amount_min = 0.4
	chispas.scale_amount_max = 0.8
	chispas.color = Color("#FFB040")
	var apaga: Gradient = Gradient.new()
	apaga.set_color(0, Color(1, 1, 1, 1))
	apaga.set_color(1, Color(1, 1, 1, 0))
	chispas.color_ramp = apaga
	add_child(chispas)


func _poner_continuar() -> void:
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = 5
	add_child(capa)
	_continuar = Label.new()
	_continuar.text = TEXTO_CONTINUAR
	_continuar.position = Vector2(184, 146)
	_continuar.add_theme_color_override(&"font_color", Color.WHITE)
	_continuar.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.12))
	_continuar.add_theme_constant_override(&"outline_size", 4)
	_continuar.visible = false
	capa.add_child(_continuar)


## Al ganar, mamá habla en la cima; luego el texto final y «Continuar».
func _contar() -> void:
	while Transicion.ocupada:
		await get_tree().process_frame
	await get_tree().create_timer(2.5).timeout
	var quien: String = personaje()
	if tipo == GANAR:
		await Dialogo.decir(TEXTOS_MADRE_CIMA[quien], "Madre")
		await Dialogo.decir(TEXTO_CUELLO_CHICA if quien == "mujer" else TEXTO_CUELLO)
		await Dialogo.decir(TEXTOS_MADRE_FINAL[quien], "Madre")
		await get_tree().create_timer(1.0).timeout
	await Dialogo.subtitulo(TEXTO_FIN_GANAR if tipo == GANAR else TEXTO_FIN_PERDER, "Fin")
	_continuar.visible = true
	while not Input.is_action_just_pressed(&"aceptar"):
		await get_tree().process_frame
	await continuar()


## Empieza el postgame: guarda y vuelve a Velecium, junto a la hoguera.
func continuar() -> void:
	_continuar.visible = false
	Sonido.efecto(&"aceptar")
	EstadoJuego.poner_bandera(BANDERA_FINAL)
	if tipo == GANAR:
		EstadoJuego.poner_bandera(BANDERA_FINAL_GANAR)
	pendiente = &""
	EstadoJuego.punto_entrada = PUNTO_POSTGAME
	EstadoJuego.llega_volando = false
	EstadoJuego.guardar()
	await Transicion.cambiar_escena(VELECIUM)
