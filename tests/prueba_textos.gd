extends PruebaBase
## Ningún texto se monta sobre otro, ni sobre una barra, ni se corta, ni se sale de la pantalla.
## Abre cada pantalla con el peor caso (los nombres y ataques más largos, nivel máximo, tres cifras) y mide
## los píxeles de cada letra, no la caja de la etiqueta.
## Uso con más detalle:  … -s res://tests/prueba_textos.gd -- <carpeta>   (con ventana: guarda capturas)

const PANTALLA: Rect2 = Rect2(0, 0, 240, 160)

var _estado: Node
var _catalogo: Node
var _dinos: Array[DinoInstancia] = []
var _largos: Array[Movimiento] = []
var _carpeta: String = ""
var _vistos: Dictionary[String, bool] = {}
var _pintados: Dictionary[String, Rect2] = {}


func ejecutar() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	_carpeta = argumentos[0] if not argumentos.is_empty() else ""
	_estado = autoload("EstadoJuego")
	_catalogo = autoload("Catalogo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 8
	_estado.nueva_partida(_estado.PERSONAJE_HOMBRE, "M".repeat(_estado.LARGO_MAX_NOMBRE), rng)
	comprobar(_estado.con_genero("Hola, {pelaíto|pelaíta}. {un}") == "Hola, pelaíto. {un}", "Al chico se le habla como chico")
	_estado.personaje = _estado.PERSONAJE_MUJER
	comprobar(_estado.con_genero("¿Qué necesitas, {mijo|mija}?") == "¿Qué necesitas, mija?", "Y a la chica, como chica")
	_estado.personaje = _estado.PERSONAJE_HOMBRE
	_estado.poner_bandera(_estado.BANDERA_BOLSA_ABIERTA)
	_estado.monedas = 99999
	for id: StringName in Objetos.ORDEN:
		_estado.mochila[id] = 99
	for archivo: String in ResourceLoader.list_directory("res://data/movimientos"):
		if archivo.ends_with(".tres"):
			_largos.append(load("res://data/movimientos/" + archivo))
	_largos.sort_custom(func(a: Movimiento, b: Movimiento) -> bool: return a.nombre.length() > b.nombre.length())
	for id: StringName in _catalogo.ids_especies():
		var dino: DinoInstancia = _estado.crear_dino(id, Balance.NIVEL_MAXIMO)
		_dinos.append(dino)
		_estado.anotar_capturado(id)
	_dinos.sort_custom(func(a: DinoInstancia, b: DinoInstancia) -> bool: return a.nombre().length() > b.nombre().length())
	var con_mote: DinoInstancia = _estado.crear_dino(&"t_rey", Balance.NIVEL_MAXIMO)
	con_mote.mote = "M".repeat(_estado.LARGO_MAX_NOMBRE)
	_dinos.push_front(con_mote)

	await _equipo()
	await _hojas()
	await _aprender()
	await _tutor()
	await _combate()
	await _menu_y_mochila()
	await _tienda()
	await _corral()
	await _dinorecorder()
	await _mapa()


func _equipo() -> void:
	for desde: int in range(0, _dinos.size(), Balance.MAX_EQUIPO):
		var grupo: Array[DinoInstancia] = _dinos.slice(desde, desde + Balance.MAX_EQUIPO)
		grupo[0].ps_actual = 0
		var pantalla: Node = _pantalla("ui/pantalla_equipo")
		root.add_child(pantalla)
		pantalla.configurar(grupo, 1 if grupo.size() > 1 else -1)
		pantalla.elegir("Elige un dino. El primero sale primero al combate.")
		await _revisar("equipo %d" % desde, pantalla)
		grupo[0].curar_todo()
		if desde == 0:
			grupo[0].ataques.assign(_largos.slice(0, 4))
			grupo[0].curar_todo()
			pantalla.elegir_ataque(0)
			await _revisar("equipo, qué ataque", pantalla)
		await _quitar(pantalla)


func _hojas() -> void:
	for dino: DinoInstancia in _dinos:
		await _hoja(dino, "hoja " + dino.nombre(), false)
	# Todos los ataques del juego, de cuatro en cuatro, con su detalle.
	for i: int in range(0, _largos.size(), 4):
		var dino: DinoInstancia = _estado.crear_dino(&"t_rey", Balance.NIVEL_MAXIMO)
		dino.ataques.assign(_largos.slice(i, i + 4))
		dino.curar_todo()
		await _hoja(dino, "hoja, ataques %d" % i, true)


func _hoja(dino: DinoInstancia, donde: String, con_detalle: bool) -> void:
	var hoja: Node = _pantalla("ui/hoja_dino")
	root.add_child(hoja)
	hoja.mostrar(dino)
	await _revisar(donde, hoja)
	if con_detalle:
		for i: int in dino.ataques.size():
			hoja._ver_ataque(i)
			await _revisar("detalle de " + dino.ataques[i].nombre, hoja)
			hoja.detalle.free()
	await _quitar(hoja)


func _aprender() -> void:
	for i: int in _largos.size():
		var dino: DinoInstancia = _dinos[i % _dinos.size()]
		if i < 4:
			dino.ataques.assign(_largos.slice(0, 4))
			dino.curar_todo()
		var pantalla: Node = _pantalla("ui/pantalla_aprender")
		root.add_child(pantalla)
		pantalla.mostrar(dino, _largos[i])
		pantalla._señalar(4)
		await _revisar("aprender " + _largos[i].nombre, pantalla)
		await _quitar(pantalla)


func _tutor() -> void:
	for i: int in range(0, _largos.size(), 5):
		var pantalla: Node = _pantalla("ui/pantalla_tutor")
		root.add_child(pantalla)
		pantalla.mostrar_lista(_dinos[i % _dinos.size()], _largos.slice(i, i + 8))
		await _revisar("tutor %d" % i, pantalla)
		await _quitar(pantalla)


func _combate() -> void:
	var pantalla: Node = (load("res://scenes/combate/pantalla_combate.tscn") as PackedScene).instantiate()
	root.add_child(pantalla)
	pantalla.fundido.color.a = 0.0
	pantalla.caja_texto.visible = false
	var estados: Array[String] = ["", "quemado", "paralizado", "congelado", "envenenado"]
	for i: int in _dinos.size():
		var dino: DinoInstancia = _dinos[i]
		var equipo: Array[DinoInstancia] = [dino]
		var rivales: Array[DinoInstancia] = [_dinos[(i + 1) % _dinos.size()]]
		pantalla.motor = MotorCombate.new(equipo, rivales, {"salvaje": true, "forcejeo": _catalogo.movimiento_forcejeo()})
		pantalla._mostrar_dino_jugador(pantalla.motor.jugador)
		pantalla._mostrar_dino_rival(rivales[0])
		pantalla._actualizar_puntos()
		for etiqueta: Label in [pantalla.quemado_jugador, pantalla.quemado_rival]:
			pantalla._mostrar_estado(etiqueta, estados[i % estados.size()])
		await _revisar("combate " + dino.nombre(), pantalla)
	# El menú de ataques con todos los del juego.
	pantalla.panel_movimientos.visible = true
	pantalla.panel_info.visible = true
	for i: int in range(0, _largos.size(), 4):
		var dino: DinoInstancia = pantalla.motor.jugador.dino
		dino.ataques.assign(_largos.slice(i, i + 4))
		dino.curar_todo()
		var nombres: PackedStringArray = []
		for mov: Movimiento in dino.ataques:
			nombres.append(mov.nombre)
		pantalla.menu_movimientos.configurar(nombres, 1)
		for k: int in dino.ataques.size():
			pantalla._actualizar_info_movimiento(k)
			await _revisar("combate, ataques %d.%d" % [i, k], pantalla)
	pantalla.panel_movimientos.visible = false
	pantalla.panel_info.visible = false
	pantalla.panel_acciones.visible = true
	await _revisar("combate, acciones", pantalla)
	await _quitar(pantalla)


func _menu_y_mochila() -> void:
	var menu: Node = (load("res://scenes/ui/menu_pausa.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	menu.abrir()
	for i: int in menu._opciones.size():
		menu._menu.indice = i
		menu._menu._actualizar_cursor()
		menu._menu.seleccion_cambiada.emit(i)
		await _revisar("menú de pausa %d" % i, menu)
	await _quitar(menu)
	var capa: CanvasLayer = CanvasLayer.new()
	root.add_child(capa)
	var mochila: Node = _pantalla("ui/pantalla_mochila")
	capa.add_child(mochila)
	mochila.elegir()
	for b: int in mochila.NOMBRES_BOLSILLO.size():
		mochila.bolsillo = b
		mochila._llenar()
		for i: int in mochila.objetos_de(b).size():
			mochila.lista.indice = i
			mochila.lista._actualizar_cursor()
			mochila.lista.seleccion_cambiada.emit(i)
			await _revisar("mochila %d.%d" % [b, i], mochila)
	await _quitar(capa)


func _tienda() -> void:
	var tienda: Node = (load("res://scenes/ui/tienda.tscn") as PackedScene).instantiate()
	root.add_child(tienda)
	var articulos: Array[Dictionary] = []
	# El precio más alto que se cobra: una red metálica, 3000 monedas.
	for id: StringName in Objetos.ORDEN:
		if not Objetos.es_clave(id):
			articulos.append({"id": id, "precio": Balance.PRECIO_RED_METALICA if Objetos.es_red(id) else Balance.PRECIO_MEGAPOCION})
	tienda.abrir(articulos)
	for i: int in articulos.size() + 1:
		tienda.lista.indice = i
		tienda.lista._actualizar_cursor()
		tienda._actualizar()
		await _revisar("tienda %d" % i, tienda)
	tienda._precio = 9999
	tienda.cantidad = 99
	tienda._mostrar_cantidad()
	tienda._panel_cantidad.visible = true
	tienda._panel_descripcion.visible = false
	await _revisar("tienda, cantidad", tienda)
	await _quitar(tienda)


func _corral() -> void:
	_estado.equipo.assign(_dinos.slice(0, Balance.MAX_EQUIPO))
	var corral: Node = _pantalla("ui/pantalla_corral")
	root.add_child(corral)
	corral.abrir()
	for dino: DinoInstancia in _dinos:
		corral._mostrar_info(dino)
		await _revisar("corral " + dino.nombre(), corral)
	for i: int in corral.NOMBRES_CORRAL.size():
		corral.numero_corral = i
		corral._refrescar()
		await _revisar("corral, región %d" % i, corral)
	await _quitar(corral)


func _dinorecorder() -> void:
	var libro: Node = _pantalla("ui/pantalla_dinorecorder")
	var capa: CanvasLayer = CanvasLayer.new()
	root.add_child(capa)
	capa.add_child(libro)
	libro.abrir(1)
	for i: int in libro._especies.size():
		libro.numero = i + 1
		libro._mostrar_hoja()
		await _revisar("Dinorecorder " + libro._especies[i].nombre, libro)
	await _quitar(capa)


func _mapa() -> void:
	var mapa: Node = _pantalla("ui/pantalla_mapa")
	root.add_child(mapa)
	mapa.abrir()
	for id: StringName in load("res://scripts/datos/mapa_mundo.gd").LUGARES:
		mapa.cursor = id
		mapa._mostrar()
		await _revisar("mapa " + String(id), mapa)
	# La meta, entera al empezar o corriendo: al final de la carrera se ve la última letra.
	for paso: Array in load("res://scripts/datos/mapa_mundo.gd").GUIA:
		mapa._objetivo.text = paso[1]
		mapa._tiempo_objetivo = 0.0
		var sobra: float = maxf(0.0, LetraChica.ancho(paso[1]) - mapa.ANCHO_OBJETIVO)
		mapa._correr_objetivo(mapa.PAUSA_OBJETIVO + (sobra + 2.0) / mapa.VELOCIDAD_OBJETIVO + 0.5)
		comprobar(mapa._objetivo.position.x + LetraChica.ancho(paso[1]) <= mapa.ANCHO_OBJETIVO + 0.5, "La meta se lee entera: " + paso[1])
	await _quitar(mapa)


# ------------------------------------------------------------------ medir

## Las pantallas usan los autoloads: se cargan aquí y no por su nombre de clase (que se compilaría antes de tiempo).
func _pantalla(ruta: String) -> Node:
	return load("res://scripts/%s.gd" % ruta).new()

func _quitar(nodo: Node) -> void:
	nodo.queue_free()
	await process_frame


## Una letra a la vista: su rectángulo de tinta en la pantalla, su etiqueta y el orden en que se dibuja.
func _revisar(donde: String, raiz: Node) -> void:
	await process_frame
	await process_frame
	var orden: Array[CanvasItem] = []
	_recorrer(raiz, orden)
	var letras: Array[Array] = []   # [etiqueta, rect]
	var problemas: PackedStringArray = []
	for i: int in orden.size():
		var etiqueta: Label = orden[i] as Label
		if etiqueta == null or etiqueta.text.strip_edges().is_empty():
			continue
		if etiqueta.get_line_count() > etiqueta.get_visible_line_count() or _cortada(etiqueta):
			problemas.append("«%s» se corta" % etiqueta.text)
		var fuera: bool = false
		for rect: Rect2 in _tinta(etiqueta):
			if _tapada(rect, i, orden):
				continue
			fuera = fuera or not PANTALLA.encloses(rect)
			letras.append([etiqueta, rect])
		if fuera:
			problemas.append("«%s» se sale de la pantalla" % etiqueta.text)
	var pares: Dictionary[String, bool] = {}
	for placa: CanvasItem in orden:
		if not (placa is Label) or (placa as Label).text.is_empty():
			continue
		var fondo: StyleBoxFlat = (placa as Label).get_theme_stylebox(&"normal") as StyleBoxFlat
		if fondo == null or not fondo.draw_center:
			continue
		for letra: Array in letras:
			if letra[0] != placa and (letra[1] as Rect2).intersects((placa as Label).get_global_rect()):
				pares["la placa «%s» tapa «%s»" % [placa.text, letra[0].text]] = true
	for a: int in letras.size():
		for b: int in range(a + 1, letras.size()):
			if letras[a][0] != letras[b][0] and (letras[a][1] as Rect2).intersects(letras[b][1]):
				pares["«%s» se monta en «%s»" % [letras[a][0].text, letras[b][0].text]] = true
		for k: int in orden.size():
			if (orden[k] is BarraPS or orden[k] is BarraExp) and (orden[k] as Control).get_global_rect().intersects(letras[a][1]) \
					and not _tapada((orden[k] as Control).get_global_rect(), k, orden):
				pares["«%s» toca la barra" % letras[a][0].text] = true
	for par: String in pares:
		problemas.append(par)
	var nuevos: PackedStringArray = []
	for problema: String in problemas:
		if not _vistos.has(problema):
			_vistos[problema] = true
			nuevos.append(problema)
	comprobar(nuevos.is_empty(), "%s: %s" % [donde, "; ".join(nuevos)])
	if not _carpeta.is_empty() and (not nuevos.is_empty() or donde.ends_with(" 0")):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(_carpeta.path_join(donde.validate_filename().replace(" ", "_") + ".png"))


func _recorrer(nodo: Node, orden: Array[CanvasItem]) -> void:
	if nodo is CanvasItem and (not (nodo as CanvasItem).is_visible_in_tree() or (nodo as CanvasItem).modulate.a <= 0.01):
		return
	if nodo is CanvasItem and not nodo.is_queued_for_deletion():
		orden.append(nodo)
	for hijo: Node in nodo.get_children():
		_recorrer(hijo, orden)


## La tapa un panel que se dibuja después (un submenú encima de la lista).
func _tapada(rect: Rect2, i: int, orden: Array[CanvasItem]) -> bool:
	for k: int in range(i + 1, orden.size()):
		if orden[k] is Panel and (orden[k] as Control).get_global_rect().intersects(rect):
			return true
	return false


func _cortada(etiqueta: Label) -> bool:
	if not etiqueta.clip_text or etiqueta.autowrap_mode != TextServer.AUTOWRAP_OFF:
		return false
	return etiqueta.get_theme_font(&"font").get_string_size(etiqueta.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			etiqueta.get_theme_font_size(&"font_size")).x > etiqueta.size.x + 1.0


func _tinta(etiqueta: Label) -> Array[Rect2]:
	var fuente: FontFile = etiqueta.get_theme_font(&"font") as FontFile
	var tam: int = etiqueta.get_theme_font_size(&"font_size")
	var clave: Vector2i = Vector2i(fuente.fixed_size if fuente.fixed_size > 0 else tam, 0)
	var ascenso: float = fuente.get_ascent(tam)
	var rects: Array[Rect2] = []
	# La meta del mapa corre dentro de una ventana que recorta.
	var padre: Control = etiqueta.get_parent() as Control
	var ventana: Rect2 = padre.get_global_rect() if padre != null and padre.clip_contents else Rect2()
	for i: int in etiqueta.text.length():
		var letra: int = etiqueta.text.unicode_at(i)
		if letra <= 32:
			continue
		var caja: Rect2 = etiqueta.get_character_bounds(i)
		if not caja.has_area():
			continue   # línea que no se ve
		var glifo: int = fuente.get_glyph_index(tam, letra, 0)
		var pintado: Rect2 = _pintado(fuente, clave, glifo)
		var tinta: Rect2 = Rect2(caja.position + Vector2(0, ascenso) + fuente.get_glyph_offset(0, clave, glifo) + pintado.position, pintado.size)
		if etiqueta.clip_text:
			tinta = tinta.intersection(Rect2(Vector2.ZERO, etiqueta.size))
		tinta = etiqueta.get_global_transform() * tinta
		if ventana.has_area():
			tinta = tinta.intersection(ventana)
		if tinta.has_area():
			rects.append(tinta)
	return rects


## La parte pintada de una letra (su imagen trae filas vacías).
func _pintado(fuente: FontFile, clave: Vector2i, glifo: int) -> Rect2:
	var id: String = "%d %d" % [fuente.get_instance_id(), glifo]
	if not _pintados.has(id):
		var hoja: Image = fuente.get_texture_image(0, clave, fuente.get_glyph_texture_idx(0, clave, glifo))
		_pintados[id] = Rect2(hoja.get_region(Rect2i(fuente.get_glyph_uv_rect(0, clave, glifo))).get_used_rect())
	return _pintados[id]
