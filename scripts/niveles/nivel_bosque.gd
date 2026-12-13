class_name NivelBosque
extends NivelDD2
## Base de los mapas del bosque (mundo.md 9; historia.md, capítulo 2): la música y el fondo de combate del
## bosque, polen dorado y hojas que caen con el viento entre los árboles gigantes.

var atmosfera: AtmosferaNivel


func _ready() -> void:
	super()
	atmosfera = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.BOSQUE, Rect2(Vector2.ZERO, Vector2(480, 320)))


func _zona() -> String:
	return "bosque"


func _escenario_combate() -> String:
	return "bosque"
