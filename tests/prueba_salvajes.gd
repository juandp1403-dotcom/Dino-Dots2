extends PruebaBase
## Hito 6 (Dino-dots 2): dinos salvajes, huir, redes y captura, el corral, el guardado de lo nuevo
## y que los mapas de la tundra cargan con su hierba alta.

const MAPAS_TUNDRA: PackedStringArray = [
	"res://scenes/niveles/velecium.tscn",
	"res://scenes/niveles/velecium_cueva.tscn",
	"res://scenes/niveles/velecium_tienda.tscn",
	"res://scenes/niveles/deshielo.tscn",
]

var _estado: Node
var _mensajes: Array[String] = []
var _redes: Array = []


func ejecutar() -> void:
	_estado = autoload("EstadoJuego")
	_estado.ruta_guardado = "user://prueba_salvajes.json"
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 6
	_estado.nueva_partida("hombre", "Prueba", rng)
	_tablas()
	_huir()
	_redes_y_captura()
	_corral_y_guardado()
	await _mapas()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_estado.ruta_guardado))
	_estado.ruta_guardado = _estado.RUTA_GUARDADO_POR_DEFECTO


func _tablas() -> void:
	for mapa: String in Salvajes.TABLAS:
		for parche: String in Salvajes.TABLAS[mapa]:
			var total: int = 0
			for entrada: Dictionary in Salvajes.TABLAS[mapa][parche]:
				total += int(entrada["peso"])
				comprobar(autoload("Catalogo").obtener_especie(entrada["especie"]) != null, "%s/%s: %s existe" % [mapa, parche, entrada["especie"]])
				comprobar(int(entrada["min"]) <= int(entrada["max"]), "%s/%s: niveles en orden" % [mapa, parche])
			comprobar(total == 100, "%s/%s suma 100 (%d)" % [mapa, parche, total])
	var orilla: Array = Salvajes.TABLAS["deshielo"]["orilla"]
	comprobar(Salvajes.tabla("deshielo", Vector2i(18, 14)) == orilla, "La orilla del Deshielo usa su propia tabla")
	comprobar(Salvajes.tabla("deshielo", Vector2i(5, 13)) == Salvajes.TABLAS["deshielo"][Salvajes.COMUN], "El resto de la hierba usa la común")
	comprobar(Salvajes.tabla("velecium", Vector2i(5, 5)).is_empty(), "Velecium no tiene salvajes")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var vistos: Dictionary = {}
	var en_rango: bool = true
	for i: int in 400:
		var sorteo: Dictionary = Salvajes.sortear(orilla, rng)
		vistos[sorteo["especie"]] = true
		en_rango = en_rango and sorteo["nivel"] >= 5 and sorteo["nivel"] <= 7
	comprobar(en_rango, "Los niveles sorteados quedan en su rango")
	comprobar(vistos.size() == orilla.size(), "En 400 sorteos sale cada especie de la orilla (%d)" % vistos.size())
	comprobar(Salvajes.sortear([], rng).is_empty(), "Una tabla vacía no sortea nada")


func _motor(salvaje: bool) -> MotorCombate:
	_mensajes.clear()
	_redes.clear()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	var propio: DinoInstancia = _estado.crear_dino(&"t_rey", 7)
	var rival: DinoInstancia = _estado.crear_dino(&"voltardilla", 5)
	var motor: MotorCombate = MotorCombate.new([propio] as Array[DinoInstancia], [rival] as Array[DinoInstancia], {"salvaje": salvaje, "criticos": false}, rng)
	motor.mensaje.connect(func(t: String) -> void: _mensajes.append(t))
	motor.red_lanzada.connect(func(id: StringName, s: int, a: bool) -> void: _redes.append([id, s, a]))
	motor.iniciar()
	return motor


func _huir() -> void:
	var motor: MotorCombate = _motor(false)
	motor.elegir_accion({"tipo": MotorCombate.ACCION_HUIR})
	comprobar(not motor.ha_terminado() and motor.estado == MotorCombate.Estado.ELEGIR_ACCION, "Contra un entrenador no se puede huir")
	motor = _motor(true)
	motor.elegir_accion({"tipo": MotorCombate.ACCION_HUIR})
	comprobar(motor.ha_terminado() and motor.estado == MotorCombate.Estado.HUIDA, "Contra un salvaje, huir siempre funciona")


func _redes_y_captura() -> void:
	var motor: MotorCombate = _motor(false)
	comprobar(not motor.puede_usar_objeto(Objetos.RED), "Contra un entrenador la red no sirve")
	motor.elegir_accion({"tipo": MotorCombate.ACCION_OBJETO, "id": Objetos.RED})
	comprobar(MotorCombate.TEXTO_YA_TIENE_DUENO in _mensajes and _redes.is_empty(), "Lanzar una red al dino de un entrenador: «ya tiene dueño»")
	comprobar(motor.estado == MotorCombate.Estado.ELEGIR_ACCION, "…y no se gasta el turno")

	motor = _motor(true)
	comprobar(motor.puede_usar_objeto(Objetos.RED), "Contra un salvaje la red sirve")
	var dificultad: float = MotorCombate.dificultad_captura(motor.rival.dino.especie)
	# Con la vida llena, el factor de vida es 1/3 (objetos.md).
	comprobar(is_equal_approx(motor.probabilidad_captura(Objetos.RED), dificultad / 3.0), "Red, vida llena: dificultad × 1/3")
	comprobar(motor.probabilidad_captura(Objetos.RED_CUERO) > motor.probabilidad_captura(Objetos.RED), "La red de cuero atrapa mejor que la red")
	var antes: float = motor.probabilidad_captura(Objetos.RED)
	motor.rival.dino.ps_actual = 1
	comprobar(motor.probabilidad_captura(Objetos.RED) > antes * 2.5, "Con 1 PS es casi el triple de fácil")
	comprobar(is_equal_approx(motor.probabilidad_captura(Objetos.RED_METALICA), 1.0) or motor.probabilidad_captura(Objetos.RED_METALICA) <= 1.0, "Ninguna probabilidad pasa de 1")
	if Objetos.multiplicador_red(Objetos.RED_METALICA) == Objetos.SIEMPRE_ATRAPA:
		comprobar(motor.probabilidad_captura(Objetos.RED_METALICA) == 1.0, "La red que siempre atrapa da 1")

	# Hasta que atrape (con 1 PS no tarda): el resultado es CAPTURA y el dino queda en dino_capturado.
	var intentos: int = 0
	while not motor.ha_terminado() and intentos < 30:
		motor.rival.dino.ps_actual = 1
		motor.jugador.dino.ps_actual = motor.jugador.dino.ps_max()
		motor.elegir_accion({"tipo": MotorCombate.ACCION_OBJETO, "id": Objetos.RED_HUESO})
		intentos += 1
	comprobar(motor.estado == MotorCombate.Estado.CAPTURA, "Con redes, el salvaje termina atrapado (%d intentos)" % intentos)
	comprobar(motor.dino_capturado == motor.rival.dino, "El atrapado queda en dino_capturado")
	comprobar(_redes.size() == intentos and _redes[-1][2] and _redes[-1][1] == 3, "Cada red avisa; la que atrapa aguanta 3 sacudidas")


func _corral_y_guardado() -> void:
	_estado.equipo.clear()
	_estado.corral.clear()
	for i: int in Balance.MAX_EQUIPO:
		comprobar(_estado.guardar_capturado(_estado.crear_dino(&"criolophus", 5)), "Atrapado %d va al equipo" % (i + 1))
	comprobar(not _estado.guardar_capturado(_estado.crear_dino(&"pterocatcher", 6)), "Con el equipo lleno, el atrapado va al corral")
	comprobar(_estado.corral.size() == 1 and &"pterocatcher" in _estado.dinos_capturados and &"pterocatcher" in _estado.dinos_vistos, "Queda anotado como visto y atrapado")
	comprobar(not _estado.sacar_del_corral(0), "No se saca del corral con el equipo lleno")
	comprobar(_estado.dejar_en_corral(0) and _estado.corral.size() == 2, "Se deja uno en el corral")
	comprobar(_estado.sacar_del_corral(0) and _estado.equipo.size() == Balance.MAX_EQUIPO, "Y se saca otro")
	while _estado.equipo.size() > 1:
		_estado.dejar_en_corral(0)
	comprobar(not _estado.dejar_en_corral(0), "En el equipo siempre queda uno")

	_estado.lugar_curacion = ["res://scenes/niveles/deshielo.tscn", "JuntoRufina"]
	_estado.anotar_visto(&"truenolobo")
	var en_corral: int = _estado.corral.size()
	_estado.escena_actual = "res://scenes/niveles/deshielo.tscn"
	comprobar(_estado.guardar() == OK, "Se guarda la partida")
	_estado.corral.clear()
	_estado.dinos_vistos.clear()
	_estado.lugar_curacion = _estado.CURACION_INICIAL.duplicate()
	comprobar(_estado.cargar(), "Se carga la partida")
	comprobar(_estado.corral.size() == en_corral, "El corral se guarda (%d)" % _estado.corral.size())
	comprobar(&"truenolobo" in _estado.dinos_vistos and &"pterocatcher" in _estado.dinos_capturados, "Vistos y atrapados se guardan")
	comprobar(_estado.lugar_curacion == ["res://scenes/niveles/deshielo.tscn", "JuntoRufina"], "El sitio de curación se guarda")
	comprobar(_estado.partida_guardada().get("nivel", "") == "Deshielo", "En Continuar se lee el lugar (%s)" % _estado.partida_guardada().get("nivel", ""))
	_estado.escena_actual = "res://scenes/niveles/deshielo.tscn"
	comprobar(_estado.escena_para_continuar() == "res://scenes/niveles/deshielo.tscn", "Continuar sigue en el mapa de Dino-dots 2 donde se guardó")
	_estado.escena_actual = "res://scenes/niveles/nivel_0_prado.tscn"
	comprobar(_estado.escena_para_continuar() == "res://scenes/niveles/deshielo.tscn" and _estado.punto_entrada == &"JuntoRufina", "Una partida guardada en un mapa de Dino-dots 1 sigue donde se curó")
	_estado.lugar_curacion = ["res://scenes/niveles/nivel_4_cueva.tscn", "Inicio"]
	comprobar(_estado.escena_para_continuar() == _estado.ESCENA_INICIO, "…y si se curó en Dino-dots 1, en la cueva de la madre")
	_estado.punto_entrada = &""


func _mapas() -> void:
	_estado.equipo.clear()
	_estado.equipo.append(_estado.crear_dino(&"t_rey", 7))
	for ruta: String in MAPAS_TUNDRA:
		var escena: PackedScene = load(ruta)
		comprobar(escena != null, "%s carga" % ruta.get_file())
		if escena == null:
			continue
		var nivel: Node = escena.instantiate()
		root.add_child(nivel)
		await process_frame
		comprobar(nivel.has_method("encuentro_salvaje"), "%s es un mapa de Dino-dots 2" % ruta.get_file())
		var fondo: Sprite2D = nivel.get_node_or_null("Fondo") as Sprite2D
		var rect: Rect2i = (nivel.get_node("Suelo") as TileMapLayer).get_used_rect()
		if fondo != null and fondo.texture != null:
			comprobar(Vector2i(fondo.texture.get_size()) == rect.size * 16, "%s: el fondo mide lo mismo que el mapa" % ruta.get_file())
		var interior: bool = ruta.get_file().begins_with("velecium_")
		comprobar(not interior or rect.size == Vector2i(15, 10), "%s: los interiores son una pantalla (15×10)" % ruta.get_file())
		if ruta.ends_with("deshielo.tscn"):
			var hierba: TileMapLayer = nivel.get_node_or_null("HierbaAlta") as TileMapLayer
			comprobar(hierba != null and not hierba.visible and hierba.get_used_cells().size() > 0, "El Deshielo tiene hierba alta oculta")
			comprobar(nivel.en_hierba_alta(Vector2i(18, 14)) and not nivel.en_hierba_alta(Vector2i(14, 2)), "La hierba está donde la marca el mapa")
			comprobar(not Salvajes.tabla(nivel.nombre_mapa(), Vector2i(18, 14)).is_empty(), "Y tiene salvajes")
		nivel.queue_free()
		await process_frame
