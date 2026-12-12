class_name PantallaEvolucion
extends CanvasLayer
## La evolución de un dino (GDD 6.2), como en Rojo Fuego:
##   "¿Eh? ¡T-REY está evolucionando!" → el dino se vuelve una silueta blanca que cambia entre su
##   forma y la nueva, cada vez más rápido → destello → la forma nueva, su grito y
##   "¡Enhorabuena! ¡T-REY evolucionó en T-DOOM!".
## Mientras cambia, `cancelar` (X / B) la detiene: "¡T-REY dejó de evolucionar!". El dino vuelve a
## intentarlo en su siguiente subida de nivel, o con un Ámbar.
##
## Uso:  var pantalla := PantallaEvolucion.new(); add_child(pantalla)
##       var evoluciono: bool = await pantalla.evolucionar(dino)
##       pantalla.queue_free()

const TAMANO: Vector2 = Vector2(240, 160)
## Donde se apoyan los pies del dino (encima de la caja de texto).
const PIES: Vector2 = Vector2(120, 104)
const COLOR_FONDO: Color = Color("#140D08")
const COLOR_LUZ: Color = Color("#F2DCA2")
const SEGUNDOS_FUNDIDO: float = 0.35
const SEGUNDOS_A_SILUETA: float = 0.6
## Lo que dura el cambio de forma (lo mismo que el sonido "evolucion").
const SEGUNDOS_CAMBIO: float = 3.9
## Cada cuánto cambia de forma al principio y al final.
const INTERVALO_INICIAL: float = 0.5
const INTERVALO_FINAL: float = 0.05
const RAYOS: int = 12
const SHADER_SILUETA: String = """
shader_type canvas_item;
uniform float blanco : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(mix(c.rgb, vec3(1.0), blanco), c.a);
}
"""

## Para las pruebas: "inicio", "cambio" (se puede cancelar), "final", "aprender" o "terminada".
var fase: String = ""

var _fondo: Control
var _dino: TextureRect
var _material: ShaderMaterial
var _destello: ColorRect
var _negro: ColorRect
var _giro: float = 0.0
var _brillo: float = 0.0


func _init() -> void:
	layer = 13


func _ready() -> void:
	_fondo = Control.new()
	_fondo.size = TAMANO
	_fondo.draw.connect(_dibujar_fondo)
	add_child(_fondo)

	_material = ShaderMaterial.new()
	_material.shader = Shader.new()
	_material.shader.code = SHADER_SILUETA
	_dino = TextureRect.new()
	_dino.material = _material
	_dino.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_dino)

	_destello = _rect(Color(1, 1, 1, 0))
	_negro = _rect(Color.BLACK)


func _process(delta: float) -> void:
	_giro += delta * (0.4 + _brillo * 2.5)
	_fondo.queue_redraw()


## Juega la evolución completa. Devuelve true si el dino evolucionó.
func evolucionar(dino: DinoInstancia, permite_cancelar: bool = true) -> bool:
	var antes: DinoEspecie = dino.especie
	var despues: DinoEspecie = Catalogo.obtener_especie(antes.evoluciona_a) if Catalogo.existe_especie(antes.evoluciona_a) else null
	if despues == null:
		return false
	var nombre: String = dino.nombre_mayusculas()
	var musica_anterior: StringName = Sonido.musica_actual
	Sonido.musica(&"")
	fase = "inicio"
	_mostrar(antes)
	await _tween(_negro, "color:a", 0.0, SEGUNDOS_FUNDIDO)
	_gritar(antes)
	await Dialogo.decir("¿Eh? ¡%s está evolucionando!" % nombre)

	fase = "cambio"
	var sonido: AudioStreamPlayer = Sonido.efecto(&"evolucion")
	var cancelada: bool = await _cambiar_de_forma(antes, despues, permite_cancelar)
	if cancelada:
		if is_instance_valid(sonido):
			sonido.stop()
		_mostrar(antes)
		_brillo = 0.0
		await _tween(_material, "shader_parameter/blanco", 0.0, 0.3)
		_gritar(antes)
		dino.evolucion_pendiente = false
		await Dialogo.decir("¡Eh! ¡%s dejó de evolucionar!" % nombre)
	else:
		fase = "final"
		await _tween(_destello, "color:a", 1.0, 0.15)
		EstadoJuego.evolucionar(dino)
		_mostrar(despues)
		_material.set_shader_parameter(&"blanco", 0.0)
		_brillo = 0.4
		Sonido.efecto(&"evolucion_fin")
		await _tween(_destello, "color:a", 0.0, 0.6)
		_gritar(despues)
		await Dialogo.decir("¡Enhorabuena! ¡%s evolucionó en %s!" % [nombre, despues.nombre.to_upper()])
		# aprendizaje.md: aprende al momento el primer ataque de su forma nueva.
		fase = "aprender"
		var nuevo: Movimiento = dino.primer_ataque_de_la_forma()
		if nuevo != null:
			await AprenderAtaque.ofrecer(dino, nuevo)

	await _tween(_negro, "color:a", 1.0, SEGUNDOS_FUNDIDO)
	Sonido.musica(musica_anterior)
	fase = "terminada"
	return not cancelada


## La silueta blanca va y viene entre las dos formas, cada vez más rápido. Devuelve true si se canceló.
func _cambiar_de_forma(antes: DinoEspecie, despues: DinoEspecie, permite_cancelar: bool) -> bool:
	var tiempo: float = 0.0
	var siguiente_cambio: float = INTERVALO_INICIAL
	var con_la_nueva: bool = false
	while tiempo < SEGUNDOS_CAMBIO:
		await get_tree().process_frame
		var delta: float = get_process_delta_time()
		tiempo += delta
		var avance: float = clampf(tiempo / SEGUNDOS_CAMBIO, 0.0, 1.0)
		_material.set_shader_parameter(&"blanco", clampf(tiempo / SEGUNDOS_A_SILUETA, 0.0, 1.0))
		_brillo = avance
		if permite_cancelar and Input.is_action_just_pressed(&"cancelar"):
			return true
		if tiempo >= siguiente_cambio:
			con_la_nueva = not con_la_nueva
			_mostrar(despues if con_la_nueva else antes)
			siguiente_cambio += lerpf(INTERVALO_INICIAL, INTERVALO_FINAL, avance)
	return false


## El dino a su tamaño real, centrado y apoyado en PIES.
func _mostrar(especie: DinoEspecie) -> void:
	_dino.texture = especie.sprite_frente
	var tam: Vector2 = especie.sprite_frente.get_size() if especie.sprite_frente != null else Vector2(48, 48)
	_dino.size = tam
	_dino.position = Vector2(roundf(PIES.x - tam.x / 2.0), PIES.y - tam.y)


func _gritar(especie: DinoEspecie) -> void:
	if ResourceLoader.exists(Sonido.RUTA % ["gritos", especie.id]):
		Sonido.grito(especie.id)


func _rect(color: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.size = TAMANO
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect


func _tween(objeto: Object, propiedad: String, valor: float, segundos: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(objeto, propiedad, valor, segundos)
	await tween.finished


## Fondo oscuro con rayos de luz que giran detrás del dino y se encienden durante el cambio.
func _dibujar_fondo() -> void:
	_fondo.draw_rect(Rect2(Vector2.ZERO, TAMANO), COLOR_FONDO)
	var centro: Vector2 = PIES - Vector2(0, 30)
	var alcance: float = 170.0
	for i: int in RAYOS:
		var angulo: float = _giro + TAU * i / RAYOS
		var ancho: float = 0.09
		var puntos: PackedVector2Array = [centro,
				centro + Vector2.from_angle(angulo - ancho) * alcance,
				centro + Vector2.from_angle(angulo + ancho) * alcance]
		var luz: Color = COLOR_LUZ
		luz.a = 0.05 + 0.13 * _brillo
		_fondo.draw_colored_polygon(puntos, luz)
	for anillo: int in 4:
		var luz: Color = COLOR_LUZ
		luz.a = (0.05 + 0.1 * _brillo) * (1.0 - anillo / 4.0)
		_fondo.draw_circle(centro, 18.0 + anillo * 12.0 + _brillo * 8.0, luz)
