class_name BarraExp
extends Control
## Barra de experiencia (GDD 10, Dino-dots 2): fina y azul, bajo la de PS del dino del jugador.
## Se llena animada y, al subir de nivel, vuelve a empezar desde cero.

const COLOR_LLENO: Color = Color("#4890D8")
const COLOR_LUZ: Color = Color("#88C8F0")
const COLOR_VACIO: Color = Color("#4A3826")
const COLOR_BORDE: Color = Color("#2B1D12")
## Segundos que tarda la barra en llenarse entera.
const SEGUNDOS_BARRA_COMPLETA: float = 1.0

var maximo: int = 1
var _valor: float = 0.0


func fijar(actual: int, p_maximo: int) -> void:
	maximo = maxi(1, p_maximo)
	_valor = clampf(actual, 0.0, maximo)
	queue_redraw()


## En el nivel máximo la barra queda vacía.
func fijar_dino(dino: DinoInstancia) -> void:
	if dino.en_nivel_maximo():
		fijar(0, 1)
	else:
		fijar(dino.experiencia, dino.exp_para_subir())


## Anima la barra hasta `actual`. Se puede esperar con await.
func animar_a(actual: int, p_maximo: int) -> void:
	maximo = maxi(1, p_maximo)
	var diferencia: float = absf(actual - _valor)
	if diferencia < 0.5 or not is_inside_tree():
		fijar(actual, p_maximo)
		return
	var duracion: float = clampf(diferencia / maximo * SEGUNDOS_BARRA_COMPLETA, 0.15, SEGUNDOS_BARRA_COMPLETA)
	var tween: Tween = create_tween()
	tween.tween_method(_al_animar, _valor, float(actual), duracion)
	await tween.finished
	fijar(actual, p_maximo)


func _al_animar(valor: float) -> void:
	_valor = valor
	queue_redraw()


func _draw() -> void:
	var izquierda: float = BarraPS.dibujar_placa(self, "EXP", size.y) if size.y >= 7.0 else 0.0
	var caja: Rect2 = Rect2(izquierda, 0, size.x - izquierda, size.y)
	draw_rect(caja, COLOR_BORDE)
	var interior: Rect2 = caja.grow(-1)
	draw_rect(interior, COLOR_VACIO)
	var ancho: float = roundf(interior.size.x * clampf(_valor / maximo, 0.0, 1.0))
	if ancho <= 0.0:
		return
	draw_rect(Rect2(interior.position, Vector2(ancho, interior.size.y)), COLOR_LLENO)
	draw_rect(Rect2(interior.position, Vector2(ancho, 1)), COLOR_LUZ)
