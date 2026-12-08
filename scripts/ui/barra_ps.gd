class_name BarraPS
extends Control
## Barra de PS (GDD 6.1): verde > 50 %, amarilla > 20 %, roja ≤ 20 %. Baja o sube animada.

signal valor_mostrado(ps: int)

const COLOR_VERDE: Color = Color("#58A048")
const COLOR_AMARILLO: Color = Color("#E0B030")
const COLOR_ROJO: Color = Color("#C83C28")
const COLOR_VACIO: Color = Color("#4A3826")
const COLOR_BORDE: Color = Color("#2B1D12")
const COLOR_PLACA: Color = Color("#3A2414")
const COLOR_LETRA: Color = Color("#F0C860")
## Letras de 3×5 de la placa (interfaz.md 3: la etiqueta PS pegada a la barra, como en la GBA).
const LETRAS: Dictionary[String, PackedStringArray] = {
	"P": ["111", "101", "111", "100", "100"],
	"S": ["111", "100", "111", "001", "111"],
	"E": ["111", "100", "110", "100", "111"],
	"X": ["101", "101", "010", "101", "101"],
}
const UMBRAL_VERDE: float = 0.5
const UMBRAL_AMARILLO: float = 0.2
## Segundos que tarda la barra en recorrer el 100 %.
const SEGUNDOS_BARRA_COMPLETA: float = 1.2

## Texto de la placa a la izquierda de la barra; vacío, sin placa.
@export var placa: String = "PS"
var maximo: int = 1
var _valor: float = 1.0


func fijar(actual: int, p_maximo: int) -> void:
	maximo = maxi(1, p_maximo)
	_valor = actual
	valor_mostrado.emit(actual)
	queue_redraw()


## Anima la barra hasta `actual`. Se puede esperar con await.
func animar_a(actual: int, p_maximo: int) -> void:
	maximo = maxi(1, p_maximo)
	var diferencia: float = absf(actual - _valor)
	if diferencia < 0.5:
		fijar(actual, p_maximo)
		return
	var duracion: float = clampf(diferencia / maximo * SEGUNDOS_BARRA_COMPLETA, 0.15, SEGUNDOS_BARRA_COMPLETA)
	var tween: Tween = create_tween()
	tween.tween_method(_al_animar, _valor, float(actual), duracion)
	await tween.finished
	fijar(actual, p_maximo)


func _al_animar(valor: float) -> void:
	_valor = valor
	valor_mostrado.emit(roundi(valor))
	queue_redraw()


static func color_para(fraccion: float) -> Color:
	if fraccion > UMBRAL_VERDE:
		return COLOR_VERDE
	if fraccion > UMBRAL_AMARILLO:
		return COLOR_AMARILLO
	return COLOR_ROJO


## Dibuja la placa oscura con letras de 3×5 y devuelve su ancho.
static func dibujar_placa(lienzo: CanvasItem, texto: String, alto: float) -> float:
	if texto.is_empty():
		return 0.0
	var ancho: float = 4.0 * texto.length() + 3.0
	lienzo.draw_rect(Rect2(0, 0, ancho, alto), COLOR_BORDE)
	lienzo.draw_rect(Rect2(1, 1, ancho - 2, alto - 2), COLOR_PLACA)
	var arriba: float = floorf((alto - 5.0) / 2.0)
	for i: int in texto.length():
		var filas: PackedStringArray = LETRAS.get(texto[i], PackedStringArray())
		for y: int in filas.size():
			for x: int in 3:
				if filas[y][x] == "1":
					lienzo.draw_rect(Rect2(2 + i * 4 + x, arriba + y, 1, 1), COLOR_LETRA)
	return ancho - 1.0   # la barra comparte el borde con la placa


## La barra con borde, fondo y el relleno con luz arriba y sombra abajo.
static func dibujar_barra(lienzo: CanvasItem, caja: Rect2, fraccion: float, color: Color) -> void:
	lienzo.draw_rect(caja, COLOR_BORDE)
	var interior: Rect2 = caja.grow(-1)
	lienzo.draw_rect(interior, COLOR_VACIO)
	lienzo.draw_rect(Rect2(interior.position, Vector2(interior.size.x, 1)), COLOR_VACIO.darkened(0.3))
	var ancho: float = ceilf(interior.size.x * fraccion) if fraccion > 0.0 else 0.0
	if ancho <= 0.0:
		return
	var lleno: Rect2 = Rect2(interior.position, Vector2(ancho, interior.size.y))
	lienzo.draw_rect(lleno, color)
	if lleno.size.y >= 3.0:
		lienzo.draw_rect(Rect2(lleno.position, Vector2(ancho, 1)), color.lightened(0.4))
		lienzo.draw_rect(Rect2(lleno.position + Vector2(0, lleno.size.y - 1), Vector2(ancho, 1)), color.darkened(0.25))


func _draw() -> void:
	var fraccion: float = clampf(_valor / maximo, 0.0, 1.0)
	var izquierda: float = dibujar_placa(self, placa, size.y)
	dibujar_barra(self, Rect2(izquierda, 0, size.x - izquierda, size.y), fraccion if _valor > 0.0 else 0.0,
			color_para(fraccion))
