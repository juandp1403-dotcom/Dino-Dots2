extends PruebaNivel
## VOLAR (GDD 6.3.8): en la pantalla del equipo, solo el dino que de verdad vuela tiene VOLAR (Phorusrhacos,
## Titanis y Fulgopetauro no). Sin la habilidad, en interiores ("No seas loca") o en el agua, avisa y no vuela.
## Con todo en regla se abre el Mapa: solo se eligen lugares visitados con dónde aterrizar; el pterosaurio
## recoge al jugador y lo deja en el punto de llegada del mapa elegido (Inicio; en el Pantano, junto a Rufina).

const ESCENA_ALDEA: String = "res://scenes/niveles/aldea_tres_rios.tscn"
const ESCENA_CARPA: String = "res://scenes/niveles/tres_rios_carpa_rufina.tscn"
const RUTA_PRUEBA: String = "user://prueba_vuelo.json"

var V: GDScript


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	V = load("res://scripts/niveles/vuelo.gd")
	rng.seed = 21
	estado.nueva_partida("mujer", "Prueba", rng)
	estado.dar_dino_inicial(&"t_rey")
	estado.agregar_dino(&"phorusrhacos")
	estado.agregar_dino(&"pterocatcher")
	_fuerza(true)
	_quien_vuela()
	for escena: String in ["velecium", "deshielo", "colmillo_blanco", "glaciar_1", "aldea_raiz", "rio_grande", "aldea_tres_rios"]:
		estado.visitar_lugar("res://scenes/niveles/%s.tscn" % escena)
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(10, 10), Vector2i.DOWN)
	await _fisica(3)
	comprobar(await _pedir_volar(2) == V.TEXTO_SIN_HABILIDAD, "Sin la habilidad, VOLAR avisa que aún no sabe volar")
	estado.poner_bandera(V.BANDERA)
	await _volar_desde_la_carpa()
	await _volar_a_aldea_raiz()
	_limpiar(RUTA_PRUEBA)


func _quien_vuela() -> void:
	var vuelan: Dictionary = {}
	for id: StringName in [&"pterocatcher", &"quetzalodon", &"argelenken", &"hieratorei", &"phorusrhacos", &"titanis", &"fulgopetauro", &"t_rey"]:
		vuelan[id] = V.puede_volar(estado.crear_dino(id, 20))
	comprobar(vuelan[&"pterocatcher"] and vuelan[&"quetzalodon"] and vuelan[&"argelenken"] and vuelan[&"hieratorei"],
		"Pterocatcher, Quetzalodon, Argelenken y Hieratorei vuelan (%s)" % vuelan)
	comprobar(not vuelan[&"phorusrhacos"] and not vuelan[&"titanis"] and not vuelan[&"fulgopetauro"] and not vuelan[&"t_rey"],
		"Phorusrhacos y Titanis corren y Fulgopetauro planea: no vuelan")


## Abre el menú, DINOS, el dino `indice` y su submenú. Devuelve el aviso de VOLAR (o "" si abrió el Mapa).
func _pedir_volar(indice: int) -> String:
	await _abrir_submenu(indice)
	var opciones: PackedStringArray = _menu().pantalla_equipo.submenu.get("_opciones")
	comprobar(opciones.has("VOLAR"), "%s tiene VOLAR en su submenú (%s)" % [estado.equipo[indice].nombre_mayusculas(), opciones])
	await _tocar(&"mover_abajo")
	await _tocar(&"aceptar")
	await _esperar(func() -> bool: return _menu().pantalla_equipo.esperando_aviso() or _menu().mapa != null)
	if _menu().mapa != null:
		return ""
	var aviso: String = _menu().pantalla_equipo._ayuda.text
	await _tocar(&"aceptar")
	await _cerrar_menu()
	return aviso


func _abrir_submenu(indice: int) -> void:
	await _tocar(&"menu")
	await _esperar(func() -> bool: return _menu() != null and _menu().get("_menu").activo)
	await _tocar(&"aceptar")
	await _esperar(func() -> bool: return _menu().pantalla_equipo != null and _menu().pantalla_equipo.lista.activo)
	for i: int in indice:
		await _tocar(&"mover_abajo")
	await _tocar(&"aceptar")
	await _esperar(func() -> bool: return _menu().pantalla_equipo.submenu != null and _menu().pantalla_equipo.submenu.activo)


func _cerrar_menu() -> void:
	for i: int in 6:
		if _menu() == null:
			break
		await _tocar(&"cancelar")
		await _fisica(4)
	await _esperar(func() -> bool: return not jugador.bloqueado)


func _menu() -> Node:
	for hijo: Node in nivel.get_children():
		if hijo is CanvasLayer and hijo.get("pantalla_equipo") != null or hijo.has_method(&"_ver_dinos"):
			return hijo
	return null


func _volar_desde_la_carpa() -> void:
	await _cargar_nivel(ESCENA_CARPA)
	await _abrir_submenu(1)
	var opciones: PackedStringArray = _menu().pantalla_equipo.submenu.get("_opciones")
	comprobar(not opciones.has("VOLAR"), "Phorusrhacos no tiene VOLAR (%s)" % [opciones])
	await _tocar(&"cancelar")
	await _cerrar_menu()
	var aviso: String = await _pedir_volar(2)
	comprobar(aviso == "¿Volar en interiores? No seas loca.", "En la carpa: «%s»" % aviso)
	await _cargar_nivel(ESCENA_ALDEA)
	nivel.prob_encuentro = 0
	jugador.colocar(Vector2i(10, 10), Vector2i.DOWN)
	await _fisica(3)


func _volar_a_aldea_raiz() -> void:
	comprobar(await _pedir_volar(2) == "", "Al aire libre y con la habilidad, VOLAR abre el Mapa")
	var mapa: Node = _menu().mapa
	if mapa == null:
		return
	comprobar(mapa.modo_volar and mapa.cursor == &"tres_rios", "El Mapa abre en modo volar, donde está el jugador")
	comprobar(not mapa.puede_volar_a(&"rio_grande") and not mapa.puede_volar_a(&"glaciar"), "Al Río Grande (todo agua) y al Paso del Glaciar (cueva) no se vuela")
	comprobar(not mapa.puede_volar_a(&"puerto_junco") and mapa.puede_volar_a(&"aldea_raiz") and mapa.puede_volar_a(&"deshielo"),
		"Solo a lugares ya visitados, pueblos o rutas")
	mapa.cursor = &"puerto_junco"
	await _tocar(&"aceptar")
	comprobar(mapa.esta_abierta() and mapa._texto.text == mapa.TEXTO_NO_VISITADO, "Un lugar sin visitar no se elige (%s)" % mapa._texto.text)
	mapa.cursor = &"aldea_raiz"
	await _tocar(&"aceptar")
	var ave: Array[bool] = [false]
	for i: int in 2000:
		await process_frame
		if current_scene != nivel and transicion.ocupada:
			break
		if nivel.get_node_or_null("Pterosaurio") != null:
			ave[0] = true
		if dialogo.activo and dialogo._caja._etiqueta.visible_characters == -1:
			await _tocar(&"aceptar")
	comprobar(ave[0], "Baja el pterosaurio a recoger al jugador")
	await _esperar(func() -> bool: return not transicion.ocupada, 2000)
	var cine: Node = current_scene
	comprobar(cine != null and cine.scene_file_path.ends_with("vuelo_a_casa.tscn"), "El vuelo se ve desde el aire")
	if cine != null and "mapas" in cine:
		var tira: PackedStringArray = cine.mapas
		comprobar(tira.size() >= 2 and tira[0] == "aldea_raiz" and tira[-1] == "aldea_tres_rios",
			"…pasando del mapa de salida al de llegada (%s)" % ", ".join(tira))
	var lejos: PackedStringArray = load("res://scripts/cinematicas/vuelo_a_casa.gd").tramo(&"velecium", "velecium", &"ciudad_ceniza")
	comprobar(lejos[0] == "ciudad_ceniza" and lejos[-1] == "velecium" and lejos.size() >= 4,
		"Un vuelo largo cruza varias regiones, un sitio de cada una (%s)" % ", ".join(lejos))
	var id_cine: int = cine.get_instance_id() if cine != null else 0
	await _esperar(func() -> bool: return current_scene != null and current_scene.get_instance_id() != id_cine and not transicion.ocupada, 3000)
	nivel = current_scene
	jugador = nivel.get_node("Entidades/Jugador")
	comprobar(nivel.scene_file_path.ends_with("aldea_raiz.tscn"), "Llega a Aldea Raíz (%s)" % nivel.scene_file_path)
	var llegada: Vector2i = Vector2i((nivel.get_node("Puntos/Inicio").position / 16.0).floor())
	comprobar(jugador.casilla == llegada, "…al punto donde se llega al mapa (%s, %s)" % [jugador.casilla, llegada])
	comprobar(jugador.bloqueado and nivel.get_node_or_null("Pterosaurio") != null and not jugador.sprite.visible, "Entra colgado del dino")
	await _esperar(func() -> bool: return not jugador.bloqueado, 2000)
	await _fisica(10)
	comprobar(jugador.sprite.visible and jugador.direccion == Vector2i.DOWN and nivel.get_node_or_null("Pterosaurio") == null,
		"El dino lo deja de pie, mirando abajo, y se va")
	comprobar(estado.escena_actual.ends_with("aldea_raiz.tscn"), "Volar guarda el mapa nuevo")
