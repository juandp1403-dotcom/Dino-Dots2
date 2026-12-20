class_name NivelEspejismo
extends NivelVolcan
## Base de los mapas de Pueblo Espejismo (mundo.md 13; historia.md, capítulo 6): dentro de la cueva de rocas que
## brillan. Música y fondo de combate de Espejismo, la atmósfera de cueva y el brillo de las gemas, que late.

const ROJO: Color = Color(1.0, 0.28, 0.32, 0.7)
const AZUL: Color = Color(0.35, 0.62, 1.0, 0.7)
const VERDE: Color = Color(0.3, 1.0, 0.5, 0.65)
const MORADO: Color = Color(0.78, 0.42, 1.0, 0.7)
const BLANCO: Color = Color(1.0, 0.95, 1.0, 0.8)


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.CUEVA


func _zona() -> String:
	return "espejismo"


func _escenario_combate() -> String:
	return "espejismo"


## Un resplandor aditivo de su color en cada gema ([posición en píxeles del mapa, color]), que late despacio y a
## destiempo de las demás. Van dentro de `capa` (o justo encima del dibujo del mapa).
func poner_gemas(gemas: Array[Array], capa: Node2D = null) -> Array[Sprite2D]:
	var mezcla: CanvasItemMaterial = CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var brillos: Array[Sprite2D] = []
	for gema: Array in gemas:
		var color: Color = gema[1]
		var degradado: Gradient = Gradient.new()
		degradado.set_color(0, color)
		degradado.set_color(1, Color(color, 0.0))
		var textura: GradientTexture2D = GradientTexture2D.new()
		textura.gradient = degradado
		textura.fill = GradientTexture2D.FILL_RADIAL
		textura.fill_from = Vector2(0.5, 0.5)
		textura.fill_to = Vector2(1.0, 0.5)
		textura.width = 28
		textura.height = 28
		var brillo: Sprite2D = Sprite2D.new()
		brillo.texture = textura
		brillo.material = mezcla
		brillo.position = gema[0]
		brillo.modulate.a = rng.randf_range(0.3, 1.0)
		if capa != null:
			capa.add_child(brillo)
		else:
			_sobre_el_fondo(brillo)
		brillos.append(brillo)
		var late: Tween = brillo.create_tween().set_loops()
		late.tween_property(brillo, "modulate:a", 0.25, rng.randf_range(1.2, 2.4)).set_trans(Tween.TRANS_SINE)
		late.tween_property(brillo, "modulate:a", 1.0, rng.randf_range(1.2, 2.4)).set_trans(Tween.TRANS_SINE)
	return brillos
