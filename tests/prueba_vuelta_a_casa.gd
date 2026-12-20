extends PruebaNivel
## Hito 28 (Dino-dots 2): la vuelta a casa (historia.md, capítulo 5, escena 7). Tras vencer a Lumbre y ver las
## señales de humo, el pterosaurio lleva al jugador de noche a Velecium (cinemática con los mapas de cada zona).
## Baja junto a la hoguera, donde la madre hace humo con una piel mojada; le cuenta lo de Sekita y marca Pueblo
## Espejismo en el Mapa. Si se llega andando (o se cargó la partida a medias), la madre espera en la hoguera.

const ESCENA_VUELO: String = "res://scenes/cinematicas/vuelo_a_casa.tscn"
const ESCENA_VELECIUM: String = "res://scenes/niveles/velecium.tscn"
const ESCENA_CUEVA: String = "res://scenes/niveles/velecium_cueva.tscn"
const RUTA_PRUEBA: String = "user://prueba_vuelta_a_casa.json"
const MADRE: Vector2i = Vector2i(17, 11)
const LLEGADA: Vector2i = Vector2i(17, 13)

var _textos: Array[String] = []


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 28
	_datos()
	_partida("hombre")
	await _vuelo()
	await _madre_en_la_hoguera()
	await _cueva_despues()
	_partida("mujer")
	await _andando()
	_limpiar(RUTA_PRUEBA)


func _partida(personaje: String) -> void:
	estado.nueva_partida(personaje, "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "tipo_raro_velecium", "mapa_de_madre", "habilidad_volar", "lider_lumbre_vencida",
			"senales_de_humo_vistas"]:
		estado.poner_bandera(StringName(bandera))


func _datos() -> void:
	comprobar(ResourceLoader.exists(ESCENA_VUELO), "Existe la cinemática del vuelo a casa")
	comprobar(ResourceLoader.exists("res://assets/sprites/mapas/objetos/piel_mojada.png"), "Existe la piel mojada de la madre")
	var mapa: GDScript = load("res://scripts/datos/mapa_mundo.gd")
	var pasos: Array = mapa.GUIA.map(func(paso: Array) -> StringName: return paso[0])
	var vuelta: int = pasos.find(&"vuelta_a_casa")
	comprobar(vuelta == pasos.find(&"lider_lumbre_vencida") + 1, "Tras Lumbre, la guía manda volver a casa")
	comprobar(not String(mapa.GUIA[vuelta][1]).contains("Próximamente"), "La vuelta a casa ya está hecha")
	comprobar(vuelta + 1 < mapa.GUIA.size() and mapa.GUIA[vuelta + 1][2] == &"espejismo",
		"Después, la guía lleva a Pueblo Espejismo")


## La cinemática: los mapas de las zonas de sur a norte, de noche, y el pterosaurio con el jugador.
func _vuelo() -> void:
	if current_scene != null and is_instance_valid(current_scene):
		current_scene.queue_free()
		await process_frame
	var vuelo: Node = (load(ESCENA_VUELO) as PackedScene).instantiate()
	root.add_child(vuelo)
	current_scene = vuelo
	await _fisica(3)
	var mapas: Array = vuelo.suelo.get_children().filter(func(n: Node) -> bool: return n is Sprite2D and n.name in vuelo.MAPAS)
	comprobar(mapas.size() == 7 and mapas.all(func(m: Sprite2D) -> bool: return m.texture != null),
		"Debajo pasan los mapas de cada zona (%d)" % mapas.size())
	comprobar(vuelo.MAPAS[0] == "velecium" and vuelo.MAPAS[vuelo.MAPAS.size() - 1] == "ciudad_ceniza"
		and vuelo.suelo.position.y < -800.0, "Empieza sobre Ciudad Ceniza y termina en Velecium")
	comprobar(vuelo.get_children().any(func(n: Node) -> bool: return n is CanvasModulate), "Es de noche")
	comprobar(vuelo.ave != null and vuelo.ave.texture != null, "Vuela el pterosaurio con el jugador")
	var desde: float = vuelo.suelo.position.y
	await _fisica(6)
	comprobar(is_instance_valid(vuelo) and vuelo.suelo.position.y > desde, "El suelo se mueve: vuela hacia el norte")
	await _esperar(func() -> bool: return current_scene != null and current_scene.scene_file_path == ESCENA_VELECIUM \
		and not transicion.ocupada, 6000)
	nivel = current_scene
	jugador = nivel.get_node("Entidades/Jugador")
	comprobar(nivel.scene_file_path == ESCENA_VELECIUM, "El vuelo baja en Velecium")


## Aterriza junto a la hoguera; la madre quita la piel y habla sola.
func _madre_en_la_hoguera() -> void:
	var madre: Node = nivel.get_node("Entidades/Madre")
	comprobar(madre.visible, "La madre está en la hoguera")
	comprobar(nivel.get_node_or_null("Noche") != null, "En Velecium es de noche")
	comprobar(nivel.get_node_or_null("PielMojada") != null, "La madre hace humo con una piel mojada")
	await _escuchar()
	comprobar(jugador.casilla == LLEGADA, "Baja junto a la hoguera (%s)" % jugador.casilla)
	var todo: String = " ".join(_textos)
	comprobar(todo.contains("orgullosa") and todo.contains("hijo,"), "La madre está orgullosa de su hijo")
	comprobar(todo.contains("Sekita") and todo.contains("Arctodus") and todo.contains("cristales"), "Cuenta lo de Sekita")
	comprobar(todo.contains("PUEBLO ESPEJISMO"), "Marca Pueblo Espejismo en el Mapa")
	comprobar(estado.bandera(&"vuelta_a_casa") and estado.bandera(&"mapa_espejismo_marcado"), "Quedan las banderas")
	comprobar(load("res://scripts/datos/mapa_mundo.gd").es_visible(&"espejismo"), "Pueblo Espejismo sale en el Mapa")
	comprobar(not madre.visible and nivel.get_node_or_null("Noche") == null and nivel.get_node_or_null("PielMojada") == null,
		"Amanece: la madre volvió a la cueva")
	comprobar(not jugador.bloqueado, "El jugador queda libre")
	await _fisica(4)
	nivel.queue_free()
	await process_frame
	nivel = (load(ESCENA_VELECIUM) as PackedScene).instantiate()
	root.add_child(nivel)
	current_scene = nivel
	await _fisica(3)
	comprobar(not nivel.get_node("Entidades/Madre").visible, "Después, la madre ya no está en la hoguera")


func _cueva_despues() -> void:
	await _cargar_nivel(ESCENA_CUEVA)
	var madre: Node = nivel.get_node("Entidades/Madre")
	comprobar(madre.visible, "La madre vuelve a estar en la cueva")
	_textos.clear()
	await _hablar_con(madre.casilla)
	await _escuchar()
	comprobar(" ".join(_textos).contains("Espejismo"), "En la cueva, la madre recuerda Pueblo Espejismo (%s)" % [_textos])


## Llegando andando (sin la cinemática): la madre espera en la hoguera, de día, y la escena empieza al hablarle.
func _andando() -> void:
	await _cargar_nivel(ESCENA_CUEVA)
	comprobar(not nivel.get_node("Entidades/Madre").visible, "Mientras llama con humo, la madre no está en la cueva")
	estado.punto_entrada = &"Sur"
	await _cargar_nivel(ESCENA_VELECIUM)
	var madre: Node = nivel.get_node("Entidades/Madre")
	comprobar(madre.visible and madre.casilla == MADRE, "La madre hace humo en la hoguera")
	comprobar(nivel.get_node_or_null("Noche") == null, "Llegando andando no es de noche")
	comprobar(not jugador.bloqueado, "No empieza sola")
	_textos.clear()
	jugador.colocar(MADRE + Vector2i.DOWN, Vector2i.UP)
	await _fisica(2)
	await _tocar(&"aceptar")
	await _escuchar()
	comprobar(" ".join(_textos).contains("hija,"), "A la jugadora la llama hija")
	comprobar(estado.bandera(&"vuelta_a_casa") and estado.bandera(&"mapa_espejismo_marcado"), "Hablando con ella también se marca")


## Pasa los diálogos apuntando cada texto, hasta que el jugador queda libre.
func _escuchar() -> void:
	await _fisica(4)
	for i: int in 12000:
		if not jugador.bloqueado and not dialogo.activo and not transicion.ocupada:
			break
		if dialogo.activo:
			await _fisica(2)
			var texto: String = _texto_dialogo().replace("\n", " ")
			if _textos.is_empty() or _textos[-1] != texto:
				_textos.append(texto)
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
