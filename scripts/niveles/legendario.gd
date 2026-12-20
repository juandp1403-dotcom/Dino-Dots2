class_name Legendario
extends Node2D
## Un legendario en su santuario (mundo.md 5): se ve en el mapa, grande, respirando despacio. Al hablarle ruge
## y lucha como salvaje a nivel 30 (se puede huir y lanzar redes). Atrapado, no vuelve (bandera
## `legendario_<id>_atrapado`). Si se debilita, se va y vuelve a aparecer la próxima vez que se entra al mapa: así
## no se pierde para siempre. Si el jugador huye, se queda donde está.

const NIVEL: int = 30
const RUTA_DINO: String = "res://assets/sprites/dinos/%s.png"
const TEXTO_RUGE: String = "¡%s ruge!"
const TEXTO_SE_VA: String = "%s se aleja, herido… Volverá a su sitio cuando vuelvas."
const TEXTO_ATRAPADO: String = "El santuario queda en silencio."

var especie: StringName
## Lo que se ve (o se cuenta) antes de que despierte.
var presentacion: Array = []
var cuerpo: Sprite2D
var _toques: Array[Interactuable] = []


static func bandera_de(id: StringName) -> StringName:
	return StringName("legendario_%s_atrapado" % id)


## Pone a `id` con los pies en `pie` (píxeles del mapa) y se le habla desde las `casillas` que ocupa (deben ser
## muro en el mapa). No pone nada si ya se atrapó.
static func poner(nivel: NivelDD2, id: StringName, pie: Vector2, casillas: Array[Vector2i], mirar_derecha: bool = false,
		textos: Array = []) -> Legendario:
	if EstadoJuego.bandera(bandera_de(id)):
		return null
	var legendario: Legendario = Legendario.new()
	legendario.name = "Legendario"
	legendario.especie = id
	legendario.presentacion = textos
	legendario.position = pie
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = TexturaHD.cargar(RUTA_DINO % id)
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2.0, -sprite.texture.get_height())
	sprite.flip_h = mirar_derecha
	TexturaHD.filtrar(sprite)
	legendario.cuerpo = sprite
	legendario.add_child(sprite)
	nivel.get_node("Entidades").add_child(legendario)
	for casilla: Vector2i in casillas:
		var toque: Interactuable = nivel._interactuable_en(casilla, "Legendario_%d_%d" % [casilla.x, casilla.y])
		toque.accion = func(_j: Node) -> void: await legendario.despertar(nivel)
		legendario._toques.append(toque)
	legendario._respirar()
	return legendario


## Respira despacio: el cuerpo se estira un poco hacia arriba desde los pies.
func _respirar() -> void:
	var respira: Tween = create_tween().set_loops()
	respira.tween_property(cuerpo, "scale", Vector2(1.0, 1.025), 1.4).set_trans(Tween.TRANS_SINE)
	respira.tween_property(cuerpo, "scale", Vector2.ONE, 1.4).set_trans(Tween.TRANS_SINE)


func despertar(nivel: NivelDD2) -> void:
	var jugador: Jugador = nivel.jugador
	jugador.bloqueado = true
	if not presentacion.is_empty():
		await Dialogo.decir(presentacion)
	var nombre: String = Catalogo.obtener_especie(especie).nombre.to_upper()
	Sonido.grito(especie)
	var sacude: Tween = create_tween()
	for i: int in 8:
		sacude.tween_property(cuerpo, "position:x", 2.0 if i % 2 == 0 else -2.0, 0.05)
	sacude.tween_property(cuerpo, "position:x", 0.0, 0.05)
	await jugador.sorprenderse()
	await Dialogo.decir(TEXTO_RUGE % nombre)
	var resultado: int = await nivel.combate_salvaje(EstadoJuego.crear_dino(especie, NIVEL))
	match resultado:
		MotorCombate.Resultado.CAPTURA:
			EstadoJuego.poner_bandera(bandera_de(especie))
			await _irse()
			await Dialogo.decir(TEXTO_ATRAPADO)
		MotorCombate.Resultado.VICTORIA:
			await _irse()
			await Dialogo.decir(TEXTO_SE_VA % nombre)
	if resultado != MotorCombate.Resultado.DERROTA:
		jugador.bloqueado = false


func _irse() -> void:
	for toque: Interactuable in _toques:
		toque.queue_free()
	_toques.clear()
	var funde: Tween = create_tween()
	funde.tween_property(self, "modulate:a", 0.0, 0.6)
	await funde.finished
	visible = false
