class_name MenuPausa
extends CanvasLayer
## Menú de pausa (GDD 12.7): DINOS · MOCHILA · DINORECORDER · TIPOS · GUARDAR · SALIR (al título).
## DINORECORDER sale cuando Farmsworth ya la entregó (con el inicial: BANDERA_BOLSA_ABIERTA).
## Se abre con `menu` y se cierra con `cancelar` o `menu`.
## Uso:  var menu: MenuPausa = ESCENA.instantiate(); add_child(menu); await menu.abrir()

const ESCENA_TITULO: String = "res://scenes/ui/titulo.tscn"

enum Opcion { DINOS, MOCHILA, DINORECORDER, TIPOS, GUARDAR, SALIR, CERRAR }
const OPCIONES: PackedStringArray = ["DINOS", "MOCHILA", "DINORECORDER", "TIPOS", "GUARDAR", "SALIR", "CERRAR"]
const AYUDAS: PackedStringArray = [
	"Mira a tu equipo y cambia su orden.",
	"Revisa tus objetos y úsalos.",
	"Los dinos que has visto y capturado.",
	"Qué tipo vence a cuál.",
	"Guarda tu avance.",
	"Vuelve a la pantalla de inicio.",
	"Cierra este menú y sigue jugando.",
]
const SI_NO: PackedStringArray = ["SÍ", "NO"]
const OPCIONES_DINO: PackedStringArray = ["DATOS", "MOVER", "VOLVER"]
## Con un dino que vuela (Vuelo.puede_volar), su submenú tiene VOLAR (GDD 6.3.8).
const OPCIONES_DINO_VOLADOR: PackedStringArray = ["DATOS", "VOLAR", "MOVER", "VOLVER"]
const TEXTO_EQUIPO: String = "Elige un dino. El primero sale primero al combate."
const TEXTO_MOVER: String = "¿Con qué dino cambias de lugar a %s?"
const TEXTO_UN_SOLO_DINO: String = "Solo tienes un dino."
const TEXTO_ELEGIR_OBJETIVO: String = "¿En qué dino usarás %s?"
## Cuadros en que se ignora `menu` tras abrir (la misma pulsación lo abrió).
const CUADROS_DE_GRACIA: int = 1

var _panel: Panel
var _menu: MenuOpciones
var _ayuda: Label
var _caja_ayuda: Panel
var _cuadro_apertura: int = 0
var _menu_activo: MenuOpciones = null
## Para las pruebas: la pantalla del equipo abierta (o null).
var pantalla_equipo: PantallaEquipo = null
## Para las pruebas: la mochila abierta (o null).
var mochila: PantallaMochila = null
## El lugar del Mapa elegido con VOLAR (&"" si no): el menú se cierra y el nivel hace el vuelo.
var destino_vuelo: StringName = &""
## Para las pruebas: el Mapa abierto (o null).
var mapa: PantallaMapa = null
## Para las pruebas: la Dinorecorder abierta (o null).
var dinorecorder: PantallaDinorecorder = null
## Las opciones que se ven (Opcion), en orden.
var _opciones: Array[int] = []


func _ready() -> void:
	layer = 15
	var textos: PackedStringArray = []
	for opcion: int in Opcion.size():
		if opcion == Opcion.DINORECORDER and not EstadoJuego.bandera(EstadoJuego.BANDERA_BOLSA_ABIERTA):
			continue
		_opciones.append(opcion)
		textos.append(OPCIONES[opcion])
	_panel = _crear_panel(self, Rect2(141, 4, 95, textos.size() * 13 + 10))
	_panel.theme_type_variation = &"Marco"
	_menu = MenuOpciones.new()
	_menu.position = Vector2(6, 5)
	_menu.ancho_columna = 83.0
	_panel.add_child(_menu)
	_menu.configurar(textos, 1)
	_menu.seleccion_cambiada.connect(func(i: int) -> void: _ayuda.text = AYUDAS[_opciones[i]])
	_caja_ayuda = _crear_panel(self, Rect2(0, 124, 240, 36))
	_ayuda = _crear_etiqueta(_caja_ayuda, "", Vector2(8, 6))
	_ayuda.size = Vector2(224, 26)
	_ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var placa: Panel = _crear_panel(self, Rect2(4, 4, 96, 20))
	placa.theme_type_variation = &"Tablon"
	var nombre_lbl: Label = _crear_etiqueta(placa, EstadoJuego.nombre_visible(), Vector2(6, 3))
	nombre_lbl.theme_type_variation = &"TextoTabla"
	var monedas_lbl: Label = _crear_etiqueta(placa, "%d M" % EstadoJuego.monedas, Vector2(54, 3))
	monedas_lbl.size = Vector2(36, 14)
	monedas_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	monedas_lbl.theme_type_variation = &"NivelTabla"


## Muestra el menú hasta que el jugador lo cierra.
func abrir() -> void:
	_cuadro_apertura = Engine.get_process_frames()
	while true:
		_menu_activo = _menu
		var eleccion: int = await _menu.elegir()
		_menu_activo = null
		match _opciones[eleccion] if eleccion >= 0 else Opcion.CERRAR:
			Opcion.DINOS:
				await _ver_dinos()
				if destino_vuelo != &"":
					return
			Opcion.MOCHILA:
				await _ver_mochila()
			Opcion.DINORECORDER:
				await _ver_dinorecorder()
			Opcion.TIPOS:
				await _ver_tipos()
			Opcion.GUARDAR:
				await _guardar()
			Opcion.SALIR:
				if await _salir_al_titulo():
					return
			_:
				return


func _process(_delta: float) -> void:
	# `menu` cierra el menú principal igual que `cancelar`.
	if _menu_activo == _menu and Input.is_action_just_pressed(&"menu") \
			and Engine.get_process_frames() > _cuadro_apertura + CUADROS_DE_GRACIA:
		_menu.cancelar()


# ------------------------------------------------------------------ DINOS

func _ver_dinos() -> void:
	if EstadoJuego.equipo.is_empty():
		await Dialogo.decir("Todavía no tienes ningún dino.")
		return
	pantalla_equipo = PantallaEquipo.new()
	add_child(pantalla_equipo)
	pantalla_equipo.configurar(EstadoJuego.equipo)
	while true:
		var indice: int = await pantalla_equipo.elegir(TEXTO_EQUIPO)
		if indice < 0:
			break
		var opciones: PackedStringArray = OPCIONES_DINO_VOLADOR if Vuelo.puede_volar(EstadoJuego.equipo[indice]) else OPCIONES_DINO
		var opcion: int = await pantalla_equipo.elegir_opcion(opciones)
		match opciones[opcion] if opcion >= 0 else "VOLVER":
			"DATOS":
				await pantalla_equipo.ver_datos(indice)
			"MOVER":
				await _mover_dino(indice)
			"VOLAR":
				await _volar(indice)
				if destino_vuelo != &"":
					break
	pantalla_equipo.queue_free()
	pantalla_equipo = null


## VOLAR (GDD 6.3.8): con la habilidad, fuera de interiores y en tierra, el Mapa elige a dónde.
func _volar(indice: int) -> void:
	var dino: DinoInstancia = EstadoJuego.equipo[indice]
	var motivo: String = Vuelo.impedimento(get_parent())
	if motivo == "" and dino.esta_debilitado():
		motivo = "%s está debilitado. Así no puede volar." % dino.nombre_mayusculas()
	if motivo != "":
		await pantalla_equipo.avisar(motivo)
		return
	pantalla_equipo.visible = false
	mapa = PantallaMapa.new()
	add_child(mapa)
	destino_vuelo = await mapa.elegir_destino()
	mapa.queue_free()
	mapa = null
	pantalla_equipo.visible = true


## MOVER (GDD 6.2): cambia de lugar dos dinos del equipo. El primero sale primero al combate.
func _mover_dino(origen: int) -> void:
	if EstadoJuego.equipo.size() < 2:
		await pantalla_equipo.avisar(TEXTO_UN_SOLO_DINO)
		return
	var destino: int = await pantalla_equipo.elegir(TEXTO_MOVER % EstadoJuego.equipo[origen].nombre_mayusculas())
	if destino < 0 or destino == origen:
		return
	EstadoJuego.intercambiar_dinos(origen, destino)
	pantalla_equipo.configurar(EstadoJuego.equipo)
	pantalla_equipo.lista.indice = destino


# ------------------------------------------------------------------ MOCHILA

func _ver_mochila() -> void:
	_panel.visible = false
	_caja_ayuda.visible = false
	mochila = PantallaMochila.new()
	add_child(mochila)
	while true:
		var id: StringName = await mochila.elegir()
		if id == &"":
			break
		mochila.visible = false
		await _usar_objeto(id)
	mochila.queue_free()
	mochila = null
	_panel.visible = true
	_caja_ayuda.visible = true


# ------------------------------------------------------------------ MAPA

func _ver_mapa() -> void:
	mapa = PantallaMapa.new()
	add_child(mapa)
	await mapa.abrir()
	mapa.queue_free()
	mapa = null


# ------------------------------------------------------------------ DINORECORDER

func _ver_dinorecorder() -> void:
	_panel.visible = false
	_caja_ayuda.visible = false
	dinorecorder = PantallaDinorecorder.new()
	add_child(dinorecorder)
	await dinorecorder.abrir()
	dinorecorder.queue_free()
	dinorecorder = null
	_panel.visible = true
	_caja_ayuda.visible = true


func _usar_objeto(id: StringName) -> void:
	if id == Objetos.MAPA:
		await _ver_mapa()
		return
	if Objetos.es_clave(id):
		await Dialogo.decir(Objetos.texto_al_usar(id))
		return
	if EstadoJuego.equipo.is_empty():
		await Dialogo.decir("Todavía no tienes ningún dino para usarlo.")
		return
	pantalla_equipo = PantallaEquipo.new()
	add_child(pantalla_equipo)
	pantalla_equipo.configurar(EstadoJuego.equipo)
	while true:
		var indice: int = await pantalla_equipo.elegir(TEXTO_ELEGIR_OBJETIVO % Objetos.nombre(id))
		if indice < 0:
			break
		var dino: DinoInstancia = EstadoJuego.equipo[indice]
		if dino.esta_debilitado():
			await pantalla_equipo.avisar("%s está debilitado. Llévalo con una curandera." % dino.nombre_mayusculas())
		elif not Objetos.sirve(id, dino):
			await pantalla_equipo.avisar("No tendría ningún efecto.")
		elif Objetos.hace_evolucionar(id):
			# Ámbar (GDD 6.2): la evolución se ve entera y no se puede cancelar; se gasta al terminar.
			pantalla_equipo.visible = false
			var evolucion: PantallaEvolucion = PantallaEvolucion.new()
			evolucion.layer = layer + 1   # por encima del menú
			add_child(evolucion)
			if await evolucion.evolucionar(dino, false):
				EstadoJuego.quitar_objeto(id)
			evolucion.queue_free()
			pantalla_equipo.visible = true
			break
		elif not Objetos.cura_estado(id).is_empty():
			if EstadoJuego.quitar_objeto(id):
				dino.estado = ""
				Sonido.efecto(&"curar")
				pantalla_equipo.configurar(EstadoJuego.equipo)
				pantalla_equipo.lista.indice = indice
				await pantalla_equipo.avisar("¡%s ya no está %s!" % [dino.nombre_mayusculas(), Objetos.cura_estado(id)])
			break
		elif Objetos.restaura_todos_pa(id):
			if EstadoJuego.quitar_objeto(id):
				dino.restaurar_todos_pa()
				Sonido.efecto(&"curar")
				await pantalla_equipo.avisar("¡%s recuperó los PA de todos sus ataques!" % dino.nombre_mayusculas())
			break
		elif Objetos.restaura_pa(id):
			var ataque: int = await pantalla_equipo.elegir_ataque(indice)
			if ataque >= 0 and EstadoJuego.quitar_objeto(id):
				dino.restaurar_pa(ataque)
				Sonido.efecto(&"curar")
				await pantalla_equipo.avisar("¡%s recuperó los PA de %s!" % [dino.nombre_mayusculas(), dino.movimientos()[ataque].nombre])
				break
		elif EstadoJuego.quitar_objeto(id):
			var curado: int = dino.curar_ps(Objetos.cura(id))
			Sonido.efecto(&"curar")
			pantalla_equipo.configurar(EstadoJuego.equipo)
			pantalla_equipo.lista.indice = indice
			await pantalla_equipo.avisar("¡%s recuperó %d PS!" % [dino.nombre_mayusculas(), curado])
			break
	pantalla_equipo.queue_free()
	pantalla_equipo = null


func _ver_tipos() -> void:
	_panel.visible = false
	_caja_ayuda.visible = false
	var tabla: PanelTipos = PanelTipos.new()
	add_child(tabla)
	await tabla.explorar()
	tabla.queue_free()
	_panel.visible = true
	_caja_ayuda.visible = true


# ------------------------------------------------------------------ GUARDAR / SALIR

func _guardar() -> void:
	_panel.visible = false
	var respuesta: int = await Dialogo.preguntar("¿Quieres guardar la partida?", SI_NO)
	if respuesta == 0:
		if EstadoJuego.guardar() == OK:
			Sonido.efecto(&"guardar")
			await Dialogo.decir("%s guardó la partida." % EstadoJuego.nombre_visible())
		else:
			await Dialogo.decir("No se pudo guardar la partida.")
	_panel.visible = true


func _salir_al_titulo() -> bool:
	_panel.visible = false
	var respuesta: int = await Dialogo.preguntar("¿Volver al inicio? Lo que no hayas guardado se perderá.", SI_NO)
	if respuesta == 0:
		Transicion.cambiar_escena(ESCENA_TITULO)
		return true
	_panel.visible = true
	return false


# ------------------------------------------------------------------ utilidades

func _crear_panel(padre: Node, rect: Rect2) -> Panel:
	var panel: Panel = Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	padre.add_child(panel)
	return panel


func _crear_etiqueta(padre: Node, texto: String, posicion: Vector2) -> Label:
	var etiqueta: Label = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	padre.add_child(etiqueta)
	return etiqueta
