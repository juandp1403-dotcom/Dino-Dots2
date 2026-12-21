class_name SpriteDino
extends Control
## Imagen de un dino en combate. Dibuja `sprite_frente` a tamaño real, centrado y apoyado abajo.
## `de_espaldas` = dino del jugador: usa `sprite_espalda` o, si no hay, el frente reflejado (mirando hacia el rival). Sin imagen, dibuja una caja con
## el color principal de la especie y su nombre.

const COLOR_BORDE: Color = Color("#2B1D12")
const COLOR_TEXTO_CLARO: Color = Color("#E8D9B5")
const COLOR_TEXTO_OSCURO: Color = Color("#2B1D12")

const CHARCO: Texture2D = preload("res://assets/sprites/ui/ataques/charco_lava.png")
const CUADROS_CHARCO: int = 3
## Cada cuánto burbujea el charco, y dónde está su centro respecto al borde de abajo.
const SEGUNDOS_BURBUJA: float = 0.16
const Y_CHARCO: float = -3.0

@export var de_espaldas: bool = false

var especie: DinoEspecie
## Emboscada de magma: cuánto se ha hundido en la lava (0 = de pie, 1 = del todo abajo). Lo que queda
## bajo el suelo no se dibuja.
var hundido: float = 0.0:
	set(valor):
		hundido = clampf(valor, 0.0, 1.0)
		queue_redraw()
## El charco de lava a sus pies (0 = cerrado, 1 = abierto del todo): burbujea mientras está abierto.
var charco: float = 0.0:
	set(valor):
		charco = maxf(valor, 0.0)
		set_process(charco > 0.0)
		queue_redraw()
var _burbuja: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_process(false)


func _process(delta: float) -> void:
	_burbuja += delta
	queue_redraw()


func mostrar_especie(p_especie: DinoEspecie) -> void:
	especie = p_especie
	hundido = 0.0
	charco = 0.0
	modulate = Color.WHITE
	visible = true
	queue_redraw()


func _draw() -> void:
	if especie == null:
		return
	var textura: Texture2D = especie.sprite_frente
	var reflejar: bool = de_espaldas
	if de_espaldas and especie.sprite_espalda != null:
		textura = especie.sprite_espalda
		reflejar = false
	if textura != null:
		var tam_tex: Vector2 = textura.get_size()
		var pos: Vector2 = Vector2(roundf((size.x - tam_tex.x) / 2.0), roundf(size.y - tam_tex.y))
		# Hundido: solo la parte de arriba, que baja hasta el suelo.
		var alto: float = tam_tex.y * (1.0 - hundido)
		if alto >= 0.5:
			var destino: Rect2 = Rect2(pos + Vector2(0, tam_tex.y - alto), Vector2(tam_tex.x, alto))
			# Con ancho negativo Godot refleja la textura sin moverla de sitio.
			if reflejar:
				destino.size.x = -destino.size.x
			draw_texture_rect_region(textura, destino, Rect2(Vector2.ZERO, Vector2(tam_tex.x, alto)))
		_dibujar_charco()
		return
	_dibujar_charco()
	if hundido >= 1.0:
		return
	var color: Color = especie.color_principal
	draw_rect(Rect2(Vector2.ZERO, size), COLOR_BORDE)
	draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), color)
	# Un "ojo" para indicar hacia dónde mira (el rival mira a la izquierda; el jugador, de espaldas, no).
	if not de_espaldas:
		draw_rect(Rect2(Vector2(8, 10), Vector2(4, 4)), COLOR_BORDE)
	var fuente: Font = get_theme_default_font()
	var tam: int = get_theme_default_font_size()
	var texto: String = especie.nombre
	var claro: bool = color.get_luminance() < 0.5
	var ancho_texto: float = fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var pos: Vector2 = Vector2(roundf((size.x - ancho_texto) / 2.0), roundf(size.y / 2.0 + 3.0))
	draw_string(fuente, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, COLOR_TEXTO_CLARO if claro else COLOR_TEXTO_OSCURO)


func _dibujar_charco() -> void:
	if charco <= 0.0:
		return
	var tam: Vector2 = Vector2(CHARCO.get_width() / float(CUADROS_CHARCO), CHARCO.get_height())
	var cuadro: int = int(_burbuja / SEGUNDOS_BURBUJA) % CUADROS_CHARCO
	var ancho: float = roundf(tam.x * charco * clampf(size.x / 60.0, 1.0, 1.6))
	var destino: Rect2 = Rect2(Vector2(roundf((size.x - ancho) / 2.0), roundf(size.y + Y_CHARCO - tam.y / 2.0)), Vector2(ancho, tam.y))
	draw_texture_rect_region(CHARCO, destino, Rect2(Vector2(tam.x * cuadro, 0), tam))
