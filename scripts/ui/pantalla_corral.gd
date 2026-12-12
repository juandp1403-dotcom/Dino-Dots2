class_name PantallaCorral
extends CanvasLayer
## El corral de Rufina (objetos.md, Redes): dejar dinos del equipo y sacar los que están guardados.
## Uso:  var corral: PantallaCorral = PantallaCorral.new(); add_child(corral)
##       await corral.abrir(); corral.queue_free()

const OPCIONES: PackedStringArray = ["DEJAR", "SACAR", "SALIR"]
const TEXTO_QUE_HACER: String = "El corral de Rufina. ¿Qué quieres hacer?"
const TEXTO_DEJAR: String = "¿Qué dino dejas en el corral?"
const TEXTO_SACAR: String = "¿Qué dino te llevas?"
const TEXTO_UNO_AL_MENOS: String = "Necesitas al menos un dino en tu equipo."
const TEXTO_VACIO: String = "El corral está vacío."
const TEXTO_EQUIPO_LLENO: String = "Tu equipo ya tiene 6 dinos. Deja uno primero."
const TEXTO_DEJADO: String = "%s se queda en el corral."
const TEXTO_SACADO: String = "¡%s vuelve a tu equipo!"
const RECT_LISTA: Rect2 = Rect2(40, 8, 160, 118)
const FILAS_VISIBLES: int = 8

## Para las pruebas: la lista del corral abierta (o null).
var lista: MenuOpciones = null


func _ready() -> void:
	layer = 14


func abrir() -> void:
	while true:
		var eleccion: int = await Dialogo.preguntar(TEXTO_QUE_HACER, OPCIONES)
		match eleccion:
			0:
				await _dejar()
			1:
				await _sacar()
			_:
				return


func _dejar() -> void:
	var pantalla: PantallaEquipo = PantallaEquipo.new()
	add_child(pantalla)
	pantalla.configurar(EstadoJuego.equipo)
	var indice: int = await pantalla.elegir(TEXTO_DEJAR)
	if indice >= 0:
		var nombre: String = EstadoJuego.equipo[indice].nombre_mayusculas()
		if EstadoJuego.dejar_en_corral(indice):
			await pantalla.avisar(TEXTO_DEJADO % nombre)
		else:
			await pantalla.avisar(TEXTO_UNO_AL_MENOS)
	pantalla.queue_free()


func _sacar() -> void:
	if EstadoJuego.corral.is_empty():
		await Dialogo.decir(TEXTO_VACIO)
		return
	if EstadoJuego.equipo_lleno():
		await Dialogo.decir(TEXTO_EQUIPO_LLENO)
		return
	var panel: Panel = Panel.new()
	panel.position = RECT_LISTA.position
	panel.size = RECT_LISTA.size
	add_child(panel)
	lista = MenuOpciones.new()
	lista.position = Vector2(6, 6)
	lista.ancho_columna = RECT_LISTA.size.x - 12
	lista.filas_visibles = FILAS_VISIBLES
	panel.add_child(lista)
	var nombres: PackedStringArray = []
	for dino: DinoInstancia in EstadoJuego.corral:
		nombres.append("%s  Nv.%d" % [dino.nombre_mayusculas(), dino.nivel])
	lista.configurar(nombres, 1)
	var indice: int = await lista.elegir()
	panel.queue_free()
	lista = null
	if indice >= 0:
		var nombre: String = EstadoJuego.corral[indice].nombre_mayusculas()
		if EstadoJuego.sacar_del_corral(indice):
			Sonido.efecto(&"se_une")
			await Dialogo.decir(TEXTO_SACADO % nombre)
