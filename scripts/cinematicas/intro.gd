extends Control
## Cinemática inicial de Dino-dots 2 (`cinematica.md`): 6 escenas vivas (`EscenaIntro`), unos 90 s, con los subtítulos
## del autor en una barra de pergamino. La última termina exactamente en la pantalla de título (`EscenaTitulo`).
## `aceptar` completa el subtítulo y pasa al siguiente; mantenido 0,7 s (o `menu`) salta a la pantalla de título.
## En el título, `aceptar` lleva a elegir personaje.

const ESCENA_SIGUIENTE: String = "res://scenes/ui/elegir_personaje.tscn"
## Cada escena: su música y su ambiente, cuánto dura, sus subtítulos (cada uno cabe en dos líneas) y a qué color funde.
const ESCENAS: Array[Dictionary] = [
	{"musica": &"intro_tension", "ambiente": &"viento_caliente", "segundos": 14.0, "fundido": Color("#3e363a"), "textos": [
		"Esta historia se sitúa miles de años después de la primera.",
		"Sekita logró destrozar el mundo, que entró en una época volcánica."]},
	{"musica": &"intro_tension", "ambiente": &"tambor_lejano", "segundos": 16.0, "fundido": Color.BLACK, "textos": [
		"Por lo mismo, muchos humanos empezaron a aliarse con los dinos…",
		"…y a armar refugios…"]},
	{"musica": &"intro_tension", "ambiente": &"viento", "segundos": 11.5, "fundido": Color.WHITE, "textos": [
		"…hasta un último día en que Arctodus enfrentó solo a Sekita…"]},
	{"musica": &"intro_tension", "ambiente": &"lava", "segundos": 14.5, "fundido": Color.BLACK, "textos": [
		"…y la explosión que generó dicha batalla activó a Tova, el Supervolcán.",
		"Cuando Tova hizo erupción, el mundo se sumió en terror, caos y lava…"]},
	{"musica": &"intro_invierno", "ambiente": &"viento_helado", "segundos": 18.0, "fundido": Color.BLACK, "textos": [
		"Después de la lava vino un invierno que obligó a humanos y dinos…",
		"…a evolucionar juntos durante miles de años, hasta el día de hoy…"]},
	{"musica": &"titulo", "ambiente": &"viento", "segundos": 13.0, "fundido": Color.BLACK, "textos": [
		"Después del invierno volcánico, provocado por la ceniza que se extendía por toda la atmósfera,",
		"los ahora Homo sapiens neandertales, junto con nuevos dinos,",
		"se asoman a explorar y pelear en un nuevo mundo, todo por el afán de sobrevivir."]},
]
const LETRAS_POR_SEGUNDO: float = 30.0
## Lo mínimo que se deja leer un subtítulo antes de pasar solo al siguiente.
const SEGUNDOS_LECTURA: float = 1.8
const SEGUNDOS_FUNDIDO: float = 0.6
const SEGUNDOS_MANTENER: float = 0.7
## Un zoom lento en cada escena (menos en la del título), que alterna acercarse y alejarse: las imágenes nunca
## quedan quietas. Solo entre 1 y ZOOM, alrededor de PIVOTE (el centro de lo que queda sobre la barra), así nunca
## se ve el borde de un fondo.
const ZOOM: float = 1.06
const PIVOTE: Vector2 = Vector2(120, 64)
## La barra de los subtítulos: pergamino en un marco de madera con cuerdas y huesos (`ui/barra_cinematica.png`,
## recortada de la hoja de interfaz del autor con `recortar_hojas_intro.py`).
const BARRA: Rect2 = Rect2(2, 122, 236, 38)
const MARCO_BARRA: Texture2D = preload("res://assets/sprites/ui/barra_cinematica.png")
const TEXTO: Color = Color("#3a2414")

## Escena que se está mostrando (0 a 5).
var indice: int = -1
## True cuando ya se ve la pantalla de título y espera `aceptar`.
var esperando_titulo: bool = false
var _escena: EscenaIntro
var _barra: Control
var _texto: Label
var _ayuda: Label
var _cortina: ColorRect
var _tiempo: float = 0.0
var _sostenido: float = -1.0
var _avanzar: bool = false
var _saltar: bool = false


func _ready() -> void:
	var negro: ColorRect = ColorRect.new()
	negro.color = Color.BLACK
	negro.size = Vector2(240, 160)
	add_child(negro)
	_barra = Control.new()
	_barra.draw.connect(_dibujar_barra)
	_texto = Label.new()
	_texto.position = BARRA.position + Vector2(12, 8)
	_texto.size = BARRA.size - Vector2(24, 15)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.add_theme_color_override(&"font_color", TEXTO)
	_texto.add_theme_constant_override(&"line_spacing", -1)
	_barra.add_child(_texto)
	_cortina = ColorRect.new()
	_cortina.color = Color.BLACK
	_cortina.size = Vector2(240, 160)
	_ayuda = Label.new()
	_ayuda.text = Movil.ayuda("Z: seguir   Esc: saltar")
	_ayuda.position = Vector2(0, 2)
	_ayuda.size = Vector2(234, 13)
	_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ayuda.add_theme_color_override(&"font_color", Color(1, 1, 1, 0.5))
	_ayuda.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.5))
	_reproducir()


func _reproducir() -> void:
	for i: int in ESCENAS.size():
		_preparar(i)
		await _fundir(0.0)
		var textos: Array = ESCENAS[i]["textos"]
		for k: int in textos.size():
			_texto.text = textos[k]
			await _escribir()
			await _esperar_parte(float(k + 1) / textos.size())
			if _saltar:
				break
		if _saltar or i == ESCENAS.size() - 1:
			break
		_cortina.color = ESCENAS[i]["fundido"]
		await _fundir(1.0)
	await _mostrar_titulo()
	while Transicion.ocupada:
		await get_tree().process_frame
	Sonido.ambiente(&"")
	Transicion.cambiar_escena(ESCENA_SIGUIENTE)


func _preparar(i: int) -> void:
	indice = i
	_tiempo = 0.0
	_avanzar = false
	if _escena != null:
		_escena.queue_free()
	Sonido.callar_gritos()
	Sonido.musica(ESCENAS[i]["musica"])
	Sonido.ambiente(ESCENAS[i]["ambiente"])
	_escena = EscenaIntro.new(i)
	add_child(_escena)
	if i < ESCENAS.size() - 1:
		_acercar(_escena, i % 2 == 0, ESCENAS[i]["segundos"])
	for capa: Node in [_barra, _ayuda, _cortina]:
		if capa.get_parent() == null:
			add_child(capa)
		move_child(capa, -1)
	_texto.text = ""


## El zoom lento de una escena: de 1 a ZOOM (o al revés), alrededor de PIVOTE, durante toda la escena.
static func _acercar(escena: Node2D, acercar: bool, segundos: float) -> void:
	var poner: Callable = func(zoom: float) -> void:
		escena.scale = Vector2.ONE * zoom
		escena.position = PIVOTE - PIVOTE * zoom
	poner.call(1.0 if acercar else ZOOM)
	var tween: Tween = escena.create_tween()
	tween.tween_method(poner, 1.0 if acercar else ZOOM, ZOOM if acercar else 1.0, segundos + SEGUNDOS_FUNDIDO * 2.0) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## La última escena termina en la pantalla de título: se va la barra, cae el logo y aparece "PULSA ACEPTAR".
## Si se saltó la cinemática, se llega directo a esa imagen.
func _mostrar_titulo() -> void:
	if _saltar:
		_cortina.color = Color.BLACK
		_cortina.modulate.a = 1.0
		_preparar(ESCENAS.size() - 1)
		_escena.terminar_ya()
		Sonido.musica(&"titulo")
		_saltar = false
		await _fundir(0.0)
	_escena.al_titulo()
	var tween: Tween = create_tween()
	tween.tween_property(_barra, "modulate:a", 0.0, 0.4)
	tween.parallel().tween_property(_ayuda, "modulate:a", 0.0, 0.4)
	await get_tree().create_timer(0.6).timeout
	esperando_titulo = true
	_avanzar = false
	while not _avanzar and not _saltar:
		await get_tree().process_frame
	Sonido.suceso(&"tambor_piel")


func _process(delta: float) -> void:
	_tiempo += delta
	if Transicion.ocupada:
		return
	if Input.is_action_just_pressed(&"menu"):
		_saltar = true
	if Input.is_action_just_pressed(&"aceptar"):
		_sostenido = 0.0
	elif _sostenido >= 0.0 and Input.is_action_pressed(&"aceptar"):
		_sostenido += delta
		if _sostenido >= SEGUNDOS_MANTENER and not esperando_titulo:
			_saltar = true
			_sostenido = -1.0
	elif _sostenido >= 0.0:
		_sostenido = -1.0
		_avanzar = true


func _fundir(alfa: float) -> void:
	var inicio: float = _cortina.modulate.a
	var t: float = 0.0
	while t < 1.0 and not _saltar:
		await get_tree().process_frame
		t = minf(1.0, t + get_process_delta_time() / SEGUNDOS_FUNDIDO)
		_cortina.modulate.a = lerpf(inicio, alfa, t)
	if _saltar:
		_cortina.modulate.a = alfa


func _escribir() -> void:
	_texto.visible_characters = 0
	var total: int = _texto.get_total_character_count()
	var progreso: float = 0.0
	_avanzar = false
	while progreso < total and not _saltar and not _avanzar:
		await get_tree().process_frame
		progreso += LETRAS_POR_SEGUNDO * get_process_delta_time()
		_texto.visible_characters = mini(total, int(progreso))
	_texto.visible_characters = -1
	_avanzar = false


## Espera a que la escena llegue a su parte (`hasta`, de 0 a 1) y a que se haya podido leer, o a `aceptar`.
func _esperar_parte(hasta: float) -> void:
	var lectura: float = 0.0
	var duracion: float = ESCENAS[indice]["segundos"]
	while not _saltar and not _avanzar and (_tiempo < duracion * hasta or lectura < SEGUNDOS_LECTURA):
		await get_tree().process_frame
		lectura += get_process_delta_time()
	_avanzar = false


func _dibujar_barra() -> void:
	_barra.draw_texture(MARCO_BARRA, BARRA.position)

