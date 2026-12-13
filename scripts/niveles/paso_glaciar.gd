class_name PasoGlaciar
extends NivelDD2
## Base de los 3 mapas del Paso del Glaciar (mundo.md 8.3; historia.md, escena 9): la cueva helada que lleva
## de Colmillo Blanco al bosque. Luz fría de cueva, destellos de escarcha en el aire, el fondo de combate del
## glaciar, salvajes de 8 a 10 en la escarcha y objetos dentro de cráneos humanos en el suelo.

## Destellos de escarcha que brillan y se apagan por toda la cueva.
const DESTELLOS: int = 22
const COLOR_DESTELLO: Color = Color(0.85, 0.95, 1.6)


func _ready() -> void:
	super()
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	atmosfera.sombras_nubes = false
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.CUEVA, Rect2(Vector2.ZERO, Vector2(480, 320)))
	Sonido.ambiente(_ambiente())
	for craneo: Array in _craneos():
		poner_craneo(craneo[0], craneo[1], craneo[2], craneo.size() > 3 and bool(craneo[3]))
	_destellos()


func _escenario_combate() -> String:
	return "glaciar"


## El ruido de fondo: el eco del hielo (el último mapa, agua que corre).
func _ambiente() -> StringName:
	return &"cueva_cristal"


## Objetos del suelo de este mapa: [casilla, objeto, bandera(, dibujado)] (NivelDD2.poner_craneo).
func _craneos() -> Array:
	return []


## Puntitos de luz que aparecen, brillan y se apagan sin moverse apenas: el hielo de las paredes reflejando.
func _destellos() -> void:
	var destellos: CPUParticles2D = CPUParticles2D.new()
	destellos.name = "Destellos"
	destellos.texture = EscenaViva.textura_punto()
	destellos.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	destellos.position = Vector2(240, 150)
	destellos.amount = DESTELLOS
	destellos.lifetime = 2.4
	destellos.preprocess = 2.4
	destellos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	destellos.emission_rect_extents = Vector2(220, 140)
	destellos.direction = Vector2.DOWN
	destellos.spread = 180.0
	destellos.initial_velocity_min = 0.0
	destellos.initial_velocity_max = 2.0
	destellos.gravity = Vector2.ZERO
	destellos.scale_amount_min = 0.12
	destellos.scale_amount_max = 0.24
	var brilla: Curve = Curve.new()
	brilla.add_point(Vector2(0.0, 0.0))
	brilla.add_point(Vector2(0.5, 1.0))
	brilla.add_point(Vector2(1.0, 0.0))
	destellos.scale_amount_curve = brilla
	destellos.color = COLOR_DESTELLO
	destellos.z_index = 3
	var aditivo: CanvasItemMaterial = CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	destellos.material = aditivo
	add_child(destellos)
