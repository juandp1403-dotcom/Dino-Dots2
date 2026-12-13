class_name LetraChica
extends RefCounted
## La letra chica (assets/fuentes/dino_pixel_chica.fnt, de tests/herramientas/generar_fuente_chica.py): para los
## textos secundarios (notas de la Dinorecorder, huesos de tipo, ayudas de teclas). Está dibujada a su tamaño
## (mayúsculas de 6 píxeles, línea de 9): encoger la letra normal al 75 % la deformaba en pantalla completa.

const FUENTE: FontFile = preload("res://assets/fuentes/dino_pixel_chica.fnt")
const TAMANO: int = 10
const ALTO_LINEA: float = 9.0


## Pone la letra chica a una etiqueta (conserva sus colores y su variación del tema).
static func aplicar(etiqueta: Control) -> void:
	etiqueta.add_theme_font_override(&"font", FUENTE)
	etiqueta.add_theme_font_size_override(&"font_size", TAMANO)


## Lo que mide un texto en letra chica.
static func ancho(texto: String) -> float:
	return FUENTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANO).x
