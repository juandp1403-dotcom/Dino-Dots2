class_name NivelVolcan
extends NivelBosque
## Base de los mapas de los volcanes (mundo.md 12; historia.md, capítulo 5): la música de los volcanes, la ceniza
## que cae y las brasas que suben (AtmosferaNivel.Bioma.VOLCAN) y el fondo de combate de la ceniza. La gente se
## preocupa mucho por su aspecto y va con poca ropa. Las fumarolas echan vapor y las grietas de lava laten.

## El vapor sale de cada fumarola: bocanadas grises que suben y se deshacen.
const COLOR_VAPOR: Color = Color(0.86, 0.86, 0.84, 0.55)
## La lava de las grietas: un resplandor que sube y baja despacio.
const COLOR_LAVA: Color = Color(1.0, 0.4, 0.12, 0.7)

## Las pozas de las Termas (abiertas) y de Ciudad Ceniza curan al equipo (mundo.md 12, lugares donde se cura).
const TEXTO_BANO_PREGUNTA: String = "El agua humea. ¿Te das un baño con tus dinos?"
const TEXTOS_BANO: Array[String] = ["Te metes despacio en el agua caliente…", "¡Ahhh! Tus dinos salen como nuevos."]
const SI_NO_BANO: PackedStringArray = ["SÍ", "NO"]


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.VOLCAN


func _zona() -> String:
	return "volcanes"


func _escenario_combate() -> String:
	return "ceniza"


## Prepara a un entrenador de paso: `datos` = [bandera, equipo, textos]. Reta al verte pasar.
func preparar_entrenador(npc: Npc, datos: Array) -> void:
	npc.accion = func(_j: Node) -> void:
		await luchar_entrenador(npc, datos[0], datos[1], datos[2])
	vigilar(npc, datos[0])


## Vapor que sube de cada boca (en píxeles del mapa), por encima del dibujo y de quien pase por detrás.
func poner_fumarolas(bocas: Array[Vector2]) -> Array[CPUParticles2D]:
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color(COLOR_VAPOR, 0.0))
	degradado.add_point(0.2, COLOR_VAPOR)
	degradado.set_color(degradado.get_point_count() - 1, Color(COLOR_VAPOR, 0.0))
	var vapores: Array[CPUParticles2D] = []
	for boca: Vector2 in bocas:
		var vapor: CPUParticles2D = CPUParticles2D.new()
		vapor.position = boca
		vapor.z_index = 2
		vapor.amount = 14
		vapor.lifetime = 2.6
		vapor.preprocess = 2.6
		vapor.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		vapor.emission_sphere_radius = 2.0
		vapor.direction = Vector2(0.15, -1.0)
		vapor.spread = 12.0
		vapor.gravity = Vector2(1.5, -4.0)
		vapor.initial_velocity_min = 8.0
		vapor.initial_velocity_max = 14.0
		vapor.scale_amount_min = 2.0
		vapor.scale_amount_max = 3.5
		var crece: Curve = Curve.new()
		crece.add_point(Vector2(0.0, 0.5))
		crece.add_point(Vector2(1.0, 2.2))
		vapor.scale_amount_curve = crece
		vapor.color_ramp = degradado
		add_child(vapor)
		vapores.append(vapor)
	return vapores


## Un resplandor aditivo en cada grieta de lava que late a su ritmo.
func poner_lava(grietas: Array[Vector2]) -> Array[Sprite2D]:
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, COLOR_LAVA)
	degradado.set_color(1, Color(COLOR_LAVA, 0.0))
	var textura: GradientTexture2D = GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 40
	textura.height = 24
	var mezcla: CanvasItemMaterial = CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var brillos: Array[Sprite2D] = []
	for grieta: Vector2 in grietas:
		var brillo: Sprite2D = Sprite2D.new()
		brillo.texture = textura
		brillo.material = mezcla
		brillo.position = grieta
		_sobre_el_fondo(brillo)
		brillos.append(brillo)
		var late: Tween = create_tween().set_loops()
		late.tween_property(brillo, "modulate:a", 0.35, rng.randf_range(0.9, 1.4)).set_trans(Tween.TRANS_SINE)
		late.tween_property(brillo, "modulate:a", 1.0, rng.randf_range(0.9, 1.4)).set_trans(Tween.TRANS_SINE)
	return brillos


## Justo encima del dibujo del mapa y debajo de la gente.
func _sobre_el_fondo(nodo: Node2D) -> void:
	var fondo: Node2D = get_node_or_null(^"Fondo") as Node2D
	if fondo == null:
		add_child(nodo)
		return
	nodo.z_index = fondo.z_index
	fondo.add_sibling(nodo)


## Cada casilla de agua de una poza se puede mirar para bañarse.
func poner_banos(casillas: Array) -> void:
	for casilla: Vector2i in casillas:
		var bano: Interactuable = _interactuable_en(casilla, "Bano_%d_%d" % [casilla.x, casilla.y])
		bano.accion = func(_j: Node) -> void: await banarse()


## Bañarse cura al equipo (PS, PA y estados), como Rufina.
func banarse() -> void:
	if await Dialogo.preguntar(TEXTO_BANO_PREGUNTA, SI_NO_BANO) != 0:
		return
	await Dialogo.decir(TEXTOS_BANO[0])
	var curacion: Curacion = Curacion.new()
	add_child(curacion)
	await curacion.curar()
	curacion.queue_free()
	await Dialogo.decir(TEXTOS_BANO[1])
