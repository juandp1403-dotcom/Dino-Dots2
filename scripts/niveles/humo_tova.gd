class_name HumoTova
extends Node2D
## Tova respira al fondo de la Cima de las gemas: el humo del propio dibujo sube y se aleja sin parar, a bocanadas, el
## cráter late con cada una y de vez en cuando saltan brasas. Se pone encima del fondo y debajo de la gente.

const RUTA_FLUJO: String = "res://assets/sprites/mapas/efectos/humo_tova_flujo.png"
## Lo que se mueve (píxeles del mapa); la misma zona de tests/herramientas/humo_tova_dd2.py (÷4).
const ZONA: Rect2 = Rect2(236, 0, 124, 52)
const CRATER: Vector2 = Vector2(266.5, 28.0)
const SEGUNDOS_BOCANADA: float = 4.5
const COLOR_BRASA: Color = Color(1.0, 0.62, 0.25)
## Dos copias del humo que avanzan por turnos: mientras una vuelve al principio, se ve la otra. `t` se adelanta y se
## atrasa con la respiración, así el humo empuja y afloja.
const SHADER_HUMO: String = """
shader_type canvas_item;
uniform sampler2D flujo : filter_linear;
uniform vec4 zona;
uniform vec2 crater;
uniform float avance = 7.0;
uniform float bocanada = 4.5;

void fragment() {
	vec2 aqui = (UV - zona.xy) / zona.zw;
	vec3 f = texture(flujo, aqui).rgb;
	vec2 mapa = UV / TEXTURE_PIXEL_SIZE;
	float respira = sin(TIME * TAU / bocanada);
	float t = TIME * 0.3 + respira * 0.14;
	vec2 dir = (f.rg - 0.5) * 2.0;
	vec2 lado = vec2(-dir.y, dir.x);
	float onda = sin(dot(mapa, dir) * 0.09 - TIME * 1.5);
	vec2 paso = (dir * avance + lado * onda * 1.4) * f.b * TEXTURE_PIXEL_SIZE;
	float a = fract(t);
	float b = fract(t + 0.5);
	vec3 una = texture(TEXTURE, UV - paso * a).rgb;
	vec3 otra = texture(TEXTURE, UV - paso * b).rgb;
	vec3 color = mix(una, otra, abs(1.0 - 2.0 * a));
	// El fuego del cráter alumbra la panza del humo con cada bocanada.
	float lejos = length((mapa - crater) * vec2(1.0, 0.8));
	float brillo = exp(-lejos * lejos / 48.0) * smoothstep(22.0, 12.0, lejos) * (0.5 + 0.5 * respira);
	color += vec3(0.55, 0.20, 0.04) * brillo;
	COLOR = vec4(color, 1.0);
}
"""


## Encima del `fondo` (la textura normal o la HD: las dos miden lo mismo en el juego).
func configurar(fondo: Sprite2D) -> void:
	name = "HumoTova"
	var humo: Sprite2D = Sprite2D.new()
	humo.name = "Humo"
	humo.texture = fondo.texture
	humo.centered = false
	humo.region_enabled = true
	humo.region_rect = ZONA
	humo.position = ZONA.position
	TexturaHD.filtrar(humo)
	var tam: Vector2 = fondo.texture.get_size()
	var shader: Shader = Shader.new()
	shader.code = SHADER_HUMO
	var material_humo: ShaderMaterial = ShaderMaterial.new()
	material_humo.shader = shader
	material_humo.set_shader_parameter(&"flujo", load(RUTA_FLUJO))
	material_humo.set_shader_parameter(&"zona", Vector4(ZONA.position.x / tam.x, ZONA.position.y / tam.y,
			ZONA.size.x / tam.x, ZONA.size.y / tam.y))
	material_humo.set_shader_parameter(&"bocanada", SEGUNDOS_BOCANADA)
	humo.material = material_humo
	add_child(humo)
	material_humo.set_shader_parameter(&"crater", CRATER)
	_brasas()


## Pocas y chiquitas: Tova está lejos.
func _brasas() -> void:
	var brasas: CPUParticles2D = CPUParticles2D.new()
	brasas.name = "Brasas"
	brasas.position = CRATER
	brasas.amount = 7
	brasas.lifetime = 2.2
	brasas.preprocess = 2.2
	brasas.randomness = 0.8
	brasas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	brasas.emission_rect_extents = Vector2(3.0, 0.5)
	brasas.direction = Vector2(0.35, -1.0)
	brasas.spread = 28.0
	brasas.gravity = Vector2(2.0, 1.0)
	brasas.initial_velocity_min = 4.0
	brasas.initial_velocity_max = 9.0
	brasas.scale_amount_min = 0.35
	brasas.scale_amount_max = 0.7
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, COLOR_BRASA)
	degradado.set_color(1, Color(COLOR_BRASA.darkened(0.3), 0.0))
	brasas.color_ramp = degradado
	var suma: CanvasItemMaterial = CanvasItemMaterial.new()
	suma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	brasas.material = suma
	add_child(brasas)
