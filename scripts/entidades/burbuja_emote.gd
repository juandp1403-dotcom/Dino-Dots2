class_name BurbujaEmote
extends RefCounted
## Dibuja y anima burbujas de emoción pixel art (16x16) sobre Jugador y Npc.
## Genera las texturas en memoria para no depender de archivos externos en assets.

const TIPOS_VALIDOS: Array[StringName] = [&"!", &"?", &"...", &"sudor", &"corazon", &"enojo"]
const COLOR_SOMBRA: Color = Color(0.08, 0.06, 0.12, 0.35)

static var _cache: Dictionary[StringName, Texture2D] = {}
static var _cache_sombras: Dictionary[Vector2i, Texture2D] = {}


## Crea (si no existe) una sombra ovalada pixel-art anclada a los pies del nodo.
static func crear_sombra(padre: Node2D, ancho: int = 12, alto: int = 5, offset_y: float = 6.0) -> Sprite2D:
	var existente: Sprite2D = padre.get_node_or_null("Sombra") as Sprite2D
	if existente != null:
		return existente
	var clave: Vector2i = Vector2i(ancho, alto)
	if not _cache_sombras.has(clave):
		var img: Image = Image.create(ancho, alto, false, Image.FORMAT_RGBA8)
		var rx: float = ancho * 0.5
		var ry: float = alto * 0.5
		for y: int in alto:
			for x: int in ancho:
				var dx: float = (x + 0.5 - rx) / rx
				var dy: float = (y + 0.5 - ry) / ry
				if dx * dx + dy * dy <= 1.0:
					img.set_pixel(x, y, COLOR_SOMBRA)
		_cache_sombras[clave] = ImageTexture.create_from_image(img)
	var sombra: Sprite2D = Sprite2D.new()
	sombra.name = "Sombra"
	sombra.texture = _cache_sombras[clave]
	sombra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Primer hijo y en la misma capa que su dueño: se dibuja sobre el fondo y debajo del personaje.
	# (Con z_index -1 quedaba detrás del fondo del mapa y no se veía.)
	sombra.position = Vector2(0.0, offset_y).round()
	padre.add_child(sombra)
	padre.move_child(sombra, 0)
	return sombra


## Muestra y anima una burbuja de emoción en `sprite_emote`. Devuelve el Tween activo.
static func animar(host: Node, sprite_emote: Sprite2D, tipo: StringName, duracion: float = 0.9, tween_previo: Tween = null) -> Tween:
	if tween_previo != null and tween_previo.is_valid():
		tween_previo.kill()
	sprite_emote.texture = obtener_textura(tipo)
	sprite_emote.visible = true
	sprite_emote.position = Vector2(0.0, 4.0)
	sprite_emote.scale = Vector2(0.2, 0.2)
	sprite_emote.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var espera: float = maxf(0.1, duracion - 0.35)
	var tween: Tween = host.create_tween()
	tween.tween_property(sprite_emote, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(sprite_emote, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_property(sprite_emote, "position:y", -2.0, 0.12)
	tween.tween_property(sprite_emote, "scale", Vector2.ONE, 0.08)
	tween.parallel().tween_property(sprite_emote, "position:y", 0.0, 0.08)
	tween.tween_interval(espera)
	tween.tween_property(sprite_emote, "modulate:a", 0.0, 0.15)
	tween.parallel().tween_property(sprite_emote, "position:y", -4.0, 0.15)
	tween.tween_callback(func() -> void: sprite_emote.visible = false)
	return tween


static func obtener_textura(tipo: StringName) -> Texture2D:
	var clave: StringName = tipo if TIPOS_VALIDOS.has(tipo) else &"!"
	if _cache.has(clave):
		return _cache[clave]
	var img: Image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	_dibujar_marco(img)
	match clave:
		&"!":
			_dibujar_exclamacion(img)
		&"?":
			_dibujar_interrogacion(img)
		&"...":
			_dibujar_puntos(img)
		&"sudor":
			_dibujar_sudor(img)
		&"corazon":
			_dibujar_corazon(img)
		&"enojo":
			_dibujar_enojo(img)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_cache[clave] = tex
	return tex


static func _dibujar_marco(img: Image) -> void:
	var borde: Color = Color("#241828")
	var fondo: Color = Color("#FFFDF5")
	var sombra: Color = Color("#DCD6CC")
	for y: int in range(1, 13):
		for x: int in range(1, 15):
			if (x == 1 or x == 14) and (y == 1 or y == 12):
				continue
			img.set_pixel(x, y, fondo)
	# Borde superior e inferior
	for x: int in range(2, 14):
		img.set_pixel(x, 0, borde)
		img.set_pixel(x, 11, sombra)
		img.set_pixel(x, 12, borde)
	# Bordes laterales
	for y: int in range(2, 12):
		img.set_pixel(1, y, borde)
		img.set_pixel(14, y, borde)
	# Esquinas redondeadas
	for p: Vector2i in [Vector2i(1, 1), Vector2i(14, 1), Vector2i(1, 12), Vector2i(14, 12)]:
		img.set_pixel(p.x, p.y, borde)
	# Cola de la burbuja
	img.set_pixel(7, 12, fondo)
	img.set_pixel(8, 12, fondo)
	img.set_pixel(6, 13, borde)
	img.set_pixel(7, 13, fondo)
	img.set_pixel(8, 13, sombra)
	img.set_pixel(9, 13, borde)
	img.set_pixel(7, 14, borde)
	img.set_pixel(8, 14, borde)


static func _dibujar_exclamacion(img: Image) -> void:
	var rojo: Color = Color("#D83028")
	for y: int in range(3, 8):
		img.set_pixel(7, y, rojo)
		img.set_pixel(8, y, rojo)
	for y: int in [9, 10]:
		img.set_pixel(7, y, rojo)
		img.set_pixel(8, y, rojo)


static func _dibujar_interrogacion(img: Image) -> void:
	var azul: Color = Color("#2858C8")
	for p: Vector2i in [
		Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(9, 3),
		Vector2i(5, 4), Vector2i(9, 4),
		Vector2i(9, 5), Vector2i(8, 6), Vector2i(7, 7),
		Vector2i(7, 9), Vector2i(7, 10),
	]:
		img.set_pixel(p.x, p.y, azul)


static func _dibujar_puntos(img: Image) -> void:
	var gris: Color = Color("#484050")
	for cx: int in [4, 7, 10]:
		for dx: int in [0, 1]:
			for dy: int in [0, 1]:
				img.set_pixel(cx + dx, 6 + dy, gris)


static func _dibujar_sudor(img: Image) -> void:
	var celeste: Color = Color("#40A8F0")
	var brillo: Color = Color("#C8F0FF")
	for p: Vector2i in [
		Vector2i(7, 3), Vector2i(8, 3),
		Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4),
		Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5), Vector2i(10, 5),
		Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6), Vector2i(10, 6),
		Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7), Vector2i(10, 7),
		Vector2i(6, 8), Vector2i(7, 8), Vector2i(8, 8), Vector2i(9, 8),
		Vector2i(7, 9), Vector2i(8, 9),
	]:
		img.set_pixel(p.x, p.y, celeste)
	img.set_pixel(6, 5, brillo)
	img.set_pixel(6, 6, brillo)


static func _dibujar_corazon(img: Image) -> void:
	var rosa: Color = Color("#E83868")
	for p: Vector2i in [
		Vector2i(5, 3), Vector2i(6, 3), Vector2i(9, 3), Vector2i(10, 3),
		Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4), Vector2i(11, 4),
		Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5), Vector2i(10, 5), Vector2i(11, 5),
		Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6), Vector2i(10, 6),
		Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7),
		Vector2i(7, 8), Vector2i(8, 8),
	]:
		img.set_pixel(p.x, p.y, rosa)


static func _dibujar_enojo(img: Image) -> void:
	var rojo: Color = Color("#E03828")
	for p: Vector2i in [
		Vector2i(5, 3), Vector2i(6, 4), Vector2i(6, 5), Vector2i(4, 5), Vector2i(5, 5),
		Vector2i(10, 3), Vector2i(9, 4), Vector2i(9, 5), Vector2i(10, 5), Vector2i(11, 5),
		Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(6, 8), Vector2i(5, 9),
		Vector2i(9, 7), Vector2i(10, 7), Vector2i(11, 7), Vector2i(9, 8), Vector2i(10, 9),
	]:
		img.set_pixel(p.x, p.y, rojo)
