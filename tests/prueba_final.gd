extends PruebaNivel
## Hito 34 (Dino-dots 2): los finales (historia.md, capítulo 6, escenas 4a y 4b). Tras el combate con Sekita, el
## pterosaurio vuela de Pueblo Espejismo a Velecium al atardecer; mamá recibe al jugador junto a la hoguera y
## sale la pantalla final en pixel art (la tundra al perder, la cima de las gemas al ganar, chico o chica) con los
## dinos del equipo alrededor. Al ganar, mamá habla en la cima. Luego el texto final y «Continuar», que guarda y
## empieza el postgame en Velecium.

const ESCENA_VUELO: String = "res://scenes/cinematicas/vuelo_a_casa.tscn"
const ESCENA_VELECIUM: String = "res://scenes/niveles/velecium.tscn"
const ESCENA_FINAL: String = "res://scenes/cinematicas/pantalla_final.tscn"
const RUTA_PRUEBA: String = "user://prueba_final.json"

var _textos: Array[String] = []


func ejecutar() -> void:
	_preparar(RUTA_PRUEBA)
	rng.seed = 34
	_datos()
	_partida("hombre", "sekita_te_vencio")
	await _final(&"perder", "final_tundra_chico")
	var todo: String = " ".join(_textos)
	comprobar(todo.contains("Has vuelto") and todo.contains("Tenemos toda la noche"), "Mamá recibe al jugador")
	comprobar(todo.contains("Sekita sigue esperando"), "Al perder, Sekita sigue esperando")
	comprobar(estado.bandera(&"final_visto") and not estado.bandera(&"final_ganar_visto"), "Queda visto el final de perder")
	_partida("mujer", "sekita_vencido")
	await _final(&"ganar", "final_cima_chica")
	todo = " ".join(_textos)
	comprobar(todo.contains("llévame"), "Al ganar, mamá pide ir a la cima")
	comprobar(todo.contains("¿Aquí estaba?") and todo.contains("mi niña") and todo.contains("campeona"),
		"En la cima, mamá habla con su hija")
	comprobar(todo.contains("Gracias por jugar"), "Al ganar, el texto final da las gracias")
	comprobar(estado.bandera(&"final_visto") and estado.bandera(&"final_ganar_visto"), "Queda visto el final de ganar")
	_limpiar(RUTA_PRUEBA)


func _partida(personaje: String, sekita: String) -> void:
	estado.nueva_partida(personaje, "Prueba", rng)
	estado.dar_dino_inicial(&"trice")
	for especie: StringName in [&"styleaf", &"pyrobeast", &"meganflow"]:
		estado.equipo.append(estado.crear_dino(especie, 30))
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "tipo_raro_velecium", "tipo_raro_postgame", "mapa_de_madre", "habilidad_volar",
			"lider_lumbre_vencida", "senales_de_humo_vistas", "vuelta_a_casa", "espejismo_alcanzado", sekita]:
		estado.poner_bandera(StringName(bandera))


func _datos() -> void:
	comprobar(ResourceLoader.exists(ESCENA_FINAL), "Existe la pantalla final")
	for imagen: String in ["final_tundra_chico", "final_tundra_chica", "final_cima_chico", "final_cima_chica"]:
		comprobar(ResourceLoader.exists("res://assets/sprites/cinematica/%s.png" % imagen)
			and ResourceLoader.exists("res://assets/sprites_hd/cinematica/%s.png" % imagen), "Existe %s (y su HD)" % imagen)


## Del vuelo a la pantalla final y, con «Continuar», de vuelta a Velecium.
func _final(tipo: StringName, imagen: String) -> void:
	_textos.clear()
	load("res://scripts/cinematicas/pantalla_final.gd").pendiente = tipo
	if current_scene != null and is_instance_valid(current_scene):
		current_scene.queue_free()
		await process_frame
	var vuelo: Node = (load(ESCENA_VUELO) as PackedScene).instantiate()
	root.add_child(vuelo)
	current_scene = vuelo
	await _fisica(3)
	comprobar(vuelo.mapas[vuelo.mapas.size() - 1] == "pueblo_espejismo" and vuelo.mapas.size() == vuelo.MAPAS.size() + 1,
		"El vuelo del final sale de Pueblo Espejismo")
	await _esperar(func() -> bool: return current_scene != null and current_scene.scene_file_path == ESCENA_VELECIUM \
		and not transicion.ocupada, 6000)
	nivel = current_scene
	jugador = nivel.get_node("Entidades/Jugador")
	comprobar(nivel.get_node("Entidades/Madre").visible, "Mamá espera en la hoguera (%s)" % tipo)
	await _leer_hasta(ESCENA_FINAL)
	var pantalla: Node = current_scene
	comprobar(pantalla.scene_file_path == ESCENA_FINAL, "Sale la pantalla final (%s)" % tipo)
	comprobar(pantalla.fondo.texture.get_meta(&"ruta", "").contains(imagen), "La pantalla es %s" % imagen)
	comprobar(pantalla.dinos.size() == estado.equipo.size(), "Los dinos del equipo están alrededor (%d)" % pantalla.dinos.size())
	await _leer_hasta(ESCENA_VELECIUM, pantalla)
	comprobar(current_scene.scene_file_path == ESCENA_VELECIUM, "«Continuar» lleva a Velecium (%s)" % tipo)
	comprobar(load("res://scripts/cinematicas/pantalla_final.gd").pendiente == &"", "El final queda hecho")
	comprobar(FileAccess.file_exists(RUTA_PRUEBA), "Se guarda la partida para el postgame")
	nivel = current_scene
	jugador = nivel.get_node("Entidades/Jugador")
	await _fisica(4)


## Lee los diálogos (y el texto final) y los cierra hasta llegar a `escena`; en la pantalla final, pulsa «Continuar».
func _leer_hasta(escena: String, pantalla: Node = null) -> void:
	for i: int in 30000:
		if current_scene != null and current_scene.scene_file_path == escena and not transicion.ocupada:
			break
		if dialogo.activo:
			await _fisica(2)
			var texto: String = dialogo._subtitulo.text if dialogo._velo.visible else _texto_dialogo()
			texto = texto.replace("\n", " ")
			if _textos.is_empty() or _textos[-1] != texto:
				_textos.append(texto)
			await _tocar(&"aceptar")
		elif pantalla != null and is_instance_valid(pantalla) and pantalla._continuar.visible:
			await _tocar(&"aceptar")
		await process_frame
	await _fisica(4)
