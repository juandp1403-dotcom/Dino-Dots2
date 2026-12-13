class_name TexturaHD
extends RefCounted
## Imágenes en alta resolución. El juego mide 240×160 pero se dibuja a 960×640 (×4, `canvas_items`):
## los dinos, los retratos de combate y los personajes de las cinemáticas tienen una versión con
## ESCALA píxeles reales por píxel del juego en `assets/sprites_hd/`, con la misma ruta que la normal
## en `assets/sprites/`. La textura que devuelve mide su tamaño lógico (el de la normal), así que el
## código mide en píxeles del juego como siempre; la meta "escala" dice cuántos reales lleva cada uno.

const ESCALA: int = 4
const NORMAL: String = "res://assets/sprites/"
const HD: String = "res://assets/sprites_hd/"

static var _cargadas: Dictionary[String, Texture2D] = {}


## La versión HD de `ruta` si la hay; si no, la normal (o null si tampoco existe).
static func cargar(ruta: String) -> Texture2D:
	if _cargadas.has(ruta):
		return _cargadas[ruta]
	var textura: Texture2D = null
	var ruta_hd: String = ruta.replace(NORMAL, HD)
	if ruta_hd != ruta and ResourceLoader.exists(ruta_hd):
		var imagen: Image = (load(ruta_hd) as Texture2D).get_image()
		if imagen.is_compressed():
			imagen.decompress()
		imagen.generate_mipmaps()
		var hd: ImageTexture = ImageTexture.create_from_image(imagen)
		hd.set_size_override(imagen.get_size() / ESCALA)
		hd.set_meta(&"escala", ESCALA)
		hd.set_meta(&"ruta", ruta)
		textura = hd
	elif ResourceLoader.exists(ruta):
		textura = load(ruta)
	_cargadas[ruta] = textura
	return textura


## El filtro que pide la textura del nodo: con mipmaps si es HD (nítida a tamaño real y sin parpadeo
## achicada), el de siempre si no. En un Sprite2D sigue valiendo cuando cambia de textura (p. ej. a sus poses).
static func filtrar(nodo: CanvasItem) -> void:
	_aplicar_filtro(nodo)
	if nodo is Sprite2D and not nodo.has_meta(&"filtro_hd"):
		nodo.set_meta(&"filtro_hd", true)
		(nodo as Sprite2D).texture_changed.connect(_aplicar_filtro.bind(nodo))


static func _aplicar_filtro(nodo: CanvasItem) -> void:
	var textura: Texture2D = nodo.get(&"texture")
	nodo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if escala_de(textura) > 1.0 else CanvasItem.TEXTURE_FILTER_PARENT_NODE


## El Sprite2D muestra siempre la versión HD de su textura, si la hay: ahora y cada vez que se la cambien
## (una escena que le pone otra hoja, las poses). Las hojas HD miden lo mismo en el juego, así que
## hframes/vframes/frame siguen igual.
static func usar_hd(sprite: Sprite2D) -> void:
	_poner_hd(sprite)
	if not sprite.has_meta(&"usa_hd"):
		sprite.set_meta(&"usa_hd", true)
		sprite.texture_changed.connect(_poner_hd.bind(sprite))
	filtrar(sprite)


static func _poner_hd(sprite: Sprite2D) -> void:
	var textura: Texture2D = sprite.texture
	if textura == null or escala_de(textura) > 1.0 or textura.resource_path.is_empty():
		return
	var hd: Texture2D = cargar(textura.resource_path)
	if escala_de(hd) > 1.0:
		sprite.texture = hd


## La ruta de la imagen normal de la que salió la textura (la HD no tiene `resource_path`).
static func ruta_de(textura: Texture2D) -> String:
	if textura == null:
		return ""
	return String(textura.get_meta(&"ruta")) if textura.has_meta(&"ruta") else textura.resource_path


## Píxeles reales por píxel del juego (1 si no es HD).
static func escala_de(textura: Texture2D) -> float:
	return float(textura.get_meta(&"escala")) if textura != null and textura.has_meta(&"escala") else 1.0
