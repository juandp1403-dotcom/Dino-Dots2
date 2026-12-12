class_name DinoFino
extends TextureRect
## Un dino en pequeño sin perder detalle: el sprite completo, con sus píxeles más finos que los del juego.
## En escritorio el juego siempre se dibuja a la resolución de la ventana (project.godot, `canvas_items`).
## En celular, mientras haya alguno en pantalla, la pantalla del juego sube a su resolución real.

const ESCALA: float = 0.4
## Lado de la caja de color de los dinos que aún no tienen sprite.
const TAMANO_PROVISIONAL: int = 48
## Píxeles nítidos a cualquier tamaño: solo se mezclan los colores justo en el borde entre dos.
const SHADER: String = """
shader_type canvas_item;
// Píxeles reales por píxel del juego (TEXTURE_PIXEL_SIZE viene en píxeles del juego).
uniform float escala = 1.0;
varying vec4 tinte;
void vertex() {
	tinte = COLOR;
}
void fragment() {
	vec2 tamano = escala / TEXTURE_PIXEL_SIZE;
	vec2 p = UV * tamano;
	vec2 f = fract(p);
	vec2 ancho = max(fwidth(p), vec2(0.0001));
	vec2 q = floor(p) + clamp(f / ancho, 0.0, 0.5) + clamp((f - 1.0) / ancho + 0.5, 0.0, 0.5);
	COLOR = textureGrad(TEXTURE, q / tamano, dFdx(UV), dFdy(UV)) * tinte;
}
"""

## Un material por escala de imagen (1 los sprites de siempre, 4 los de alta resolución).
static var _materiales: Dictionary[float, ShaderMaterial] = {}
static var _en_pantalla: int = 0


func _enter_tree() -> void:
	con_detalle(get_window(), true)


func _exit_tree() -> void:
	con_detalle(get_window(), false)


## Quien muestre dinos achicados lo activa al entrar en pantalla y lo quita al salir.
static func con_detalle(ventana: Window, activo: bool) -> void:
	_en_pantalla += 1 if activo else -1
	# Celular: el juego se dibuja en una pantalla aparte (autoload Movil), que hace lo mismo.
	var movil: Node = ventana.get_node_or_null(^"Movil")
	if movil != null and movil.get(&"activo"):
		movil.call(&"detalle", _en_pantalla > 0)


## `pies`: el centro de la base del dibujo. `caja`: lo llena sin pasar de su tamaño real; sin ella, todos van a ESCALA.
func mostrar(especie: DinoEspecie, pies: Vector2, caja: Vector2 = Vector2.ZERO) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture = especie.sprite_frente
	if texture == null:
		# 🟡 Los dinos nuevos aún no tienen sprite (Hito 4): una caja de su color, como el arte provisional.
		var caja_color: Image = Image.create(TAMANO_PROVISIONAL, TAMANO_PROVISIONAL, false, Image.FORMAT_RGBA8)
		caja_color.fill(especie.color_principal)
		texture = ImageTexture.create_from_image(caja_color)
	material = _material_para(TexturaHD.escala_de(texture))
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var tamano: Vector2 = texture.get_size()
	size = tamano * (ESCALA if caja == Vector2.ZERO else minf(1.0, minf(caja.x / tamano.x, caja.y / tamano.y)))
	position = pies - Vector2(size.x / 2.0, size.y)


static func _material_para(escala: float) -> ShaderMaterial:
	if not _materiales.has(escala):
		var nuevo: ShaderMaterial = ShaderMaterial.new()
		nuevo.shader = Shader.new()
		nuevo.shader.code = SHADER
		nuevo.set_shader_parameter(&"escala", escala)
		_materiales[escala] = nuevo
	return _materiales[escala]
